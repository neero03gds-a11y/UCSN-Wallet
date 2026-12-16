#!/usr/bin/env bash
# Run in a disposable, pinned Cake checkout with Git for Windows Bash.
set -euo pipefail
./scripts/prepare_torch.sh
# Cake's published SDK contains the generated Reown bindings.
tarfile="$RUNNER_TEMP/ws03-reown.tgz"
curl -fsSL --retry 3 https://github.com/cake-tech/reown_flutter/releases/download/v0.0.4/reown_flutter-v0.0.4.tar.gz -o "$tarfile"
echo "d6e907924124d81c6e71647255b42da5693dcfa2ccf0c2553761e648171601c0  $tarfile" | sha256sum -c
mkdir -p scripts/reown_flutter
tar -xzf - -C scripts/reown_flutter < "$tarfile"
python - <<'PY'
from pathlib import Path
import shutil
root = Path("scripts/reown_flutter")
manifest, = root.rglob("packages/reown_appkit/pubspec.yaml")
base = manifest.parents[2]
if base != root:
    for child in base.iterdir():
        shutil.move(str(child), root / child.name)
PY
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
bash model_generator.sh -j 2
dart run tool/generate_localization.dart
bash compile_graphics.sh
dart run vector_graphics_compiler --input-dir assets
