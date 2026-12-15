#!/usr/bin/env bash
# Run only against the disposable checkout used by cake-linux.yml.
set -eo pipefail
: "${RUNNER_TEMP:?Requires a temporary runner directory}"
cd upstream
test "$(git rev-parse HEAD)" = aca188cc41874c86157f5bfa88364626188861b5
export GIT_CONFIG_GLOBAL="$RUNNER_TEMP/cake.gitconfig"
export CARGO_HOME="$RUNNER_TEMP/cake-cargo"
case "$1" in
  prepare)
    ./scripts/patch_git_sources.sh
    # Cake linux-deps-amd64-final-c15939-f2a85d, extracted without starting it.
    image=ghcr.io/cake-tech/cake_wallet@sha256:617f0be1470ad35d75d868c21619b6be04e766b452c27cc6a86c94e60e1c6d7d
    docker pull "$image"
    container=$(docker create "$image")
    trap 'docker rm "$container" >/dev/null' EXIT
    docker cp "$container:/w.top/." .
    docker rm "$container"
    trap - EXIT
    docker image rm "$image"
    df -h .
    (cd scripts/linux && source ./app_env.sh cakewallet && bash -e ./app_config.sh)
    flutter pub get
    dart run tool/generate_new_secrets.dart
    ./model_generator.sh -j 2
    dart run tool/generate_localization.dart
    ./compile_graphics.sh
    ;;
  baseline)
    flutter build linux --release
    test -x build/linux/x64/release/bundle/cake_wallet
    ;;
  lab)
    test -x build/linux/x64/release/bundle/cake_wallet
    cp -R "$RUNNER_TEMP/staged/lib/ucsn_lab" lib/
    cp "$RUNNER_TEMP/staged/lib/new-ui/pages/settings_page.dart" lib/new-ui/pages/
    flutter build linux --debug --dart-define=UCSN_LAB=true
    test -x build/linux/x64/debug/bundle/cake_wallet
    ;;
  *) exit 2 ;;
esac
