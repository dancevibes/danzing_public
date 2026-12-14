#!/usr/bin/env python3
"""Exclude audio plugins from the generated iOS registration for diagnostic builds."""

import argparse
import copy
import hashlib
import json
import os
import re
import sys
import tempfile
from pathlib import Path


AUDIO_PLUGINS = {
    "assets_audio_player": "AssetsAudioPlayerPlugin",
    "assets_audio_player_web": "AssetsAudioPlayerWebPlugin",
    "audio_session": "AudioSessionPlugin",
    "just_audio": "JustAudioPlugin",
    "just_waveform": "JustWaveformPlugin",
    "record_ios": "RecordIosPlugin",
}
ADDITIONAL_AUDIO_IDENTIFIERS = {
    "SwiftAssetsAudioPlayerPlugin",
    "SwiftAssetsAudioPlayerWebPlugin",
}
RETAINED_IOS_PLUGINS = {
    "cloud_firestore",
    "firebase_auth",
    "firebase_core",
    "firebase_messaging",
    "video_player_avfoundation",
}
RETAINED_IOS_PLUGIN_CLASSES = {
    "FLTFirebaseAuthPlugin",
    "FLTFirebaseCorePlugin",
    "FLTFirebaseFirestorePlugin",
    "FLTFirebaseMessagingPlugin",
    "FVPVideoPlayerPlugin",
}


def _atomic_write(path, contents):
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as temporary:
        temporary.write(contents)
        temporary_path = Path(temporary.name)
    os.replace(temporary_path, path)


def _sha256(contents):
    return hashlib.sha256(contents).hexdigest()


def _read_metadata(path):
    try:
        metadata = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as error:
        raise RuntimeError(f"Could not read Flutter plugin metadata at {path}: {error}") from error
    if not isinstance(metadata, dict):
        raise RuntimeError(f"Flutter plugin metadata at {path} must be a JSON object.")
    plugins = metadata.get("plugins")
    if not isinstance(plugins, dict) or not isinstance(plugins.get("ios"), list):
        raise RuntimeError("Flutter plugin metadata has no iOS plugin list.")
    if any(not isinstance(plugin, dict) for plugin in plugins["ios"]):
        raise RuntimeError("Flutter iOS plugin metadata contains an invalid entry.")
    return metadata


def _registrant_audio_references(source):
    return [
        name
        for name, plugin_class in AUDIO_PLUGINS.items()
        if name in source or plugin_class in source
    ] + [
        identifier
        for identifier in ADDITIONAL_AUDIO_IDENTIFIERS
        if identifier in source
    ]


def _filter_registrant(source):
    for package_name in AUDIO_PLUGINS:
        import_block = re.compile(
            rf"(?m)^#if __has_include\(<{re.escape(package_name)}/[^>]+>\)\n"
            rf".*?^#endif\n(?:\n)?",
            re.DOTALL,
        )
        source, removed_imports = import_block.subn("", source)
        if removed_imports != 1:
            raise RuntimeError(
                f"Expected one generated import block for {package_name}, "
                f"found {removed_imports}."
            )

    for package_name, plugin_class in AUDIO_PLUGINS.items():
        source, removed_calls = re.subn(
            rf"(?m)^\s*\[{re.escape(plugin_class)} registerWithRegistrar:.*\n",
            "",
            source,
        )
        if removed_calls != 1:
            raise RuntimeError(
                f"Expected one generated registration call for {package_name} "
                f"({plugin_class}), found {removed_calls}."
            )
    return source


def _validate_retained_plugins(plugins):
    available = {plugin.get("name") for plugin in plugins}
    missing = RETAINED_IOS_PLUGINS - available
    if missing:
        raise RuntimeError(
            "Required non-audio iOS plugins are missing: " + ", ".join(sorted(missing))
        )


def _validate_retained_registrations(registrant):
    missing = [
        plugin_class
        for plugin_class in RETAINED_IOS_PLUGIN_CLASSES
        if plugin_class not in registrant
    ]
    if missing:
        raise RuntimeError(
            "Required non-audio registrations are missing from GeneratedPluginRegistrant.m: "
            + ", ".join(sorted(missing))
        )


def _write_diagnostics(diagnostics_dir, metadata_bytes, registrant_bytes):
    diagnostics_dir.mkdir(parents=True, exist_ok=True)
    _atomic_write(
        diagnostics_dir / "flutter-plugins-dependencies.json",
        metadata_bytes,
    )
    _atomic_write(
        diagnostics_dir / "GeneratedPluginRegistrant.m",
        registrant_bytes,
    )
    manifest = {
        "excluded_ios_plugins": sorted(AUDIO_PLUGINS),
        "retained_ios_plugins": sorted(RETAINED_IOS_PLUGINS),
        "filtered_metadata_sha256": _sha256(metadata_bytes),
        "filtered_registrant_sha256": _sha256(registrant_bytes),
        "android_plugins_unchanged": True,
    }
    _atomic_write(
        diagnostics_dir / "filter-manifest.json",
        (json.dumps(manifest, indent=2, sort_keys=True) + "\n").encode("utf-8"),
    )


