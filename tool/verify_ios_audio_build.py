#!/usr/bin/env python3
"""Fail-closed verification of filtered inputs and the compiled iOS IPA."""

import argparse
import hashlib
import json
import plistlib
import re
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path


AUDIO_PLUGINS = {
    "assets_audio_player": "AssetsAudioPlayerPlugin",
    "assets_audio_player_web": "AssetsAudioPlayerWebPlugin",
    "audio_session": "AudioSessionPlugin",
    "just_audio": "JustAudioPlugin",
    "just_waveform": "JustWaveformPlugin",
    "record_ios": "RecordIosPlugin",
}
AUDIO_REGISTRATION_IDENTIFIERS = {
    *AUDIO_PLUGINS,
    *AUDIO_PLUGINS.values(),
    "SwiftAssetsAudioPlayerPlugin",
    "SwiftAssetsAudioPlayerWebPlugin",
}
RETAINED_REGISTRANT_CLASSES = {
    "FLTFirebaseAuthPlugin",
    "FLTFirebaseCorePlugin",
    "FLTFirebaseFirestorePlugin",
    "FLTFirebaseMessagingPlugin",
    "FVPVideoPlayerPlugin",
}
RETAINED_IOS_PLUGINS = {
    "cloud_firestore",
    "firebase_auth",
    "firebase_core",
    "firebase_messaging",
    "video_player_avfoundation",
}
NATIVE_AUDIO_PLUGIN_MARKERS = {
    "AssetsAudioPlayerPlugin",
    "SwiftAssetsAudioPlayerPlugin",
    "AssetsAudioPlayerWebPlugin",
    "SwiftAssetsAudioPlayerWebPlugin",
    "AudioSessionPlugin",
    "JustAudioPlugin",
    "JustWaveformPlugin",
    "RecordIosPlugin",
}
METHOD_SYMBOL_MARKERS = ("GeneratedPluginRegistrant", "registerWithRegistry")
MIN_REGISTRATION_CALLS = len(RETAINED_REGISTRANT_CLASSES)


class VerificationError(RuntimeError):
    pass


def _run(command, *, cwd=None):
    result = subprocess.run(
        command,
        cwd=cwd,
        check=False,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
    )
    if result.returncode:
        raise VerificationError(
            f"Command failed ({result.returncode}): {' '.join(map(str, command))}\n"
            f"{result.stdout}"
        )
    return result.stdout


def _sha256(data):
    return hashlib.sha256(data).hexdigest()


def _read_pubspec_version(root):
    try:
        pubspec = (root / "pubspec.yaml").read_text(encoding="utf-8")
    except OSError as error:
        raise VerificationError(f"Could not read pubspec.yaml: {error}") from error
    match = re.search(
        r"(?m)^version:\s*(\d+\.\d+\.\d+)\+(\d+)\s*(?:#.*)?$",
        pubspec,
    )
    if match is None:
        raise VerificationError("pubspec.yaml has no valid version/build number.")
    return match.group(1), match.group(2)


