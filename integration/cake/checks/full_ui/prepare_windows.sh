#!/usr/bin/env bash
# Run in a disposable, pinned Cake checkout with Git for Windows Bash.
set -euo pipefail
./scripts/prepare_torch.sh
# Cake's published SDK contains the generated Reown bindings.
tarfile="$RUNNER_TEMP/ws03-reown.tgz"
curl -fsSL --retry 3 https://github.com/cake-tech/reown_flutter/releases/download/v0.0.4/reown_flutter-v0.0.4.tar.gz -o "$tarfile"
echo "d6e907924124d81c6e71647255b42da5693dcfa2ccf0c2553761e648171601c0  $tarfile" | sha256sum -c
mkdir -p scripts/reown_flutter
# Examples contain absolute plugin links to the publisher's Linux pub cache.
tar --exclude='*/example' --exclude='*/.dart_tool' --exclude='*/ephemeral' -xzf - -C scripts/reown_flutter < "$tarfile"
test -f scripts/reown_flutter/packages/reown_appkit/pubspec.yaml

bundle="$RUNNER_TEMP/ws03-monero.zip"
curl -fsSL --retry 3 https://github.com/MrCyjaneK/monero_c/releases/download/v0.18.4.6-RC2/release-bundle.zip -o "$bundle"
echo "94ae3d99f878d1e392b9c49d4c5431e4d0b7780c6177081df5369d05e68cea70  $bundle" | sha256sum -c
python - "$bundle" <<'PY'
import lzma, sys, zipfile
from pathlib import Path
out = Path("scripts/monero_c/release/x86_64-w64-mingw32")
out.mkdir(parents=True, exist_ok=True)
with zipfile.ZipFile(sys.argv[1]) as archive:
    for coin in ("monero", "wownero"):
        dll = f"lib{coin}_wallet2_api_c.dll"
        entry, = [name for name in archive.namelist()
                  if name.endswith(("/x86_64-w64-mingw32/" + dll, "/x86_64-w64-mingw32/" + dll + ".xz"))]
        body = archive.read(entry)
        (out / dll).write_bytes(lzma.decompress(body) if entry.endswith(".xz") else body)
PY
# Coin flags follow Cake 6.6.1 cakewallet.bat. Build with the full plugin graph.
(cd scripts && bash gen_android_manifest.sh)
cp pubspec_description.yaml pubspec.yaml
flutter pub get
dart run tool/generate_pubspec.dart
flutter pub get
dart run tool/configure.dart --monero --bitcoin --ethereum --polygon --nano --bitcoinCash --solana --tron --dogecoin --base --arbitrum --bsc --robinhood
dart run tool/generate_new_secrets.dart
# Cake's Bitcoin wallet imports MWEB's generated Dart FFI bindings. Generate
# them using the header produced by the same Windows compiler as the DLL.
(cd cw_mweb/go && CGO_ENABLED=1 CC=gcc go build -buildmode=c-shared -o ../mweb.dll .)
(cd cw_mweb && flutter pub get && sed 's@android/src/main/jniLibs/arm64-v8a/libmweb.h@mweb.h@' ffigen_config.yaml > ffigen_windows.yaml && dart run ffigen --config ffigen_windows.yaml)
test -s cw_mweb/lib/generated_bindings.g.dart
# Install the library alongside the executable, matching MWebFfi.libPath.
echo 'install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/../cw_mweb/mweb.dll" DESTINATION "${INSTALL_BUNDLE_LIB_DIR}" COMPONENT Runtime)' >> windows/CMakeLists.txt
bash model_generator.sh -j 2
dart run tool/generate_localization.dart
bash compile_graphics.sh
dart run vector_graphics_compiler --input-dir assets
