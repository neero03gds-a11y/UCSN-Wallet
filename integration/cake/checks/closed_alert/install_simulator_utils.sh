# Sourced in a disposable macOS arm64 test job.
set -euo pipefail
tool_dir="$RUNNER_TEMP/ucsn-simulator-utils"
mkdir -p "$tool_dir"
curl -fsSL --retry 3 'https://github.com/wix/AppleSimulatorUtils/releases/download/0.9.12/applesimutils-0.9.12.arm64_big_sur.bottle.tar.gz' -o "$tool_dir/bottle.tar.gz"
(cd "$tool_dir" && echo '3373d85ea6051e77865b0a22960eb0b5d63f3126c7c99232d0b6b9c83ee2c133  bottle.tar.gz' | shasum -a 256 -c && tar -xzf bottle.tar.gz)
applesim_executable=$(find "$tool_dir" -type f -path '*/bin/applesimutils' -print -quit)
test -x "$applesim_executable"
export PATH="$(dirname "$applesim_executable"):$PATH"
