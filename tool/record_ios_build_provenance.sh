#!/bin/bash
set -euo pipefail

diagnostics_dir="${CM_BUILD_DIR:-$PWD}/build/diagnostics"
mkdir -p "$diagnostics_dir"
provenance_file="$diagnostics_dir/build-provenance.txt"

actual_commit="$(git rev-parse HEAD)"
expected_commit="${CM_COMMIT:-}"
branch="${CM_BRANCH:-}"
workflow_id="${CM_WORKFLOW_ID:-}"

if [[ -z "$expected_commit" || "$actual_commit" != "$expected_commit" ]]; then
  echo "Codemagic commit does not match the checked-out Git revision." >&2
  echo "CM_COMMIT=${expected_commit:-<unset>} HEAD=$actual_commit" >&2
  exit 1
fi

if [[ -z "$branch" || -z "$workflow_id" ]]; then
  echo "Codemagic branch/workflow identity is missing; provenance is inconclusive." >&2
  echo "CM_BRANCH=${branch:-<unset>} CM_WORKFLOW_ID=${workflow_id:-<unset>}" >&2
  exit 1
fi

if ! git diff --quiet HEAD -- codemagic.yaml ios/Podfile tool/disable_ios_audio_plugins.py \
  tool/record_ios_build_provenance.sh tool/verify_ios_audio_build.py \
  tool/verify_ios_diagnostic_artifacts.sh tool/preflight_ios_binary_tools.sh \
  tool/tests/test_ios_audio_build_tools.py; then
  echo "A build-control source file differs from the checked-out commit." >&2
  exit 1
fi

{
  printf 'commit=%s\n' "$actual_commit"
  printf 'codemagic_commit=%s\n' "$expected_commit"
  printf 'branch=%s\n' "$branch"
  printf 'workflow_key=danzing-ios\n'
  printf 'workflow_id=%s\n' "$workflow_id"
  printf 'workflow_name=%s\n' "${CM_WORKFLOW_NAME:-<unset>}"
  printf 'build_id=%s\n' "${CM_BUILD_ID:-<unset>}"
  printf 'build_number=%s\n' "${CM_BUILD_NUMBER:-<unset>}"
  printf 'flutter_version:\n'
  flutter --version
  printf 'xcode_version:\n'
  xcodebuild -version
  printf 'sha256:\n'
  shasum -a 256 codemagic.yaml ios/Podfile \
    tool/disable_ios_audio_plugins.py \
    tool/preflight_ios_binary_tools.sh \
    tool/record_ios_build_provenance.sh \
    tool/verify_ios_audio_build.py \
    tool/verify_ios_diagnostic_artifacts.sh \
    tool/tests/test_ios_audio_build_tools.py
} | tee "$provenance_file"
