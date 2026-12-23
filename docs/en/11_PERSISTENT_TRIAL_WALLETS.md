# WS03 · Persistent trial wallets

[Cake interface and internal packages](12_CAKE_TRIAL_PACKAGES.md)

2026-12-16 · [Magyar](../hu/11_TARTOS_PROBATARCAK.md) · [Sprint](05_SPRINTS.md#ws03) · [Addresses and keys](06_QUESTIONS.md#wq07)

In the downloadable WS03 trial, complete Cake onboarding and open **Settings → UCSN • Tartós próbatárcák**. The packaged app enables this entry with `UCSN_WS03_TRIAL`. Automated development builds can also enable it using `UCSN_LAB`. On first use, enter and confirm a passphrase of at least 12 characters. Adding a wallet makes it active. Select a wallet in the list to sign a local challenge. Leaving the screen or backgrounding the application locks the vault.

**Backup and recovery.** Displaying the encrypted backup captures every wallet present at that point and the selection. Copy the complete text. In a fresh application profile, choose restore, paste the backup and enter the original passphrase. Make a new backup after adding wallets. This version cannot recover a lost passphrase.

**Implementation.** Each wallet has its own random 32-byte Ed25519 seed. Its public key gives a local identifier prefixed with `ws03-local-`. The vault and its export use the same versioned encrypted format. Argon2id derives the encryption key (19 MiB, 2 iterations, parallelism 1, 16 random salt bytes). AES-256-GCM encrypts each snapshot with a fresh nonce. The file lives at `ucsn-ws03/vault.v1` under the application support directory. Writers check the previous snapshot under lock, flush a temporary file and rename it into place. Restore requires an empty destination.

**Verified on Linux.** Four Flutter tests cover creating, locking, unlocking and signing from the screen, distinct wallets, persistent selection, stale writers and damaged backups. Three fresh Dart processes created, reopened and restored the vault into a second profile. Both identifiers, the selection and the signature for a fixed challenge matched. All 20 existing payment tests also passed. [Tests](../../integration/cake/keys/test) · [Restart check](../../integration/cake/keys/tool/check_restart.dart)

The identifier and challenge signature are WS03 development formats. The network address and payment signature remain open in [Coin Q21](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q21). The payment lab still uses public fixture keys. PIN, biometric unlock, OS keystore integration and live node testing remain open.

## Sharing a trial address

In the development version, unlock the vault and select a wallet. Use **Copy address** next to its public address, or expand **Wallet address QR code** and scan it on the other device. Both give the same complete `ws03-local-` address. Paste that address into the recipient field on the S05 test network. Compare the recipient with the selected wallet before signing. Selecting another wallet changes the address being shared. Locking the vault hides the QR code.

## Windows and iOS recovery

2026-12-16 · Two fresh trial wallets made the round trip in dedicated native Flutter hosts compiled with the WS03 vault code used by the Cake integration. [GitHub run](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49713431901) · [Test source](../../integration/cake/keys/tool/transfer)

| Runtime | Verified result |
|---|---|
| Windows x64 | Created two distinct signing keys and exported a backup with the second wallet selected. |
| iPhone 16 Pro simulator | Restored the Windows backup into an empty profile. Both wallets reproduced their original signatures for their respective challenges. Selected the first wallet, reopened the vault and exported a new encrypted backup. |
| Fresh Windows runner | Restored the iOS backup with the first wallet selected. Both identifiers and both signatures matched the first Windows result. |

The test used a public fixture passphrase. Physical iPhone testing remains open.

## Backup and recovery through the full Cake UI

Windows completed the source export through the full Cake UI. Both trial wallets signed successfully, and the second stayed selected after reopening the vault. [Windows run](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49725103337/job/153177623663)

The [UI trial](../../integration/cake/checks/full_ui/ws03_ui_test.dart) starts Cake’s main application and runs onboarding with a newly generated Solana key. From the dashboard it opens Settings and chooses the UCSN persistent trial wallets. The outgoing backup is the encrypted text displayed on screen. The receiving host enters that text in the recovery field.

Three jobs pass the backup within one workflow run. The iPhone simulator selects the first wallet. The returning Windows trial checks that selection and compares both identifiers with the original Windows result. Each stage exercises both signature checks on screen, then closes and unlocks the vault again. The [workflow](../../.github/workflows/ws03-cake-ui.yml) generates fresh keys on each run.

## Reproduce

From `integration/cake/keys` with Flutter 3.41.9:

```sh
flutter pub get --enforce-lockfile
flutter analyze --no-pub lib test tool
flutter test --no-pub -j 1
dart tool/check_restart.dart
```
