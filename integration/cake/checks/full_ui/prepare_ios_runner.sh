#!/usr/bin/env bash
# Used only on the disposable GitHub ARM64 macOS runner after CocoaPods setup.
set -euo pipefail
test "${RUNNER_ENVIRONMENT:-}" = github-hosted
test "${RUNNER_OS:-}" = macOS
test "$(uname -m)" = arm64
test -d ios/MoneroWallet.xcframework
test -d ios/Pods
df -h .

# Keep the selected Xcode, including its SDKs and all simulator runtimes.
selected=$(cd "$(xcode-select -p)/../.." && pwd -P)
[[ "$selected" == /Applications/Xcode*.app ]] && test -d "$selected/Contents/Developer" || exit 1
for installation in /Applications/Xcode*.app; do
  [[ -d "$installation" && ! -L "$installation" ]] || continue
  [[ "$installation" -ef "$selected" ]] && continue
  sudo rm -rf -- "$installation"
done

# Native products are in their XCFrameworks now. Remove intermediate build
# outputs and package mirrors only; the working Dart packages remain available.
rm -rf -- ios/tmp scripts/monero_c/release scripts/ios/tmp_mweb_frameworks
go clean -cache -modcache
rm -rf -- "${PUB_CACHE:?}/git/cache"
find . -type d -path '*/.dart_tool/build' -prune -exec rm -rf -- {} +
rustup target add aarch64-apple-ios-sim
if [[ "$(rustup show active-toolchain)" != stable-* ]]; then
  rustup target add --toolchain stable aarch64-apple-ios-sim
fi

# Icon Composer packages require Xcode 26. The older SDK on this runner
# accepts Cake's own 1024px icon as a universal iOS app icon.
xcode_version=$(xcodebuild -version | awk '$1 == "Xcode" {print $2}')
if (( ${xcode_version%%.*} < 26 )); then
  icons=ios/Runner/Assets.xcassets/AppIcon.appiconset
  mkdir -p "$icons"
  cp assets/images/cakewallet_icon_1024.png "$icons/Cake.png"
  cat > "$icons/Contents.json" <<'JSON'
{"images":[{"filename":"Cake.png","idiom":"universal","platform":"ios","size":"1024x1024"}],"info":{"author":"xcode","version":1}}
JSON
  # Verify the icon with the actual simulator SDK before compiling Rust/Swift.
  mkdir -p "$RUNNER_TEMP/ws03-assets"
  xcrun actool ios/Runner/Assets.xcassets --compile "$RUNNER_TEMP/ws03-assets" \
    --platform iphonesimulator --target-device iphone --target-device ipad \
    --minimum-deployment-target 16.0 --app-icon AppIcon \
    --output-partial-info-plist "$RUNNER_TEMP/ws03-assets/icon.plist"
fi

# Flutter requests a generic simulator build. Limit its Runner and Pods to
# the architecture actually used by this simulator.
config="$RUNNER_TEMP/ws03-simulator.xcconfig"
cat > "$config" <<'CONFIG'
ARCHS[sdk=iphonesimulator*] = arm64
EXCLUDED_ARCHS[sdk=iphonesimulator*] = x86_64 i386
ONLY_ACTIVE_ARCH = YES
COMPILER_INDEX_STORE_ENABLE = NO
SWIFT_INDEX_STORE_ENABLE = NO
DEBUG_INFORMATION_FORMAT = dwarf
CONFIG
echo "XCODE_XCCONFIG_FILE=$config" >> "$GITHUB_ENV"
df -h .