def _check_filtered_inputs(root, diagnostics_dir):
    metadata_path = root / ".flutter-plugins-dependencies"
    registrant_path = root / "ios" / "Runner" / "GeneratedPluginRegistrant.m"
    post_filter_dir = diagnostics_dir / "post-filter"
    saved_metadata_path = post_filter_dir / "flutter-plugins-dependencies.json"
    saved_registrant_path = post_filter_dir / "GeneratedPluginRegistrant.m"
    filter_manifest_path = post_filter_dir / "filter-manifest.json"
    lock_path = root / "ios" / "Podfile.lock"

    required = (
        metadata_path,
        registrant_path,
        saved_metadata_path,
        saved_registrant_path,
        filter_manifest_path,
        lock_path,
    )
    missing = [str(path) for path in required if not path.is_file()]
    if missing:
        raise VerificationError("Required filtered build input is missing: " + ", ".join(missing))

    current_metadata = metadata_path.read_bytes()
    current_registrant = registrant_path.read_bytes()
    saved_metadata = saved_metadata_path.read_bytes()
    saved_registrant = saved_registrant_path.read_bytes()
    try:
        filter_manifest = json.loads(filter_manifest_path.read_text(encoding="utf-8"))
    except (OSError, UnicodeDecodeError, json.JSONDecodeError) as error:
        raise VerificationError(f"Post-filter manifest is invalid: {error}") from error
    if not isinstance(filter_manifest, dict):
        raise VerificationError("Post-filter manifest must be a JSON object.")
    if (
        filter_manifest.get("filtered_metadata_sha256") != _sha256(saved_metadata)
        or filter_manifest.get("filtered_registrant_sha256") != _sha256(saved_registrant)
        or filter_manifest.get("excluded_ios_plugins") != sorted(AUDIO_PLUGINS)
        or filter_manifest.get("retained_ios_plugins") != sorted(RETAINED_IOS_PLUGINS)
        or filter_manifest.get("android_plugins_unchanged") is not True
    ):
        raise VerificationError("Post-filter snapshot does not match its filter manifest.")
    if current_metadata != saved_metadata:
        raise VerificationError(
            ".flutter-plugins-dependencies changed after the post-filter snapshot."
        )
    if current_registrant != saved_registrant:
        raise VerificationError(
            "GeneratedPluginRegistrant.m changed after the post-filter snapshot."
        )

    try:
        metadata = json.loads(current_metadata.decode("utf-8"))
    except (UnicodeDecodeError, json.JSONDecodeError) as error:
        raise VerificationError(f"Filtered plugin metadata is invalid: {error}") from error

    if not isinstance(metadata, dict) or not isinstance(metadata.get("plugins"), dict):
        raise VerificationError("Filtered plugin metadata has an invalid structure.")
    ios_plugins = metadata["plugins"].get("ios")
    android_plugins = metadata["plugins"].get("android")
    if not isinstance(ios_plugins, list) or not isinstance(android_plugins, list):
        raise VerificationError("Filtered plugin metadata has invalid platform plugin lists.")
    if any(not isinstance(plugin, dict) for plugin in ios_plugins + android_plugins):
        raise VerificationError("Filtered plugin metadata contains an invalid plugin entry.")

    ios_names = {plugin.get("name") for plugin in ios_plugins}
    android_names = {plugin.get("name") for plugin in android_plugins}
    audio_left = AUDIO_PLUGINS.keys() & ios_names
    if audio_left:
        raise VerificationError(
            "Targeted audio plugins remain in iOS metadata: " + ", ".join(sorted(audio_left))
        )
    if not RETAINED_REGISTRANT_CLASSES:
        raise VerificationError("Internal retained-plugin verification set is empty.")
    if not RETAINED_IOS_PLUGINS <= ios_names:
        raise VerificationError("A required Firebase or video iOS plugin is absent.")
    if not {
        "cloud_firestore",
        "firebase_auth",
        "firebase_core",
        "firebase_messaging",
        "video_player_android",
    } <= android_names:
        raise VerificationError("A required Firebase or video Android plugin is missing.")

    try:
        registrant = current_registrant.decode("utf-8")
    except UnicodeDecodeError as error:
        raise VerificationError(f"Filtered plugin registrant is not UTF-8: {error}") from error
    leftovers = [
        identifier
        for identifier in AUDIO_REGISTRATION_IDENTIFIERS
        if identifier in registrant
    ]
    if leftovers:
        raise VerificationError(
            "Targeted audio references remain in GeneratedPluginRegistrant.m: "
            + ", ".join(sorted(set(leftovers)))
        )
    for plugin_class in RETAINED_REGISTRANT_CLASSES:
        if plugin_class not in registrant:
            raise VerificationError(
                f"Required non-audio registration is missing: {plugin_class}"
            )

    try:
        lock_contents = lock_path.read_text(encoding="utf-8")
    except UnicodeDecodeError as error:
        raise VerificationError(f"Generated Podfile.lock is not UTF-8: {error}") from error
    pods_left = [
        name
        for name in AUDIO_PLUGINS
        if re.search(rf"(?m)^\s*(?:-\s*)?{re.escape(name)}(?:\s|\()", lock_contents)
    ]
    if pods_left:
        raise VerificationError("Targeted audio pods remain: " + ", ".join(pods_left))

    return {
        "post_filter_manifest_sha256": _sha256(filter_manifest_path.read_bytes()),
        "post_filter_metadata_sha256": _sha256(current_metadata),
        "post_filter_registrant_sha256": _sha256(current_registrant),
        "audio_plugins_excluded": sorted(AUDIO_PLUGINS),
        "retained_ios_plugins": sorted(RETAINED_IOS_PLUGINS),
    }


