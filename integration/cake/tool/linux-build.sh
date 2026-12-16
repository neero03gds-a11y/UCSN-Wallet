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
    # Cake's compile_graphics.sh only scans res/pictures. The first-run
    # page also asks for compiled copies of four older assets/images SVGs.
    icons=$(mktemp -d "$RUNNER_TEMP/ucsn-welcome.XXXXXXXX")
    cp assets/images/{welcome_dark_theme,welcome_light_theme,cake_logo_dark,cake_logo_light}.svg "$icons/"
    compiled=$(mktemp -d "$RUNNER_TEMP/ucsn-vector.XXXXXXXX")
    dart run vector_graphics_compiler --input-dir "$icons" --out-dir "$compiled"
    for icon in "$icons"/*.svg; do
      asset="$compiled/$(basename "$icon").vec"
      test -s "$asset"
      cp "$asset" assets/images/
    done
    cp "$RUNNER_TEMP/staged/assets/images/ucsn_coin.png" assets/images/
    cp -R "$RUNNER_TEMP/staged/lib/ucsn_lab" lib/
    cp "$RUNNER_TEMP/staged/lib/new-ui/pages/settings_page.dart" lib/new-ui/pages/
    cp "$RUNNER_TEMP/staged/lib/src/screens/new_wallet/new_wallet_type_page.dart" lib/src/screens/new_wallet/
    flutter build linux --debug --dart-define=UCSN_LAB=true
    test -x build/linux/x64/debug/bundle/cake_wallet
    ;;
  settings-off|settings-on)
    cp ../integration/cake/test/transfer_flow.dart ../integration/cake/checks/settings_{flow,test}.dart test/
    flags=()
    if [[ "$1" == settings-on ]]; then
      flags=(--dart-define=UCSN_LAB=true --dart-define=WS02_EXPECT_VISIBLE=true)
    fi
    flutter test --no-pub -j 1 -r expanded "${flags[@]}" test/settings_test.dart
    ;;
  desktop|onboarding|nano)
    cp ../integration/cake/test/transfer_flow.dart ../integration/cake/checks/{settings_flow,ucsn_linux_test}.dart integration_test/
    # Keep Cake's data outside the runner's default profile. No imported wallet.
    profile=$(mktemp -d "$RUNNER_TEMP/ucsn-profile.XXXXXXXX")
    export XDG_CONFIG_HOME="$profile/config" XDG_DATA_HOME="$profile/data"
    export XDG_CACHE_HOME="$profile/cache" GDK_BACKEND=x11 LIBGL_ALWAYS_SOFTWARE=1
    mkdir -p "$XDG_CONFIG_HOME" "$XDG_DATA_HOME" "$XDG_CACHE_HOME"
    if [[ "$1" != desktop ]]; then
      export WS02_COIN=solana
      if [[ "$1" == nano ]]; then export WS02_COIN=nano; fi
      trap 'rm -rf -- "$profile"' EXIT
      cp ../integration/cake/checks/ucsn_onboarding_test.dart integration_test/
      # v6.6.1 hardcodes zero challenges in debug, even in CI mode. Exercise
      # the two release challenges in this final disposable test build only.
      flags_file=lib/utils/feature_flag.dart
      verification_file=lib/view_model/wallet_seed_view_model.dart
      echo "66ee1c42bb78a86e172cf18d18df57c03dd81e321a9403497b185c235c196042  $flags_file" | sha256sum -c
      echo "e57829ad9284056ec12b705e5e2c289434a6d952966ad232adfaca0c8616986c  $verification_file" | sha256sum -c
      cp "$flags_file" "$verification_file" "$profile/"
      trap 'cp "$profile/feature_flag.dart" "$flags_file"; cp "$profile/wallet_seed_view_model.dart" "$verification_file"; rm -rf -- "$profile"' EXIT
      sed -i 's/verificationWordsCount = kDebugMode || kProfileMode ? 0 : 2;/verificationWordsCount = 2;/' "$flags_file"
      grep -q 'verificationWordsCount = 2;' "$flags_file"
      # Flutter may return the default for a non-const environment lookup.
      # Preserve Cake's CI_BUILD condition and evaluate it at compile time.
      sed -i 's/bool isCI = bool.fromEnvironment(/const bool isCI = bool.fromEnvironment(/' "$verification_file"
      grep -Fq "const bool isCI = bool.fromEnvironment('CI_BUILD', defaultValue: false);" "$verification_file"
      export CAKE_WALLET_DIR="$profile/wallet"
      mkdir -m 700 "$CAKE_WALLET_DIR"
      # The upstream launcher may include finder contents in test failures.
      # Only allow known milestones through. pipefail retains the Flutter exit.
      timeout 10m xvfb-run -a dbus-run-session -- flutter test -d linux --no-pub \
        -r expanded --dart-define=UCSN_LAB=true --dart-define=CI_BUILD=true integration_test/ucsn_onboarding_test.dart \
        2>&1 | python3 ../integration/cake/tool/onboarding_log.py
    else
      timeout 10m xvfb-run -a dbus-run-session -- flutter test -d linux --no-pub \
        -r expanded --dart-define=UCSN_LAB=true integration_test/ucsn_linux_test.dart
    fi
    ;;
  *) exit 2 ;;
esac
