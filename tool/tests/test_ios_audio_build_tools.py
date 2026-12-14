import json
import plistlib
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import tool.disable_ios_audio_plugins as audio_filter
import tool.verify_ios_audio_build as build_verifier


def _registrant():
    sections = []
    for package, plugin_class in audio_filter.AUDIO_PLUGINS.items():
        sections.extend(
            [
                f"#if __has_include(<{package}/{plugin_class}.h>)",
                f"#import <{package}/{plugin_class}.h>",
                "#endif",
                "",
            ]
        )
    sections.extend(
        [
            "#import <firebase_auth/FLTFirebaseAuthPlugin.h>",
            "#import <firebase_core/FLTFirebaseCorePlugin.h>",
            "#import <cloud_firestore/FLTFirebaseFirestorePlugin.h>",
            "#import <firebase_messaging/FLTFirebaseMessagingPlugin.h>",
            "#import <video_player_avfoundation/FVPVideoPlayerPlugin.h>",
            "",
        ]
    )
    for _, plugin_class in audio_filter.AUDIO_PLUGINS.items():
        sections.append(
            f'[{plugin_class} registerWithRegistrar:[registry registrarForPlugin:@"{plugin_class}"]];'
        )
    sections.extend(
        [
            '[FLTFirebaseAuthPlugin registerWithRegistrar:[registry registrarForPlugin:@"FLTFirebaseAuthPlugin"]];',
            '[FLTFirebaseCorePlugin registerWithRegistrar:[registry registrarForPlugin:@"FLTFirebaseCorePlugin"]];',
            '[FLTFirebaseFirestorePlugin registerWithRegistrar:[registry registrarForPlugin:@"FLTFirebaseFirestorePlugin"]];',
            '[FLTFirebaseMessagingPlugin registerWithRegistrar:[registry registrarForPlugin:@"FLTFirebaseMessagingPlugin"]];',
            '[FVPVideoPlayerPlugin registerWithRegistrar:[registry registrarForPlugin:@"FVPVideoPlayerPlugin"]];',
        ]
    )
    return "\n".join(sections) + "\n"


def _metadata():
    return {
        "info": "generated",
        "plugins": {
            "ios": [
                {"name": name, "path": f"ios/{name}"}
                for name in (
                    list(audio_filter.AUDIO_PLUGINS)
                    + sorted(audio_filter.RETAINED_IOS_PLUGINS)
                )
            ],
            "android": [
                {"name": "firebase_auth", "path": "android/auth"},
                {"name": "firebase_core", "path": "android/core"},
                {"name": "cloud_firestore", "path": "android/firestore"},
                {"name": "firebase_messaging", "path": "android/messaging"},
                {"name": "video_player_android", "path": "android/video"},
            ],
        },
        "dependencyGraph": ["kept"],
    }