def _macho_uuids(path):
    output = _run(["xcrun", "dwarfdump", "--uuid", str(path)])
    entries = {}
    for line in output.splitlines():
        match = re.search(r"UUID:\s+([0-9A-Fa-f-]+)\s+\(([^)]+)\)", line)
        if match:
            entries[match.group(2)] = match.group(1).lower()
    if not entries:
        raise VerificationError(f"Could not read Mach-O UUIDs from {path}.")
    return entries


def _read_ipa(ipa_path, temp_dir):
    try:
        with zipfile.ZipFile(ipa_path) as ipa:
            runner_paths = [
                name for name in ipa.namelist()
                if re.fullmatch(r"Payload/[^/]+\.app/Runner", name)
            ]
            info_paths = [
                name for name in ipa.namelist()
                if re.fullmatch(r"Payload/[^/]+\.app/Info\.plist", name)
            ]
            if len(runner_paths) != 1 or len(info_paths) != 1:
                raise VerificationError(
                    "IPA must contain exactly one Runner.app executable and Info.plist."
                )
            runner_binary = temp_dir / "Runner-from-IPA"
            runner_binary.write_bytes(ipa.read(runner_paths[0]))
            info = plistlib.loads(ipa.read(info_paths[0]))
            if not isinstance(info, dict):
                raise VerificationError("IPA Runner Info.plist must be a dictionary.")
    except (OSError, zipfile.BadZipFile, KeyError, plistlib.InvalidFileException) as error:
        raise VerificationError(f"Could not inspect IPA {ipa_path}: {error}") from error
    return runner_binary, info


def _nm_symbols(dsym_binary):
    output = _run(["xcrun", "nm", "-arch", "arm64", "-a", "-n", str(dsym_binary)])
    parsed = []
    for line in output.splitlines():
        match = re.match(r"^\s*([0-9a-fA-F]+)\s+([A-Za-z])\s+(.+?)\s*$", line)
        if match:
            parsed.append((int(match.group(1), 16), match.group(2), match.group(3)))

    candidates = [
        symbol
        for symbol in parsed
        if symbol[1] == "T"
        and all(marker in symbol[2] for marker in METHOD_SYMBOL_MARKERS)
    ]
    if len(candidates) != 1:
        raise VerificationError(
            "INCONCLUSIVE: could not uniquely isolate "
            "+[GeneratedPluginRegistrant registerWithRegistry:] "
            f"from the matching dSYM symbol table (found {len(candidates)} candidates)."
        )
    return parsed, candidates[0]


