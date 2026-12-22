#!/usr/bin/env bash
# Working directory: a disposable, staged upstream checkout.
set -eo pipefail
test "$(uname -sm)" = "Darwin arm64"
test -n "${RUNNER_TEMP:?}"
# Verify Icon Composer on this host before resolving the large dependency graph.
icon_test=$(mktemp -d "$RUNNER_TEMP/cake-icon.XXXXXX")
mkdir -p "$icon_test/out"
cp -R assets/images/ios_icons/cakewallet-app.icon "$icon_test/AppIcon.icon"
if ! xcrun actool "$icon_test/AppIcon.icon" --compile "$icon_test/out" --platform macosx \
    --minimum-deployment-target 13.0 --app-icon AppIcon \
    --output-partial-info-plist "$icon_test/info.plist"; then
  # The traditional asset catalog uses Cake's own raster icon.
  python3 - <<'PY'
import json, pathlib, subprocess
root = pathlib.Path('macos/Runner/Assets.xcassets/AppIcon.appiconset')
root.mkdir(exist_ok=True)
images = []
for size in (16, 32, 128, 256, 512):
    for scale in (1, 2):
        pixels = str(size * scale)
        name = f'cake-{size}-{scale}.png'
        subprocess.run(['sips', '-z', pixels, pixels, 'assets/images/cakewallet_icon_1024.png', '--out', str(root / name)], check=True)
        images.append({'filename': name, 'size': f'{size}x{size}', 'scale': f'{scale}x', 'idiom': 'mac'})
(root / 'Contents.json').write_text(json.dumps({'images':images, 'info':{'version':1, 'author':'xcode'}}))
project = pathlib.Path('macos/Runner.xcodeproj/project.pbxproj')
project.write_text(''.join(line for line in project.read_text().splitlines(True) if '/* AppIcon.icon' not in line))
PY
  xcrun actool macos/Runner/Assets.xcassets --compile "$icon_test/out" --platform macosx \
    --minimum-deployment-target 13.0 --app-icon AppIcon --output-partial-info-plist "$icon_test/info.plist"
fi
export MACOSX_DEPLOYMENT_TARGET=13.0
export CGO_CFLAGS="-mmacosx-version-min=13.0"
export CGO_LDFLAGS="-mmacosx-version-min=13.0"
flutter precache --macos
bash scripts/patch_git_sources.sh
bash scripts/prepare_torch.sh
dl=$(mktemp -d "$RUNNER_TEMP/cake-mac.XXXXXX")
trap 'rm -rf "$dl"' EXIT
fetch() {
  curl -fsSL --retry 3 "$1" -o "$dl/$2"
  (cd "$dl" && echo "$3  $2" | shasum -a 256 -c)
}
fetch https://github.com/MrCyjaneK/torch_dart/releases/download/v1.0.18/torch_dart-v1.0.18.tar.gz torch.tgz c78a99fcbdd9ce2a65728ac2fcd0cb323fcaf488edc5e9dbb694c57ed09938a0
tar -xzf "$dl/torch.tgz" -C scripts/torch_dart ./macos/LibTorch.xcframework
fetch https://github.com/cake-tech/reown_flutter/releases/download/v0.0.4/reown_flutter-v0.0.4.tar.gz reown.tgz d6e907924124d81c6e71647255b42da5693dcfa2ccf0c2553761e648171601c0
mkdir -p scripts/reown_flutter
tar --exclude='*/example' --exclude='*/.dart_tool' --exclude='*/ephemeral' -xzf "$dl/reown.tgz" -C scripts/reown_flutter
fetch https://github.com/MrCyjaneK/monero_c/releases/download/v0.18.4.6-RC2/release-bundle.zip monero.zip 94ae3d99f878d1e392b9c49d4c5431e4d0b7780c6177081df5369d05e68cea70
python3 - "$dl/monero.zip" <<'PY'
import lzma, sys, zipfile
from pathlib import Path
with zipfile.ZipFile(sys.argv[1]) as archive:
    for coin in ("monero", "wownero"):
        filename = f"lib{coin}_wallet2_api_c.dylib"
        suffix = "/aarch64-apple-darwin/" + filename
        name, = [s for s in archive.namelist() if s.endswith((suffix, suffix + ".xz"))]
        data = archive.read(name)
        (Path("macos") / filename).write_bytes(lzma.decompress(data) if name.endswith(".xz") else data)
PY
for p in cw_bitcoin cw_evm cw_solana cw_core cw_nano cw_tron; do touch "$p/lib/.secrets.g.dart"; done
(cd scripts/macos && source ./app_env.sh cakewallet && ./app_config.sh)
dart run tool/generate_new_secrets.dart
(cd scripts/macos && bash -e ./build_decred.sh)
(cd cw_mweb/go && CGO_ENABLED=1 go build -buildmode=c-shared -o ../macos/libmweb.dylib .)
(cd cw_mweb && sed 's@android/src/main/jniLibs/arm64-v8a/libmweb.h@macos/libmweb.h@' ffigen_config.yaml > ffigen_trial.yaml && dart run ffigen --config ffigen_trial.yaml)
test -s cw_mweb/lib/generated_bindings.g.dart
# CocoaPods signs and embeds this native library in the app alongside its frameworks.
sed -i '' "/^  s.source_files/a\\
  s.vendored_libraries = 'libmweb.dylib'
