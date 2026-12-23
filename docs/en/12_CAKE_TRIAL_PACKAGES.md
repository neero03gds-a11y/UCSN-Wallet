# WS03 · Cake interface and local trial packages

[Magyar](../hu/12_CAKE_PROBACSOMAGOK.md) · [Persistent trial wallets](11_PERSISTENT_TRIAL_WALLETS.md) · [Package builder](../../integration/cake/tool/build_trial.py)

macOS, iOS and Windows follow Cake Wallet's active theme, typography and navigation. UCSN adds its data and actions to the existing screens. The [approved copper–cyan coin](../images/UCSN-Coin_rez-cian.png) identifies UCSN. Cake supplies the colors for controls, surfaces and feedback.

| Cake screen | UCSN content |
| --- | --- |
| Settings, current wallet section | A standard Cake settings row opens the persistent trial wallets. Back returns to Settings. |
| Empty vault | Create the first trial wallet or restore an encrypted backup using the passphrase. |
| Unlocked vault | Select a wallet, inspect its local identifier, verify a challenge signature and export the encrypted vault with the active selection. Closing the vault locks it. |
| Later Coin integration | Balance, history, send, receive and profile belong in the corresponding Cake views as WS04–WS07 provide their data. Missing network data must be identifiable. |

The settings row and primary form action use Cake components. Check the remaining fields, messages and layouts in light and dark themes on narrow and wide displays.

The internal WS03 trial screen currently uses Hungarian labels. Release requires the UCSN interface, including error messages, to follow the Hungarian or English language selected in Cake. Release checks cover backup and restore in both languages. [W08.5 – Bilingual release](https://github.com/neero03gds-a11y/UCSN-Wallet/blob/main/docs/en/01_IDEA_REGISTER.md#w08-5)

## Preparing internal builds

Use a disposable checkout of Cake revision `aca188cc41874c86157f5bfa88364626188861b5`, Flutter 3.41.9, and the same Wallet revision on every host. From the Wallet root, run `python integration/cake/checks/full_ui/run.py stage --source <cake>`, then prepare Cake's native dependencies and generated sources for the target. For Windows and iOS consult the [full UI workflow](../../.github/workflows/ws03-cake-ui.yml). Its `prepare_ios_runner.sh` deletes unused Xcodes on disposable GitHub runners. Use Cake's platform preparation on a personal Mac.

Run `python integration/cake/tool/build_trial.py <target> --source <cake> --out <new-directory>` on the native host; use `python3` on macOS. Packages launch Cake's normal entry point with the explicit `UCSN_WS03_TRIAL` build flag. The manifest records platform, entry, both source revisions and ZIP SHA-256.

| Target | Install and open |
| --- | --- |
| `windows-x64` | Extract the entire Release ZIP and launch the listed EXE with the Visual C++ runtime installed. |
| `macos-arm64` | Extract the Release app on Apple silicon and open it in a separate test account. Public distribution and notarization are separate. |
| `ios-simulator-arm64` | Extract the simulator app on Apple silicon and run `xcrun simctl install <UDID> Runner.app`. Physical iPhones need a separate signed device build. |

These packages inherit Cake's app identity. Use dedicated OS users and a fresh simulator without existing Cake wallets.

## Acceptance between the holidays

Create two disposable wallets on Windows, verify both signatures and export with wallet B selected. Restore on iPhone, compare both identifiers, verify signatures, select A, lock and reopen, then export again. Restore this export under a fresh Windows user and check both original identifiers, both signatures and selection A. Separately restore a backup in native macOS, quit and restart the app, and verify both identifiers, signatures and selection. SSH can transfer the encrypted fixture and collect results; launch the Windows GUI on the signed-in test desktop. Record the package revision, last visible screen and outcomes, omitting secrets and backup contents.

### Downloads and completed checks

| Platform | Test package | Fresh-host check |
| --- | --- | --- |
| Windows x64 | [ZIP](https://github.com/neero03gds-a11y/UCSN-Wallet/tree/main/T%C3%A1rca%20protot%C3%ADpus/Windows) | [The extracted executable opened the Cake window.](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49921499033/job/153861050290) |
| iPhone 16 Pro · iOS 18.5 | [ZIP](https://github.com/neero03gds-a11y/UCSN-Wallet/tree/main/T%C3%A1rca%20protot%C3%ADpus/IOS) | [Installed and launched on a fresh simulator.](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49927902831/job/153930635407) |
| macOS 15 · Apple silicon | [ZIP](https://github.com/neero03gds-a11y/UCSN-Wallet/tree/main/T%C3%A1rca%20protot%C3%ADpus/macOS) | [The extracted Cake Wallet.app passed signature verification and opened a window on a fresh Mac.](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49937856513/job/153975829058) |

The platform folders contain the native ZIP and its checksum manifest. The holiday Windows → iPhone simulator → Windows backup and restore run in the full Cake UI is pending.
