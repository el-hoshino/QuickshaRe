#!/bin/bash
set -euo pipefail

case "${1:-all}" in
  ci) schemes=(AppPackageTests) ;;
  ui) schemes=(QuickshaRe) ;;
  all) schemes=(AppPackageTests QuickshaRe) ;;
  *) echo "Usage: $0 [ci|ui|all]" >&2; exit 2 ;;
esac

cd "$(dirname "$0")/.."
root=$(mktemp -d "${RUNNER_TEMP:-${TMPDIR:-/tmp}}/quickshare-ci.XXXXXXXX")
device=
cleanup() {
  if [[ -n "$device" ]]; then
    xcrun simctl shutdown "$device" 2>/dev/null || true
    xcrun simctl delete "$device"
  fi
  rm -rf "$root"
}
trap cleanup EXIT

# UI tests modify saved codes and preferences. Never reuse a developer's device.
device=$(xcrun simctl create "QuickshaRe CI" "${IPHONE_MODEL:-iPhone 18 Pro}")
build=(xcodebuild -workspace QuickshaRe.xcworkspace -derivedDataPath "$root/DerivedData"
       -IDEBuildLocationStyle=Unique -disableAutomaticPackageResolution)
for scheme in "${schemes[@]}"; do
  "${build[@]}" -scheme "$scheme" -destination "platform=iOS Simulator,id=$device" \
    -parallel-testing-enabled NO test
done

if [[ ${1:-all} == ui ]]; then
  exit 0
fi

# Exercise the Release build and share extension without signing or uploading.
"${build[@]}" -scheme QuickshaRe -destination "generic/platform=iOS" \
  -archivePath "$root/QuickshaRe.xcarchive" CODE_SIGNING_ALLOWED=NO archive
