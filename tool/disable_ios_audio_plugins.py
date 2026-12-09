#!/usr/bin/env python3
"""Exclude audio plugins from the generated iOS registration for diagnostic builds."""

import argparse
import json
import re
import sys
from pathlib import Path


AUDIO_PLUGINS = {
    "assets_audio_player": "AssetsAudioPlayerPlugin",
    "assets_audio_player_web": "AssetsAudioPlayerWebPlugin",
    "audio_session": "AudioSessionPlugin",
    "just_audio": "JustAudioPlugin",
    "just_waveform": "JustWaveformPlugin",
    "record_ios": "RecordIosPlugin",
}


def _read_metadata(path):
    try:
        metadata = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as error:
        raise RuntimeError(f"Could not read Flutter plugin metadata at {path}: {error}") from error
    plugins = metadata.get("plugins")
    if not isinstance(plugins, dict) or not isinstance(plugins.get("ios"), list):
        raise RuntimeError("Flutter plugin metadata has no iOS plugin list.")
    return metadata


def _registrant_audio_references(source):
    return [
        name
        for name, plugin_class in AUDIO_PLUGINS.items()
        if name in source or plugin_class in source
    ]


def _filter_registrant(source):
    for package_name in AUDIO_PLUGINS:
        import_block = re.compile(
            rf"(?m)^#if __has_include\(<{re.escape(package_name)}/[^>]+>\)\n"
            rf".*?^#endif\n(?:\n)?",
            re.DOTALL,
        )
        source, removed_imports = import_block.subn("", source)
        if removed_imports > 1:
            raise RuntimeError(f"Multiple generated import blocks found for {package_name}.")

    for plugin_class in AUDIO_PLUGINS.values():
        source, removed_calls = re.subn(
            rf"(?m)^\s*\[{re.escape(plugin_class)} registerWithRegistrar:.*\n",
            "",
            source,
        )
        if removed_calls > 1:
            raise RuntimeError(f"Multiple generated registration calls found for {plugin_class}.")
    return source


def update_project(project_root, check_only=False, check_pods=False):
    metadata_path = project_root / ".flutter-plugins-dependencies"
    registrant_path = project_root / "ios" / "Runner" / "GeneratedPluginRegistrant.m"
    metadata = _read_metadata(metadata_path)
    registrant = registrant_path.read_text(encoding="utf-8")

    ios_plugins = metadata["plugins"]["ios"]
    remaining = [
        plugin
        for plugin in ios_plugins
        if plugin.get("name") not in AUDIO_PLUGINS
    ]
    references = _registrant_audio_references(registrant)

    if check_only:
        if len(remaining) != len(ios_plugins):
            raise RuntimeError("Audio plugins are still present in the generated iOS plugin list.")
        if references:
            raise RuntimeError(
                "Audio plugins are still present in GeneratedPluginRegistrant.m: "
                + ", ".join(references)
            )
        print("Verified: generated iOS plugin metadata and registrant exclude audio plugins.")
    else:
        metadata["plugins"]["ios"] = remaining
        filtered_registrant = _filter_registrant(registrant)
        if _registrant_audio_references(filtered_registrant):
            raise RuntimeError("Audio plugin references remain in the generated iOS registrant.")
        metadata_path.write_text(
            json.dumps(metadata, separators=(",", ":")) + "\n",
            encoding="utf-8",
        )
        if filtered_registrant != registrant:
            registrant_path.write_text(filtered_registrant, encoding="utf-8")
        print(
            "Excluded iOS audio plugins: "
            + ", ".join(sorted(set(plugin.get("name", "") for plugin in ios_plugins)
                               & AUDIO_PLUGINS.keys()))
        )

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
    parser.add_argument("--project-root", type=Path, default=Path.cwd())
    args = parser.parse_args()
    try:
        update_project(args.project_root.resolve(), args.check, args.check_pods)
    except (OSError, RuntimeError) as error:
        print(f"iOS audio plugin exclusion failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