def _inspect_registration_method(runner_binary, dsym_binary, diagnostics_dir):
    diagnostics_dir.mkdir(parents=True, exist_ok=True)
    _, method = _nm_symbols(dsym_binary)
    try:
        disassembly = _run(
            [
                "xcrun",
                "llvm-objdump",
                "--macho",
                "--disassemble",
                "--symbolize-operands",
                f"--disassemble-symbols={method[2]}",
                str(runner_binary),
            ]
        )
    except VerificationError as error:
        raise VerificationError(
            "INCONCLUSIVE: Xcode's disassembler could not isolate the registrar method: "
            + str(error)
        ) from error

    if disassembly.count(method[2]) != 1:
        raise VerificationError(
            "INCONCLUSIVE: disassembler output did not identify exactly one registrar method."
        )
    disassembly_path = (
        diagnostics_dir / "GeneratedPluginRegistrant.registerWithRegistry.disassembly.txt"
    )
    disassembly_path.write_text(disassembly, encoding="utf-8")

    instruction_lines = [
        line for line in disassembly.splitlines()
        if re.match(r"^\s*[0-9a-fA-F]+:\s+", line)
    ]
    if not instruction_lines:
        raise VerificationError(
            "INCONCLUSIVE: Xcode's disassembler returned no instructions for the isolated method."
        )
    method_text = "\n".join(instruction_lines)

    visible_retained_refs = {
        name for name in RETAINED_REGISTRANT_CLASSES if name in method_text
    }
    if visible_retained_refs != RETAINED_REGISTRANT_CLASSES:
        missing = RETAINED_REGISTRANT_CLASSES - visible_retained_refs
        raise VerificationError(
            "INCONCLUSIVE: disassembly did not symbolically resolve retained registration "
            "references: " + ", ".join(sorted(missing))
        )

    call_lines = [
        line for line in instruction_lines
        if re.search(r"\b(?:bl|blr|blraa|blrab)\b", line)
        and "objc_msgSend" in line
    ]
    if len(call_lines) < MIN_REGISTRATION_CALLS:
        raise VerificationError(
            "INCONCLUSIVE: disassembly did not expose enough Objective-C registration "
            f"call sites (objc_msgSend calls={len(call_lines)})."
        )

    forbidden = sorted(
        identifier
        for identifier in AUDIO_REGISTRATION_IDENTIFIERS
        if identifier in method_text
    )
    if forbidden:
        raise VerificationError(
            "Audio registration references are present in the compiled registrant method: "
            + ", ".join(forbidden)
        )

    return {
        "method_symbol": method[2],
        "method_instruction_count": len(instruction_lines),
        "method_disassembly": str(disassembly_path),
        "audio_check_scope": "GeneratedPluginRegistrant registration method instructions only",
        "binary_registration_check": "passed",
    }


def _inspect_native_audio_linkage(runner_binary, diagnostics_dir):
    strings = _run(["strings", "-a", str(runner_binary)])
    if not strings.strip():
        raise VerificationError(
            "INCONCLUSIVE: no native strings could be read from the IPA Runner executable."
        )

    audio_markers = sorted(
        marker for marker in NATIVE_AUDIO_PLUGIN_MARKERS if marker in strings
    )
    if audio_markers:
        raise VerificationError(
            "Audio plugin native implementation markers remain in the IPA Runner executable: "
            + ", ".join(audio_markers)
        )

    retained_markers = sorted(
        marker for marker in RETAINED_REGISTRANT_CLASSES if marker in strings
    )
    if set(retained_markers) != RETAINED_REGISTRANT_CLASSES:
        missing = RETAINED_REGISTRANT_CLASSES - set(retained_markers)
        raise VerificationError(
            "INCONCLUSIVE: native string scan could not confirm retained plugin classes: "
            + ", ".join(sorted(missing))
        )

    diagnostics_dir.mkdir(parents=True, exist_ok=True)
    report_path = diagnostics_dir / "Runner.native-linkage-scan.txt"
    report_path.write_text(
        "\n".join(
            [
                "binary=IPA Runner executable",
                "result=passed",
                "audio_plugin_native_markers=none",
                "retained_native_plugin_classes=" + ",".join(retained_markers),
            ]
        )
        + "\n",
        encoding="utf-8",
    )
    return {
        "native_audio_linkage_check": "passed",
        "native_audio_markers_found": [],
        "retained_native_plugin_classes": retained_markers,
        "native_linkage_scan": str(report_path),
    }


