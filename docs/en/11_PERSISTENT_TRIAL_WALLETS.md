# WS03 · Persistent trial wallets

2026-12-16 · [Magyar](../hu/11_TARTOS_PROBATARCAK.md) · [Sprint](05_SPRINTS.md#ws03) · [Addresses and keys](06_QUESTIONS.md#wq07)

In the staged Cake 6.6.1 debug build with `UCSN_LAB` enabled, open **Settings → UCSN • Tartós próbatárcák**. On first use, enter and confirm a passphrase of at least 12 characters. Adding a wallet makes it active. Select a wallet in the list to sign a local challenge. Leaving the screen or backgrounding the application locks the vault.

**Backup and recovery.** Displaying the encrypted backup captures every wallet present at that point and the selection. Copy the complete text. In a fresh application profile, choose restore, paste the backup and enter the original passphrase. Make a new backup after adding wallets. This version cannot recover a lost passphrase.

**Implementation.** Each wallet has its own random 32-byte Ed25519 seed. Its public key gives a local identifier prefixed with `ws03-local-`. The vault and its export use the same versioned encrypted format. Argon2id derives the encryption key (19 MiB, 2 iterations, parallelism 1, 16 random salt bytes). AES-256-GCM encrypts each snapshot with a fresh nonce. The file lives at `ucsn-ws03/vault.v1` under the application support directory. Writers check the previous snapshot under lock, flush a temporary file and rename it into place. Restore requires an empty destination.

**Verified on Linux.** Four Flutter tests cover creating, locking, unlocking and signing from the screen, distinct wallets, persistent selection, stale writers and damaged backups. Three fresh Dart processes created, reopened and restored the vault into a second profile. Both identifiers, the selection and the signature for a fixed challenge matched. All 20 existing payment tests also passed. [Tests](../../integration/cake/keys/test) · [Restart check](../../integration/cake/keys/tool/check_restart.dart)

The identifier and challenge signature are WS03 development formats. The network address and payment signature remain open in [Coin Q21](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q21). The payment lab still uses public fixture keys. The next platform check is backup transfer between Windows and iOS. PIN, biometric unlock, OS keystore integration and live node testing remain open.

## Reproduce

From `integration/cake/keys` with Flutter 3.41.9:

```sh
flutter pub get --enforce-lockfile
flutter analyze --no-pub lib test tool
flutter test --no-pub -j 1
dart tool/check_restart.dart
```
