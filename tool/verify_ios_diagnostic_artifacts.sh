#!/bin/bash
set -euo pipefail

archive="build/ios/archive/Runner.xcarchive"
runner_binary="$archive/Products/Applications/Runner.app/Runner"
runner_dsym="$archive/dSYMs/Runner.app.dSYM"
dsym_binary="$runner_dsym/Contents/Resources/DWARF/Runner"
dsym_zip="build/ios/archive/Runner.app.dSYM.zip"
podfile_lock="ios/Podfile.lock"
runner_app="$archive/Products/Applications/Runner.app"
runner_info="$runner_app/Info.plist"
extension_info="$runner_app/PlugIns/ImageNotification.appex/Info.plist"

for required_path in "$archive" "$runner_binary" "$runner_dsym" "$dsym_binary"; do
  if [[ ! -e "$required_path" ]]; then
    echo "Required diagnostic archive path is missing: $required_path" >&2
    exit 1
  fi
done

ipa_path="$(find build/ios/ipa -maxdepth 1 -type f -name '*.ipa' -print -quit)"
if [[ -z "$ipa_path" ]]; then
  echo "No IPA was produced in build/ios/ipa." >&2
  exit 1
fi

if [[ ! -s "$podfile_lock" ]]; then
  echo "Generated CocoaPods lockfile is missing or empty: $podfile_lock" >&2
  exit 1
fi

for info_plist in "$runner_info" "$extension_info"; do
  if [[ ! -s "$info_plist" ]]; then
    echo "Expected app or notification extension Info.plist is missing: $info_plist" >&2
    exit 1
  fi
done

runner_short_version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$runner_info")"
runner_build_version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$runner_info")"
extension_short_version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$extension_info")"
extension_build_version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$extension_info")"

if [[ "$runner_short_version" != "4.7.9" || "$runner_build_version" != "232" ||
      "$extension_short_version" != "$runner_short_version" ||
      "$extension_build_version" != "$runner_build_version" ]]; then
  echo "App and notification extension versions do not match the requested 4.7.9 (232)." >&2
  echo "Runner: $runner_short_version ($runner_build_version)" >&2
  echo "Extension: $extension_short_version ($extension_build_version)" >&2
  exit 1
fi

runner_uuids="$(xcrun dwarfdump --uuid "$runner_binary" | awk '{ print $2, $3 }' | sort)"
dsym_uuids="$(xcrun dwarfdump --uuid "$dsym_binary" | awk '{ print $2, $3 }' | sort)"

if [[ -z "$runner_uuids" || "$runner_uuids" != "$dsym_uuids" ]]; then
  echo "Runner executable and dSYM UUIDs do not match." >&2
  echo "Runner UUIDs: $runner_uuids" >&2
  echo "dSYM UUIDs: $dsym_uuids" >&2
  exit 1
fi

printf 'Verified matching Runner UUIDs:\n%s\n' "$runner_uuids"
echo "Verified IPA: $ipa_path"
echo "Verified app and notification extension versions: $runner_short_version ($runner_build_version)"

ditto -c -k --sequesterRsrc --keepParent "$runner_dsym" "$dsym_zip"
unzip -tqq "$dsym_zip"
echo "Created and verified standalone Runner dSYM: $dsym_zip"