class AudioPluginFilterTests(unittest.TestCase):
    def setUp(self):
        self.temporary_directory = tempfile.TemporaryDirectory()
        self.root = Path(self.temporary_directory.name)
        (self.root / "ios" / "Runner").mkdir(parents=True)
        self.metadata_path = self.root / ".flutter-plugins-dependencies"
        self.registrant_path = self.root / "ios" / "Runner" / "GeneratedPluginRegistrant.m"
        self.metadata_path.write_text(json.dumps(_metadata()), encoding="utf-8")
        self.registrant_path.write_text(_registrant(), encoding="utf-8")
        (self.root / "ios" / "Podfile.lock").write_text("PODS:\n", encoding="utf-8")

    def tearDown(self):
        self.temporary_directory.cleanup()

    def test_filter_saves_verified_post_filter_inputs_and_preserves_android(self):
        original_android = json.loads(self.metadata_path.read_text(encoding="utf-8"))[
            "plugins"
        ]["android"]
        diagnostics = self.root / "build" / "diagnostics" / "post-filter"

        audio_filter.update_project(self.root, diagnostics_dir=diagnostics)

        filtered_metadata = json.loads(self.metadata_path.read_text(encoding="utf-8"))
        ios_names = {plugin["name"] for plugin in filtered_metadata["plugins"]["ios"]}
        self.assertFalse(ios_names & audio_filter.AUDIO_PLUGINS.keys())
        self.assertEqual(filtered_metadata["plugins"]["android"], original_android)
        self.assertEqual(
            self.registrant_path.read_bytes(),
            (diagnostics / "GeneratedPluginRegistrant.m").read_bytes(),
        )
        self.assertEqual(
            self.metadata_path.read_bytes(),
            (diagnostics / "flutter-plugins-dependencies.json").read_bytes(),
        )
        audio_filter.update_project(self.root, check_only=True, check_pods=True)
        build_verifier._check_filtered_inputs(self.root, self.root / "build" / "diagnostics")

    def test_podfile_ensure_refilters_regenerated_metadata_and_is_idempotent(self):
        diagnostics = self.root / "build" / "diagnostics" / "post-filter"
        original_registrant = _registrant()

        audio_filter.update_project(
            self.root,
            diagnostics_dir=diagnostics,
            ensure_filtered=True,
        )
        audio_filter.update_project(
            self.root,
            diagnostics_dir=diagnostics,
            ensure_filtered=True,
        )

        self.metadata_path.write_text(json.dumps(_metadata()), encoding="utf-8")
        audio_filter.update_project(
            self.root,
            diagnostics_dir=diagnostics,
            ensure_filtered=True,
        )
        self.registrant_path.write_text(original_registrant, encoding="utf-8")
        audio_filter.update_project(
            self.root,
            diagnostics_dir=diagnostics,
            ensure_filtered=True,
        )

        metadata = json.loads(self.metadata_path.read_text(encoding="utf-8"))
        ios_names = {plugin["name"] for plugin in metadata["plugins"]["ios"]}
        self.assertFalse(ios_names & audio_filter.AUDIO_PLUGINS.keys())
        self.assertEqual(
            metadata["plugins"]["android"],
            _metadata()["plugins"]["android"],
        )
        audio_filter.update_project(self.root, check_only=True)

    def test_podfile_ensure_fails_closed_on_partial_plugin_metadata(self):
        metadata = _metadata()
        metadata["plugins"]["ios"] = [
            plugin
            for plugin in metadata["plugins"]["ios"]
            if plugin["name"] != "record_ios"
        ]
        self.metadata_path.write_text(json.dumps(metadata), encoding="utf-8")

        with self.assertRaisesRegex(RuntimeError, "partially filtered"):
            audio_filter.update_project(self.root, ensure_filtered=True)

    def test_filter_fails_closed_before_writing_if_registration_is_incomplete(self):
        original_registrant = self.registrant_path.read_text(encoding="utf-8")
        incomplete = original_registrant.replace(
            '[RecordIosPlugin registerWithRegistrar:[registry registrarForPlugin:@"RecordIosPlugin"]];\n',
            "",
        )
        self.registrant_path.write_text(incomplete, encoding="utf-8")
        before_metadata = self.metadata_path.read_bytes()
        before_registrant = self.registrant_path.read_bytes()

        with self.assertRaisesRegex(RuntimeError, "registration call"):
            audio_filter.update_project(self.root)

        self.assertEqual(self.metadata_path.read_bytes(), before_metadata)
        self.assertEqual(self.registrant_path.read_bytes(), before_registrant)

    def test_filter_fails_closed_on_direct_swift_audio_registration_reference(self):
        self.registrant_path.write_text(
            self.registrant_path.read_text(encoding="utf-8")
            + "SwiftAssetsAudioPlayerPlugin.register(with: registrar)\n",
            encoding="utf-8",
        )

        with self.assertRaisesRegex(RuntimeError, "SwiftAssetsAudioPlayerPlugin"):
            audio_filter.update_project(self.root)

    def test_post_build_verifier_detects_regenerated_registrant(self):
        diagnostics = self.root / "build" / "diagnostics" / "post-filter"
        audio_filter.update_project(self.root, diagnostics_dir=diagnostics)
        self.registrant_path.write_text(
            self.registrant_path.read_text(encoding="utf-8")
            + "[AssetsAudioPlayerPlugin registerWithRegistrar:registrar];\n",
            encoding="utf-8",
        )

        with self.assertRaisesRegex(
            build_verifier.VerificationError, "changed after the post-filter snapshot"
        ):
            build_verifier._check_filtered_inputs(
                self.root, self.root / "build" / "diagnostics"
            )

    def test_post_build_verifier_detects_snapshot_tampering(self):
        diagnostics = self.root / "build" / "diagnostics" / "post-filter"
        audio_filter.update_project(self.root, diagnostics_dir=diagnostics)
        snapshot = diagnostics / "GeneratedPluginRegistrant.m"
        snapshot.write_text(
            snapshot.read_text(encoding="utf-8") + "// altered\n", encoding="utf-8"
        )

        with self.assertRaisesRegex(
            build_verifier.VerificationError, "does not match its filter manifest"
        ):
            build_verifier._check_filtered_inputs(
                self.root, self.root / "build" / "diagnostics"
            )

    def _disassembly(self, audio_reference=False):
        lines = [
            "+[GeneratedPluginRegistrant registerWithRegistry:]:",
            "0ffc: bl 0x2000 <_objc_msgSend> ; _OBJC_CLASS_$_FLTFirebaseAuthPlugin",
            "1000: bl 0x2000 <_objc_msgSend> ; _OBJC_CLASS_$_FLTFirebaseCorePlugin",
            "1004: bl 0x2000 <_objc_msgSend> ; _OBJC_CLASS_$_FLTFirebaseFirestorePlugin",
            "1008: bl 0x2000 <_objc_msgSend> ; _OBJC_CLASS_$_FLTFirebaseMessagingPlugin",
            "100c: bl 0x2000 <_objc_msgSend> ; _OBJC_CLASS_$_FVPVideoPlayerPlugin",
            "1010: adrp x1, registerWithRegistrar:",
        ]
        if audio_reference:
            lines.append("1010: adrp x0, _OBJC_CLASS_$_AssetsAudioPlayerPlugin")
        return "\n".join(lines)

    def _inspect_fake_method(self, disassembly):
        symbols = [
            (0x1000, "T", "+[GeneratedPluginRegistrant registerWithRegistry:]"),
            (0x1200, "T", "-[AppDelegate application:didFinishLaunchingWithOptions:]"),
            (0x1300, "T", "_$sSwiftAssetsAudioPlayerPlugin_register"),
        ]
        with patch.object(build_verifier, "_nm_symbols", return_value=(symbols, symbols[0])):
            with patch.object(build_verifier, "_run", return_value=disassembly):
                return build_verifier._inspect_registration_method(
                    self.root / "Runner",
                    self.root / "Runner.dSYM",
                    self.root / "build" / "diagnostics",
                )

    def test_binary_method_check_passes_for_clean_registration_references(self):
        result = self._inspect_fake_method(self._disassembly())

        self.assertEqual(result["binary_registration_check"], "passed")

    def test_native_linkage_check_rejects_audio_plugin_implementation_markers(self):
        output = "\n".join(build_verifier.RETAINED_REGISTRANT_CLASSES)
        output += "\nAssetsAudioPlayerPlugin\n"
        with patch.object(build_verifier, "_run", return_value=output):
            with self.assertRaisesRegex(
                build_verifier.VerificationError,
                "native implementation markers remain",
            ):
                build_verifier._inspect_native_audio_linkage(
                    self.root / "Runner", self.root / "build" / "diagnostics"
                )

    def test_native_linkage_check_passes_with_core_classes_and_no_audio_markers(self):
        output = "\n".join(build_verifier.RETAINED_REGISTRANT_CLASSES)
        with patch.object(build_verifier, "_run", return_value=output):
            report = build_verifier._inspect_native_audio_linkage(
                self.root / "Runner", self.root / "build" / "diagnostics"
            )

        self.assertEqual(report["native_audio_linkage_check"], "passed")
        self.assertFalse(report["native_audio_markers_found"])

    def test_native_linkage_check_requires_retained_core_plugin_classes(self):
        with patch.object(
            build_verifier,
            "_run",
            return_value="FLTFirebaseAuthPlugin\nFLTFirebaseCorePlugin\n",
        ):
            with self.assertRaisesRegex(
                build_verifier.VerificationError,
                "could not confirm retained plugin classes",
            ):
                build_verifier._inspect_native_audio_linkage(
                    self.root / "Runner", self.root / "build" / "diagnostics"
                )

    def test_binary_method_check_fails_closed_on_audio_reference(self):
        with tempfile.TemporaryDirectory() as temporary:
            with patch.object(build_verifier, "_nm_symbols") as nm_symbols:
                symbols = [
                    (0x1000, "T", "+[GeneratedPluginRegistrant registerWithRegistry:]"),
                    (0x1200, "T", "-[AppDelegate application:didFinishLaunchingWithOptions:]"),
                ]
                nm_symbols.return_value = (symbols, symbols[0])
                with patch.object(
                    build_verifier,
                    "_run",
                    return_value=self._disassembly(audio_reference=True),
                ):
                    with self.assertRaisesRegex(
                        build_verifier.VerificationError, "Audio registration references"
                    ):
                        build_verifier._inspect_registration_method(
                            self.root / "Runner",
                            self.root / "Runner.dSYM",
                            Path(temporary),
                        )

    def test_binary_method_check_is_inconclusive_without_resolved_plugin_references(self):
        with self.assertRaisesRegex(
            build_verifier.VerificationError, "INCONCLUSIVE"
        ):
            self._inspect_fake_method("1000: bl 0x2000 <_objc_msgSend>")

    def test_binary_method_check_is_inconclusive_if_disassembly_fails(self):
        symbols = [
            (0x1000, "T", "+[GeneratedPluginRegistrant registerWithRegistry:]"),
            (0x1200, "T", "-[AppDelegate application:didFinishLaunchingWithOptions:]"),
        ]
        with patch.object(build_verifier, "_nm_symbols", return_value=(symbols, symbols[0])):
            with patch.object(
                build_verifier,
                "_run",
                side_effect=build_verifier.VerificationError("unsupported option"),
            ):
                with self.assertRaisesRegex(
                    build_verifier.VerificationError, "INCONCLUSIVE"
                ):
                    build_verifier._inspect_registration_method(
                        self.root / "Runner",
                        self.root / "Runner.dSYM",
                        self.root / "build" / "diagnostics",
                    )

    def test_symbol_lookup_is_inconclusive_if_registrar_is_ambiguous(self):
        output = "\n".join(
            [
                "0000000100001000 T +[GeneratedPluginRegistrant registerWithRegistry:]",
                "0000000100002000 T +[GeneratedPluginRegistrant registerWithRegistry:]",
            ]
        )
        with patch.object(build_verifier, "_run", return_value=output):
            with self.assertRaisesRegex(
                build_verifier.VerificationError, "found 2 candidates"
            ):
                build_verifier._nm_symbols(self.root / "Runner.dSYM")

    def test_build_verifier_still_inspects_binary_after_input_check_failure(self):
        archive_app = (
            self.root
            / "build"
            / "ios"
            / "archive"
            / "Runner.xcarchive"
            / "Products"
            / "Applications"
            / "Runner.app"
        )
        archive_app.mkdir(parents=True)
        archive_runner = archive_app / "Runner"
        archive_runner.write_bytes(b"archive executable fixture")
        dsym_binary = (
            archive_app.parent.parent.parent
            / "dSYMs"
            / "Runner.app.dSYM"
            / "Contents"
            / "Resources"
            / "DWARF"
            / "Runner"
        )
        dsym_binary.parent.mkdir(parents=True)
        dsym_binary.write_bytes(b"dSYM executable fixture")
        info = {
            "CFBundleShortVersionString": "4.8.1",
            "CFBundleVersion": "234",
        }
        (self.root / "pubspec.yaml").write_text(
            "version: 4.8.1+234\n",
            encoding="utf-8",
        )
        with (archive_app / "Info.plist").open("wb") as file:
            plistlib.dump(info, file)
        extension = archive_app / "PlugIns" / "ImageNotification.appex"
        extension.mkdir(parents=True)
        with (extension / "Info.plist").open("wb") as file:
            plistlib.dump(info, file)
        ipa_dir = self.root / "build" / "ios" / "ipa"
        ipa_dir.mkdir(parents=True)
        ipa_path = ipa_dir / "Runner.ipa"
        ipa_path.write_bytes(b"IPA fixture")

        with patch.object(
            build_verifier,
            "_check_filtered_inputs",
            side_effect=build_verifier.VerificationError("registrant changed"),
        ):
            with patch.object(
                build_verifier, "_macho_uuids", return_value={"arm64": "fixture-uuid"}
            ):
                with patch.object(
                    build_verifier,
                    "_read_ipa",
                    return_value=(
                        ipa_path,
                        {
                            "CFBundleShortVersionString": "4.8.1",
                            "CFBundleVersion": "234",
                        },
                    ),
                ):
                    with patch.object(
                        build_verifier,
                        "_inspect_registration_method",
                        return_value={"binary_registration_check": "passed"},
                    ) as inspect_method:
                        with patch.object(
                            build_verifier,
                            "_inspect_native_audio_linkage",
                            return_value={"native_audio_linkage_check": "passed"},
                        ) as inspect_native:
                            report = build_verifier.verify_build(
                                self.root, self.root / "build" / "diagnostics"
                            )

        inspect_method.assert_called_once()
        inspect_native.assert_called_once()
        self.assertEqual(report["result"], "failed")
        self.assertEqual(report["binary_registration_check"], "passed")
        self.assertEqual(report["filtered_inputs_result"], "failed")
        self.assertEqual(report["release_version_result"], "passed")

    def test_build_verifier_reads_version_and_build_number_from_pubspec(self):
        (self.root / "pubspec.yaml").write_text(
            "version: 4.8.1+234\n",
            encoding="utf-8",
        )
        self.assertEqual(
            build_verifier._read_pubspec_version(self.root),
            ("4.8.1", "234"),
        )


if __name__ == "__main__":
    unittest.main()
