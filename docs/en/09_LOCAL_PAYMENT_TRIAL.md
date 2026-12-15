# WS02 · First local payment trial

2026-12-15 · [Magyar](../hu/09_HELYI_FIZETESI_PROBA.md) · [Decision](01_IDEA_REGISTER.md#w08-4) · [Sprint](05_SPRINTS.md#ws02) · [Source code](../../integration/cake)

**The local two-wallet transfer matches the [Coin reference case](https://github.com/neero03gds-a11y/UCSN-Coin/blob/861e11966331caf6d7cc8c2d4c88b8dd1b0d323c/simulations/computational/system_lab/test_wallet_baseline.py).** Wallet ran independently. The Coin lab signs its own payment. This Wallet trial neither signs nor transmits anything. Wallet development can therefore proceed alongside the network.

## What the tester sees

The “UCSN • Helyi próba” screen switches between A and B. Each starts with 0.90000000 UCSN. The default transfer is 0.00100000 UCSN with 0.50% commission and no separate operating fee. After “Előnézet” (preview), approve a hold and inspect the pending receipt on the other wallet. “Jóváírás szimulálása” simulates the next local event. This is a test control only. Ordinary incoming transfers require no recipient approval.

| Operation 2 in atoms | A available | A held | B available | B pending |
|---|---:|---:|---:|---:|
| Opening and preview | 90,000,000 | 0 | 90,000,000 | 0 |
| Hold | 89,899,500 | 100,500 | 90,000,000 | 100,000 |
| Credit | 89,899,500 | 0 | 90,100,000 | 0 |
| Repeated credit followed by late hold notice | 89,899,500 | 0 | 90,100,000 | 0 |

Opening and closing balances, the 100,000-atom transfer, the 500-atom commission and a single recipient credit come from the Coin trial. Intermediate UI state and duplicate events are local checks. The alternative 0.25% rate is a fixture only. Wallet makes no eligibility decision here. Leaving the trial discards its in-memory state.

## Evidence

- **IMPLEMENTED** · The [payment model](../../integration/cake/lib/ucsn_lab/payment.dart) uses integer atoms. The [Cake bridge](../../integration/cake/lib/ucsn_lab/cake_balance.dart) uses the original [v6.6.1](https://github.com/cake-tech/cake_wallet/tree/aca188cc41874c86157f5bfa88364626188861b5) `Money` and `Balance` types. Input supports up to eight decimal places. The test screen has no access to the user's wallet.
- **VERIFIED locally** · Flutter 3.41.9, Dart 3.11.5, Linux x64. [8 model tests](../../integration/cake/test/payment_test.dart) and [5 widget tests](../../integration/cake/test/lab_page_test.dart) passed and were repeated on a [GitHub runner](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49666167904). Flutter analysis found no issues. Checks cover the signed 64-bit boundary, 180 billion reference, rounding, insufficient funds, switching, duplicate approval and out-of-order events. The [shared payment check](../../integration/cake/test/transfer_flow.dart) covers back navigation and reopening at 360 × 740, 480 × 800 and 800 × 600.
- **Source check** · Compared 14 source file IDs against the Cake Git tree. [Preparation](../../integration/cake/tool/prepare.py) checks their SHA-256 digests and copies 11 unmodified Dart files with the license for testing. The reduced package uses hosted intl 0.20.2 and collection 1.19.1. The full Cake Git dependency graph remains to be verified.
- **[Full Linux build passed](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49638657002)** · Both original Cake Wallet 6.6.1 in release mode and the debug build with the UCSN menu produced a `cake_wallet` executable. GitHub fetched the `zkool2` dependency that previously blocked local preparation. The run took 31 minutes and 26 seconds. CI checked the builds without retaining full application bundles.
- **Custom trial code** · Three new Dart files total 408 lines in the temporary Cake copy, plus four lines on the settings page. Local tests and their shared helper account for 278 lines, with another 133 lines for checks inside Cake. Physical line counts include blank lines and exclude build helpers and the standalone host.
- **[Settings and in-app checks](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49666167910)** · The default and enabled states were checked separately. The enabled menu completed the local transfer in the native Linux app.

<a id="linux"></a>
## Linux x64 checks

**[Window check passed](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49639448669)** · 2026-12-15. All ten tests passed on GitHub’s Ubuntu 24.04 runner. The Linux x64 build produced an executable that opened a window on the virtual display. The separately compiled local bundle passed file integrity and dynamic dependency checks after extraction.

The [standalone preview](../../.github/workflows/cake-preview.yml) runs the payment screen inside a temporary Flutter host. It shares all three Dart files with the staged Cake menu. The preview has no key management, network connection or persistent storage. The expanded suite includes eight model and five widget tests. A separate window check waits for the first visible frame and verifies that the process is still alive two seconds later.

The [full build](../../.github/workflows/cake-linux.yml) runs separately on GitHub Actions. Its [helper](../../integration/cake/tool/linux-build.sh) extracts the native dependencies for Cake v6.6.1 from Cake’s own `linux-deps-amd64-final-c15939-f2a85d` image pinned by SHA-256 digest. The runner generates placeholder configuration, builds the original Cake release and proceeds to a debug build with the test menu on success. The embedded screen checks follow compilation. Neither build is published.

### Settings and back navigation

The [corrected run](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49666167910) performed three checks against the full Cake tree. The [fixture](../../integration/cake/checks/settings_flow.dart) supplies a wallet name and type. Cake renders the actual `NewSettingsPage` and `SettingsMainPage`.

| Check | Result |
|---|---|
| [Default, no flag](../../integration/cake/checks/settings_test.dart) | Standard settings loaded with the UCSN tile and payment page absent. |
| Debug with `UCSN_LAB=true` | Tapping “UCSN • Helyi próba” opened the payment page. The hold, B’s pending receipt and single credit matched the table above. |
| [Native Linux app](../../integration/cake/checks/ucsn_linux_test.dart) | Cake’s own launcher ran the app entry point. The test opened Settings directly inside the running app and tapped the tile. A ended at 0.89899500 UCSN and B at 0.90100000. After returning and reopening, both balances were 0.90000000 and the history was empty. |

The [first run](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49661210772) looked for the history row before it was built in a short window. The check now scrolls to the row. Cake’s graphics step also omitted two older welcome images. The [build helper](../../integration/cake/tool/linux-build.sh) compiles and verifies both light and dark variants in the debug copy.

**Limits.** The test entered Settings directly. Wallet creation, dashboard navigation, keys, signing and Coin connectivity still require separate checks. Linux logged a `MissingPluginException` for `backgroundSyncComplete`. [flutter_daemon](https://github.com/MrCyjaneK/flutter_daemon/blob/c5c88188214f0c2773f238e612c9d8c661ec9880/lib/flutter_daemon.dart) catches and logs the exception. Its [manifest](https://github.com/MrCyjaneK/flutter_daemon/blob/c5c88188214f0c2773f238e612c9d8c661ec9880/pubspec.yaml) lists no desktop Linux implementation. Background sync remains unverified.

## Reproduce from a clean workspace

Use Python 3.10+, Git and the Flutter SDK above. Start in the Wallet repository root. With cached dependencies, `flutter pub get` also accepts `--offline`.

```bash
cd integration/cake
git clone --branch v6.6.1 --depth 1 https://github.com/cake-tech/cake_wallet.git .cake/source
python3 tool/prepare.py .cake/source
flutter pub get --enforce-lockfile
flutter analyze --no-pub lib test
flutter test --no-pub -j 1 -r expanded
```

After the commands above, use these two lines to build and start the standalone preview on Linux. Install Clang, CMake, Ninja, pkg-config and GTK 3 development files first. Choose an unused destination for each build. Launch the binary from a graphical session.

```bash
bash tool/preview-linux.sh "$PWD/.cake/preview"
.cake/preview/build/linux/x64/release/bundle/ucsn_cake_lab
```

The optional next step makes a separate source copy for testing the Cake menu. Use a new destination. Preparation rejects changes in any of the 14 checked files.

```bash
python3 tool/prepare.py .cake/source --stage .cake/debug-cake
```

Only `lib/new-ui/pages/settings_page.dart` changes in the copy, with three new Dart files under `lib/ucsn_lab`. After the full Cake build preparation, use `flutter run --debug --dart-define=UCSN_LAB=true` from the copy to enable the Settings tile. Live wallets, real keys and network transfers are outside this trial.

## Joint trial requirements

For the [next trial](07_CAKE_INTEGRATION_SPRINT.md#coin), verifiable network data must replace fixture identities and local events. This requires [WQ07](06_QUESTIONS.md#wq07) address and signature vectors, [WQ06](06_QUESTIONS.md#wq06) versioned operations, on-device signing and [WQ10](06_QUESTIONS.md#wq10) reconnection. Switching sample accounts does not implement wallet creation or key recovery. Shared commission, profiles and community features remain separate development tasks.