" cw_mweb/macos/cw_mweb.podspec
# Resolve the same embedded install name in Cake's Dart FFI loader.
sed -i '' "s|return 'mweb.dylib'|return '@rpath/libmweb.dylib'|" cw_mweb/lib/mweb_ffi.dart
install_name_tool -id @rpath/libmweb.dylib cw_mweb/macos/libmweb.dylib
flutter pub get
bash model_generator.sh -j 3
dart run tool/generate_localization.dart
bash compile_graphics.sh
dart run vector_graphics_compiler --input-dir assets
# Use local development signing for this internal Apple silicon build.
# A publisher's team-specific shared keychain group requires its provisioning profile.
for f in macos/Runner/{Runner,Release,DebugProfile}.entitlements; do
  if /usr/libexec/PlistBuddy -c 'Print :keychain-access-groups' "$f" >/dev/null 2>&1; then
    /usr/libexec/PlistBuddy -c 'Delete :keychain-access-groups' "$f"
  fi
done
# Run after CocoaPods has copied/thinned nested code, before Xcode seals Runner.
cat >> macos/Podfile <<'RUBY'

post_integrate do |_installer|
  project = Xcodeproj::Project.open(File.join(__dir__, 'Runner.xcodeproj'))
  target = project.targets.find { |t| t.name == 'Runner' }
  target.build_configurations.each { |cfg| cfg.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.fotolockr.cakewallet' }
  phase = target.shell_script_build_phases.find { |p| p.name == 'Sign WS03 embedded libraries' }
  phase ||= target.new_shell_script_build_phase('Sign WS03 embedded libraries')
  phase.shell_path = '/bin/bash'
  phase.shell_script = <<~'SIGN'
    set -eo pipefail
    shopt -s nullglob
    embedded="$TARGET_BUILD_DIR/$FRAMEWORKS_FOLDER_PATH"
    # Rebuild the versioned binary/resource links flattened by the pod embed step.
    torch="$embedded/LibTorch.framework"
    if ! /usr/bin/codesign --verify --strict "$torch" 2>/dev/null; then
      tmp=$(mktemp -d "$TARGET_TEMP_DIR/ws03-torch.XXXXXX")
      rebuilt="$tmp/LibTorch.framework"
      version="$rebuilt/Versions/A"
      mkdir -p "$version/Resources"
      vendor=("$SRCROOT"/../scripts/torch_dart/macos/LibTorch.xcframework/*/LibTorch.framework)
      test "${#vendor[@]}" -eq 1
      resources="${vendor[0]}/Versions/A/Resources"
      if [[ -f "$resources/Info.plist" ]]; then
        ditto "$resources" "$version/Resources"
      else
        plist=$(find "${vendor[0]}" -type f -name Info.plist -print -quit)
        cp "$plist" "$version/Resources/Info.plist"
      fi
      test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundlePackageType' "$version/Resources/Info.plist")" = FMWK
      cp -L "$torch/LibTorch" "$version/LibTorch"
      ln -s A "$rebuilt/Versions/Current"
      ln -s Versions/Current/Resources "$rebuilt/Resources"
      ln -s Versions/Current/LibTorch "$rebuilt/LibTorch"
      /usr/bin/codesign --force --sign - --timestamp=none "$rebuilt"
      /usr/bin/codesign --verify --strict "$rebuilt"
      mv "$torch" "$tmp/original.framework"
      mv "$rebuilt" "$torch"
    fi
    for component in "$embedded"/*.dylib "$embedded"/*.framework; do
      if ! /usr/bin/codesign --verify --strict "$component" 2>/dev/null; then
        /usr/bin/codesign --force --sign - --timestamp=none "$component"
        /usr/bin/codesign --verify --strict "$component"
      fi
    done
  SIGN
  # New phases are appended after the CocoaPods embed phase during post_integrate.
  project.save
end
RUBY
cat > "$RUNNER_TEMP/ws03-mac.xcconfig" <<'CONFIG'
ARCHS = arm64
ONLY_ACTIVE_ARCH = YES
CODE_SIGN_IDENTITY = -
CODE_SIGN_IDENTITY[sdk=macosx*] = -
CODE_SIGN_STYLE = Manual
DEVELOPMENT_TEAM =
PROVISIONING_PROFILE_SPECIFIER =
COMPILER_INDEX_STORE_ENABLE = NO
CONFIG
echo "XCODE_XCCONFIG_FILE=$RUNNER_TEMP/ws03-mac.xcconfig" >> "$GITHUB_ENV"