def verify_build(root, diagnostics_dir):
    report = {
        "result": "failed",
        "binary_registration_check": "not_run",
        "native_audio_linkage_check": "not_run",
        "verification_errors": [],
    }

    def record_error(check, error):
        message = str(error)
        result = "inconclusive" if "INCONCLUSIVE" in message else "failed"
        report[f"{check}_result"] = result
        if check == "binary_registration":
            report["binary_registration_check"] = result
            report["binary_registration_error"] = message
        elif check == "native_audio_linkage":
            report["native_audio_linkage_check"] = result
            report["native_audio_linkage_error"] = message
        report["verification_errors"].append(
            {"check": check, "result": result, "message": message}
        )

    expected_version = None
    expected_build_number = None
    try:
        expected_version, expected_build_number = _read_pubspec_version(root)
        report["expected_version"] = expected_version
        report["expected_build_number"] = expected_build_number
    except VerificationError as error:
        record_error("pubspec_version", error)

    try:
        try:
            report.update(_check_filtered_inputs(root, diagnostics_dir))
            report["filtered_inputs_result"] = "passed"
        except (OSError, VerificationError) as error:
            record_error("filtered_inputs", error)

        archive = root / "build" / "ios" / "archive" / "Runner.xcarchive"
        archive_app = archive / "Products" / "Applications" / "Runner.app"
        archive_runner = archive_app / "Runner"
        dsym_binary = (
            archive / "dSYMs" / "Runner.app.dSYM" / "Contents" / "Resources" / "DWARF" / "Runner"
        )
        ipa_paths = sorted((root / "build" / "ios" / "ipa").glob("*.ipa"))
        if len(ipa_paths) != 1:
            raise VerificationError(f"Expected exactly one IPA; found {len(ipa_paths)}.")
        if not archive_runner.is_file() or not dsym_binary.is_file():
            raise VerificationError("Runner archive executable or matching dSYM is missing.")

        archive_uuids = _macho_uuids(archive_runner)
        dsym_uuids = _macho_uuids(dsym_binary)
        report["archive_runner_macho_uuids"] = archive_uuids
        report["dsym_macho_uuids"] = dsym_uuids
        if archive_uuids != dsym_uuids:
            record_error(
                "archive_dsym_identity",
                VerificationError(
                    f"Archive Runner/dSYM UUID mismatch: {archive_uuids} vs {dsym_uuids}"
                ),
            )
        archive_version = None
        archive_build_number = None
        try:
            archive_info = plistlib.loads((archive_app / "Info.plist").read_bytes())
            if not isinstance(archive_info, dict):
                raise VerificationError("Archive Runner Info.plist must be a dictionary.")
            archive_version = archive_info.get("CFBundleShortVersionString")
            archive_build_number = archive_info.get("CFBundleVersion")
        except (OSError, plistlib.InvalidFileException, VerificationError) as error:
            record_error("archive_version_metadata", error)

        extension_info_path = (
            archive_app / "PlugIns" / "ImageNotification.appex" / "Info.plist"
        )
        extension_version = None
        extension_build_number = None
        try:
            extension_info = plistlib.loads(extension_info_path.read_bytes())
            if not isinstance(extension_info, dict):
                raise VerificationError(
                    "Notification extension Info.plist must be a dictionary."
                )
            extension_version = extension_info.get("CFBundleShortVersionString")
            extension_build_number = extension_info.get("CFBundleVersion")
        except (OSError, plistlib.InvalidFileException, VerificationError) as error:
            record_error("notification_extension_version", error)

        if not all(
            (archive_version, archive_build_number, extension_version, extension_build_number)
        ):
            record_error(
                "version_metadata",
                VerificationError("Archive app or extension version metadata is incomplete."),
            )
        report["archive_version"] = archive_version
        report["archive_build_number"] = archive_build_number
        report["notification_extension_version"] = extension_version
        report["notification_extension_build_number"] = extension_build_number
        if expected_version is not None and expected_build_number is not None:
            if (
                archive_version != expected_version
                or archive_build_number != expected_build_number
                or extension_version != expected_version
                or extension_build_number != expected_build_number
            ):
                record_error(
                    "release_version",
                    VerificationError(
                        "Runner or notification extension version/build metadata "
                        f"does not match pubspec.yaml ({expected_version} "
                        f"{expected_build_number})."
                    ),
                )
            else:
                report["release_version_result"] = "passed"

        with tempfile.TemporaryDirectory(prefix="danzing-ipa-") as temp:
            ipa_runner, ipa_info = _read_ipa(ipa_paths[0], Path(temp))
            report["ipa_version"] = ipa_info.get("CFBundleShortVersionString")
            report["ipa_build_number"] = ipa_info.get("CFBundleVersion")
            report["ipa_path"] = str(ipa_paths[0])
            ipa_uuids = _macho_uuids(ipa_runner)
            report["ipa_macho_uuids"] = ipa_uuids
            try:
                report.update(_inspect_native_audio_linkage(ipa_runner, diagnostics_dir))
            except (OSError, VerificationError) as error:
                record_error("native_audio_linkage", error)
            if archive_uuids != ipa_uuids:
                record_error(
                    "ipa_archive_identity",
                    VerificationError(
                        f"IPA/archive Runner UUID mismatch: {ipa_uuids} vs {archive_uuids}"
                    ),
                )
            if archive_version is not None and archive_build_number is not None and (
                report["ipa_version"] != archive_version
                or report["ipa_build_number"] != archive_build_number
            ):
                record_error(
                    "ipa_archive_version",
                    VerificationError(
                        "IPA and archive version/build metadata do not match."
                    ),
                )
            if (
                extension_version is not None
                and extension_build_number is not None
                and archive_version is not None
                and archive_build_number is not None
                and (
                    extension_version != archive_version
                    or extension_build_number != archive_build_number
                )
            ):
                record_error(
                    "notification_extension_version",
                    VerificationError(
                        "Notification extension version/build metadata does not match Runner."
                    ),
                )

            if ipa_uuids != dsym_uuids:
                record_error(
                    "binary_registration",
                    VerificationError(
                        "INCONCLUSIVE: the IPA executable does not match the dSYM; "
                        "cannot safely map the registration method."
                    ),
                )
            else:
                try:
                    report.update(
                        _inspect_registration_method(
                            ipa_runner, dsym_binary, diagnostics_dir
                        )
                    )
                except (OSError, VerificationError) as error:
                    record_error("binary_registration", error)

    except VerificationError as error:
        record_error("build_artifacts", error)
    except OSError as error:
        record_error("build_artifacts", error)
    finally:
        if not report["verification_errors"]:
            report["result"] = "passed"
        elif all(
            error["result"] == "inconclusive"
            for error in report["verification_errors"]
        ):
            report["result"] = "inconclusive"
        else:
            report["result"] = "failed"
        diagnostics_dir.mkdir(parents=True, exist_ok=True)
        report_path = diagnostics_dir / "audio-build-verification.json"
        report_path.write_text(
            json.dumps(report, indent=2, sort_keys=True) + "\n", encoding="utf-8"
        )
    return report


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", type=Path, default=Path.cwd())
    parser.add_argument(
        "--diagnostics-dir",
        type=Path,
        default=Path("build/diagnostics"),
    )
    args = parser.parse_args()
    root = args.root.resolve()
    diagnostics_dir = (
        (root / args.diagnostics_dir).resolve()
        if not args.diagnostics_dir.is_absolute()
        else args.diagnostics_dir.resolve()
    )
    try:
        report = verify_build(root, diagnostics_dir)
    except OSError as error:
        print(str(error), file=sys.stderr)
        return 1
    print(json.dumps(report, indent=2, sort_keys=True))
    return 0 if report["result"] == "passed" else 1


if __name__ == "__main__":
    raise SystemExit(main())
