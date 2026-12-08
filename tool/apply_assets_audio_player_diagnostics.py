#!/usr/bin/env python3
"""Apply temporary registration log markers to the pinned audio plugin checkout."""

import argparse
import json
import os
import re
import sys
from pathlib import Path
from urllib.parse import unquote, urlsplit


PINNED_PLUGIN_REVISION = "243f9533279b73fa9dae345cc96e5d7d84cac0ac"
MARKER = "[danZING][assets_audio_player]"


def resolve_package_root(root_uri, config_path):
    parsed = urlsplit(root_uri)
    if parsed.scheme == "file":
        uri_path = unquote(parsed.path)
        if os.name == "nt" and re.match(r"^/[A-Za-z]:/", uri_path):
            uri_path = uri_path[1:]
        return Path(uri_path)
    return (config_path.parent / unquote(root_uri)).resolve()


def locate_plugin():
    config_path = Path(".dart_tool/package_config.json").resolve()
    if not config_path.is_file():
        raise RuntimeError("Run `flutter pub get` before applying plugin diagnostics.")

    config = json.loads(config_path.read_text(encoding="utf-8"))
    entries = [item for item in config["packages"] if item["name"] == "assets_audio_player"]
    if len(entries) != 1:
        raise RuntimeError("Expected exactly one assets_audio_player package in package_config.json.")

    lock_text = Path("pubspec.lock").read_text(encoding="utf-8")
    if PINNED_PLUGIN_REVISION not in lock_text:
        raise RuntimeError("pubspec.lock does not contain the expected assets_audio_player revision.")

    root = resolve_package_root(entries[0]["rootUri"], config_path)
    package_manifest = root / "pubspec.yaml"
    if not package_manifest.is_file():
        raise RuntimeError("Resolved assets_audio_player package has no pubspec.yaml.")
    if not re.search(r"(?m)^version:\s*3\.1\.1\s*$", package_manifest.read_text(encoding="utf-8")):
        raise RuntimeError("Resolved assets_audio_player version is not 3.1.1.")
    return root


PATCHES = (
    (
        "ios/Classes/AssetsAudioPlayerPlugin.m",
        """+ (void)registerWithRegistrar:(NSObject<FlutterPluginRegistrar>*)registrar {
  [SwiftAssetsAudioPlayerPlugin registerWithRegistrar:registrar];
}""",
        f""" + (void)registerWithRegistrar:(NSObject<FlutterPluginRegistrar>*)registrar {{
  NSLog(@"{MARKER} Objective-C registration: begin");
  [SwiftAssetsAudioPlayerPlugin registerWithRegistrar:registrar];
  NSLog(@"{MARKER} Objective-C registration: complete");
}}""".lstrip(),
    ),
    (
        "ios/Classes/SwiftAssetsAudioPlayerPlugin.swift",
        """  public static func register(with registrar: FlutterPluginRegistrar) {
    let music = Music(messenger: registrar.messenger(), registrar: registrar)
    music.start()
  }""",
        f"""  public static func register(with registrar: FlutterPluginRegistrar) {{
    NSLog("{MARKER} Swift registration: begin")
    NSLog("{MARKER} messenger acquisition: begin")
    let messenger = registrar.messenger()
    NSLog("{MARKER} messenger acquisition: complete")
    NSLog("{MARKER} Music initialization: begin")
    let music = Music(messenger: messenger, registrar: registrar)
    NSLog("{MARKER} Music initialization: complete")
    NSLog("{MARKER} Music.start: begin")
    music.start()
    NSLog("{MARKER} Music.start: complete")
    NSLog("{MARKER} Swift registration: complete")
  }}""",
    ),
    (
        "darwin/Classes/Music.swift",
        """    init(messenger: FlutterBinaryMessenger, registrar: FlutterPluginRegistrar) {
        self.channel = FlutterMethodChannel(name: "assets_audio_player", binaryMessenger: messenger)
        self.registrar = registrar
    }""",
        f"""    init(messenger: FlutterBinaryMessenger, registrar: FlutterPluginRegistrar) {{
        #if os(iOS)
        NSLog("{MARKER} Music initializer channel creation: begin")
        #endif
        self.channel = FlutterMethodChannel(name: "assets_audio_player", binaryMessenger: messenger)
        #if os(iOS)
        NSLog("{MARKER} Music initializer channel creation: complete")
        #endif
        self.registrar = registrar
        #if os(iOS)
        NSLog("{MARKER} Music initializer: complete")
        #endif
    }}""",
    ),
    (
        "darwin/Classes/Music.swift",
        (
            "    func start(){\n"
            "        #if os(iOS)\n"
            "        self.registrar.addApplicationDelegate(self)\n"
            "        #endif\n"
            "        \n"
            "        channel.setMethodCallHandler({(call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in"
        ),
        (
            f"    func start(){{\n"
            f"        #if os(iOS)\n"
            f"        NSLog(\"{MARKER} application delegate registration: begin\")\n"
            f"        self.registrar.addApplicationDelegate(self)\n"
            f"        NSLog(\"{MARKER} application delegate registration: complete\")\n"
            f"        NSLog(\"{MARKER} method handler installation: begin\")\n"
            f"        #endif\n"
            "        \n"
            "        channel.setMethodCallHandler({(call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in"
        ),
    ),
    (
        "darwin/Classes/Music.swift",
        (
            "            }\n"
            "        })\n"
            "    }\n"
            "    \n"
            "}\n"
            "\n"
            "class AssetAudioPlayerError {"
        ),
        (
            "            }\n"
            "        })\n"
            "        #if os(iOS)\n"
            f"        NSLog(\"{MARKER} method handler installation: complete\")\n"
            "        #endif\n"
            "    }\n"
            "    \n"
            "}\n"
            "\n"
            "class AssetAudioPlayerError {"
        ),
    ),
)


def apply_or_check(root, check_only):
    touched = set()
    patchable = 0
    for relative_path, original, instrumented in PATCHES:
        path = root / relative_path
        if not path.is_file():
            raise RuntimeError(f"Expected plugin source file is missing: {relative_path}")
        source = path.read_text(encoding="utf-8")
        if instrumented in source:
            print(f"Already instrumented: {relative_path}")
            continue
        if original not in source:
            raise RuntimeError(f"Unexpected plugin source; refusing to patch {relative_path}.")
        patchable += 1
        if not check_only:
            path.write_text(source.replace(original, instrumented, 1), encoding="utf-8")
            touched.add(relative_path)
            print(f"Instrumented: {relative_path}")
        else:
            print(f"Patch verified: {relative_path}")

    if check_only and patchable == 0:
        print("All diagnostic markers are already present.")
    if touched:
        print(f"Applied diagnostic markers to {len(touched)} plugin source file(s).")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true", help="verify patch applicability without editing the Pub cache")
    args = parser.parse_args()
    try:
        apply_or_check(locate_plugin(), args.check)
    except (OSError, KeyError, json.JSONDecodeError, RuntimeError) as error:
        print(f"Audio plugin diagnostic patch failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
