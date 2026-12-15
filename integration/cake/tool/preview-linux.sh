#!/usr/bin/env bash
# Build the isolated payment page in a throwaway Flutter desktop host.
set -euo pipefail
cd "$(dirname "$0")/.."
dest=${1:?Pass an unused absolute directory for the preview}
if [[ "$dest" != /* || -e "$dest" || -L "$dest" ]]; then
  echo 'Use a new absolute path outside the source tree.' >&2
  exit 2
fi
test -f .cake/cw_core/pubspec.yaml || { echo 'Run tool/prepare.py first.' >&2; exit 1; }
mkdir "$dest"
flutter create --no-pub --platforms=linux --project-name ucsn_cake_lab "$dest"
cp pubspec.yaml pubspec.lock "$dest/"
mkdir -p "$dest/.cake"
cp -R .cake/cw_core "$dest/.cake/"
cp -R lib/ucsn_lab "$dest/lib/"
cp tool/preview.dart "$dest/lib/main.dart"
cd "$dest"
flutter pub get --offline --enforce-lockfile
flutter build linux --no-pub --release
test -x build/linux/x64/release/bundle/ucsn_cake_lab
echo "$dest/build/linux/x64/release/bundle/ucsn_cake_lab"