def update_project(
    project_root,
    check_only=False,
    check_pods=False,
    diagnostics_dir=None,
    ensure_filtered=False,
):
    metadata_path = project_root / ".flutter-plugins-dependencies"
    registrant_path = project_root / "ios" / "Runner" / "GeneratedPluginRegistrant.m"
    metadata = _read_metadata(metadata_path)
    registrant = registrant_path.read_text(encoding="utf-8")
    original_metadata = copy.deepcopy(metadata)
    original_android_plugins = copy.deepcopy(metadata["plugins"].get("android"))

    ios_plugins = metadata["plugins"]["ios"]
    present_audio_plugins = {plugin.get("name") for plugin in ios_plugins} & AUDIO_PLUGINS.keys()
    registrant_references = _registrant_audio_references(registrant)
    expected_audio_plugins = set(AUDIO_PLUGINS)
    metadata_is_filtered = not present_audio_plugins
    metadata_is_complete = present_audio_plugins == expected_audio_plugins
    registrant_references = set(registrant_references)
    registrant_is_filtered = not registrant_references
    registrant_is_complete = registrant_references == expected_audio_plugins
    already_filtered = ensure_filtered and metadata_is_filtered and registrant_is_filtered

    if ensure_filtered and not (
        (metadata_is_filtered or metadata_is_complete)
        and (registrant_is_filtered or registrant_is_complete)
    ):
        raise RuntimeError(
            "iOS audio metadata or registrant is partially filtered; refusing an ambiguous state."
        )

    missing_audio_plugins = AUDIO_PLUGINS.keys() - present_audio_plugins
    if missing_audio_plugins and not check_only and not ensure_filtered:
        raise RuntimeError(
            "Expected all six targeted plugins in generated iOS metadata; missing: "
            + ", ".join(sorted(missing_audio_plugins))
        )

    if (
        not check_only
        and not ensure_filtered
        and registrant_references != expected_audio_plugins
    ):
        missing_registrations = set(AUDIO_PLUGINS) - set(registrant_references)
        unexpected_references = set(registrant_references) - set(AUDIO_PLUGINS)
        details = []
        if missing_registrations:
            details.append("missing: " + ", ".join(sorted(missing_registrations)))
        if unexpected_references:
            details.append("unexpected: " + ", ".join(sorted(unexpected_references)))
        raise RuntimeError(
            "Generated iOS registrant does not contain exactly the expected audio references ("
            + "; ".join(details)
            + ")."
        )

    _validate_retained_plugins(ios_plugins)
    if check_only or already_filtered:
        _validate_retained_registrations(registrant)

    remaining = [
        plugin
        for plugin in ios_plugins
        if plugin.get("name") not in AUDIO_PLUGINS
    ]

    if check_only:
        if len(remaining) != len(ios_plugins):
            raise RuntimeError("Audio plugins are still present in the generated iOS plugin list.")
        if registrant_references:
            raise RuntimeError(
                "Audio plugins are still present in GeneratedPluginRegistrant.m: "
                + ", ".join(registrant_references)
            )
        print("Verified: generated iOS plugin metadata and registrant exclude audio plugins.")
    elif already_filtered:
        if diagnostics_dir is not None:
            _write_diagnostics(
                diagnostics_dir,
                metadata_path.read_bytes(),
                registrant.encode("utf-8"),
            )
        print("Verified: iOS audio plugins are already excluded before CocoaPods integration.")
    else:
        filtered_registrant = (
            _filter_registrant(registrant)
            if registrant_is_complete
            else registrant
        )
        if _registrant_audio_references(filtered_registrant):
            raise RuntimeError("Audio plugin references remain in the generated iOS registrant.")
        _validate_retained_registrations(filtered_registrant)
        metadata["plugins"]["ios"] = (
            remaining if metadata_is_complete else ios_plugins
        )
        if metadata["plugins"].get("android") != original_android_plugins:
            raise RuntimeError("Android plugin metadata changed during iOS filtering.")
        expected_non_audio = [
            plugin for plugin in original_metadata["plugins"]["ios"]
            if plugin.get("name") not in AUDIO_PLUGINS
        ]
        if metadata["plugins"]["ios"] != expected_non_audio:
            raise RuntimeError("Unexpected non-audio iOS plugin metadata change.")

        metadata_bytes = (json.dumps(metadata, separators=(",", ":")) + "\n").encode("utf-8")
        registrant_bytes = filtered_registrant.encode("utf-8")
        _atomic_write(metadata_path, metadata_bytes)
        _atomic_write(registrant_path, registrant_bytes)

        if diagnostics_dir is not None:
            _write_diagnostics(diagnostics_dir, metadata_bytes, registrant_bytes)

        print("Excluded iOS audio plugins: " + ", ".join(sorted(AUDIO_PLUGINS)))
        print("Verified retained iOS plugins: " + ", ".join(sorted(RETAINED_IOS_PLUGINS)))
        if diagnostics_dir is not None:
            print(f"Saved post-filter inputs and hashes under {diagnostics_dir}")

    if check_pods:
        podfile_lock = project_root / "ios" / "Podfile.lock"
        if not podfile_lock.is_file():
            raise RuntimeError(f"Generated CocoaPods lockfile is missing: {podfile_lock}")
        lock_contents = podfile_lock.read_text(encoding="utf-8")
        pods = [
            plugin_name
            for plugin_name in AUDIO_PLUGINS
            if re.search(rf"(?m)^\s*(?:-\s*)?{re.escape(plugin_name)}(?:\s|\()", lock_contents)
        ]
        if pods:
            raise RuntimeError(
                "Audio plugin pods remain in ios/Podfile.lock: " + ", ".join(pods)
            )
        print("Verified: generated iOS Podfile.lock excludes audio plugin pods.")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--check-pods", action="store_true")
    parser.add_argument(
        "--ensure",
        action="store_true",
        help="filter fresh plugin metadata or verify an already-filtered state",
    )
    parser.add_argument("--diagnostics-dir", type=Path)
    parser.add_argument("--project-root", type=Path, default=Path.cwd())
    args = parser.parse_args()
    try:
        update_project(
            args.project_root.resolve(),
            args.check,
            args.check_pods,
            args.diagnostics_dir.resolve() if args.diagnostics_dir else None,
            args.ensure,
        )
    except (OSError, RuntimeError) as error:
        print(f"iOS audio plugin exclusion failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
