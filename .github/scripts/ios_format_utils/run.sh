#!/usr/bin/env bash
# Compiles the iOS plugin's FormatUtils.swift together with test shims and runs the format
# selection tests on the macOS host. Needs Xcode command line tools, not a simulator.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$here/../../.." && pwd)"
sources="$repo_root/packages/camera_avfoundation/ios/camera_extended_ios/Sources/camera_avfoundation"
out_dir="$(mktemp -d)"
trap 'rm -rf "$out_dir"' EXIT

xcrun swiftc \
  -o "$out_dir/format_utils_tests" \
  "$here/Shims.swift" \
  "$sources/CaptureDeviceFormat.swift" \
  "$sources/FormatUtils.swift" \
  "$here/main.swift"

"$out_dir/format_utils_tests"
