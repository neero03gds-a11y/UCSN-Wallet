# WS06 · Profiles, data verification and trust voting

[Magyar](../hu/13_KOZOSSEGI_PROFIL.md) · [Agreed profile rules](01_IDEA_REGISTER.md#w03) · [Sprint acceptance criteria](05_SPRINTS.md#ws06)

Unlock the development wallet and open **Profile and community ratings**. The S05 connection profile contains the trusted network ID, node public key, host and port. Trust voting uses the same finalized payment history as the S05 `prior-transfer` query. The earlier WS03 ZIPs contain a different revision.

## Functions and acceptance criteria

| Function | User action | Expected behaviour |
| --- | --- | --- |
| Own profile and local draft | Choose one role and save an encrypted draft scoped to the current wallet. | Reopening restores the draft. Saving locally leaves the previously published card active. |
| Individual | All public fields are optional. | Publication is voluntary. An individual card has no ratings or Opinion button. An individual may rate an eligible organisation. |
| Business or aid organisation | Provide a website or a public register link. Declare tax and registration IDs separately if they exist. | At least one public source is required. Each existing identifier needs a value. A register entry alone is sufficient for a charity. Listing the address on the organisation’s website is recommended. |
| State | Enter the official country name, acting institution, official website and full wallet address read there. Supply the institutional identifier when it exists. | The pasted address must match the signing wallet. A person checks the official website. A match does not award community verification. |
| Sources and documents | Publish and open HTTP(S) links from the card. | Private financial information, keys and file attachments stay outside the publication. A source outage leaves the card readable. |
| Publish and update | Review the public fields, affected address, system address and trial fee, then sign and submit. | The message targets the genesis-bound system address. Pending and final receipts are distinct. Resubmitting the original signed message counts once. |
| Look up a recipient | Press Look up on the payment form after entering a valid address, or use the profile screen. | The verified graph is available when the owner is offline. Never published, withdrawn and unavailable are separate states. A wallet without a profile can still receive transfers. |
| Direct owner response and history | Owners may share their published card. Readers can supply the owner’s endpoint or request an older version. | Verify a fresh challenge and compare the signed reply with the finalized card. Fall back to the certified graph if the owner is offline or stale. Direct sharing requires a reachable endpoint and an open, unlocked screen. |
| Data verification | Under Opinion, endorse or dispute the accuracy of another organisation’s current profile version. | Nodes require owner economic activity within 30 days. An automatic credit or a vote does not qualify. Inactivity preserves previously accepted votes. |
| Trust | Independently vote for or against the organisation’s trustworthiness. | A finalized transfer between the two wallets in either direction is required. Pending transfers do not qualify. Further transfers add no weight. |
| Change or withdraw a vote | Replace or withdraw your own vote in either category separately. | One effective vote per voter and category. One vote suffices. A tie yields no data majority and 50% trust. After the last withdrawal, there is no percentage. |
| Update or change activity | Updating a card resets data votes and retains trust for the same activity. Select a new activity explicitly. | A new activity resets both aggregates. A prior finalized transfer can qualify the voter to cast a fresh trust vote. |
| Withdraw the card | Review and approve a signed withdrawal. The current view shows the withdrawal. | Historical versions remain readable. Payment addressing remains available. Replay and restart preserve the current state. |
| Verify the result | The wallet verifies the pinned network and responder, inclusion of the card and both aggregates, and the block signatures of at least two voters. | Nodes derive the counts from independent votes. A changed aggregate fails verification. The owner cannot set the trust index. |

The network evaluates the 30-day rule at the protocol time of the quoted next block. One second before expiry a data vote can still be cast. At exactly 30 days a new or revised vote is rejected. An existing vote still counts and can be withdrawn. The first new finalized outgoing transfer restores eligibility. Trust voting has its own eligibility rule.

Before signing a first publication, an update or a profile for an entirely new activity, the preview displays this warning.

> Your profile details will be public and permanently recorded on the UCSN blockchain. You can withdraw your profile later, but previously published versions will remain accessible.

## Approved data pricing and voluntary exit

The priced test network quotes atoms per 1024 bytes. Multiply the canonical signed message length by the rate effective at the quoted block height, divide by 1024 and round up to a whole atom. Both the signature and the approved fee field count. The owner sees the fee in the preview. A stale quote or insufficient funds cannot produce a new publication or charge. Resubmitting a finalized message returns the existing result. Voting, withdrawals and lookups are free.

Look up your own address to see participation status and the leave or rejoin button. Each action requires confirmation. Earlier votes and financial functions remain available after exit. Exited accounts cannot cast or revise votes or acquire new community allocations. Rejoining restores ordinary eligibility checks.

The revised implementation passed 48 distinct node, economic and integration tests, 13 Flutter tests and the separate Dart–S05 network round trip. Three voters and a reader starting with an empty journal reached the same state. A transfer settled after exit while voting stayed suspended and the earlier votes still counted. Re-entry restored trust voting on the basis of the earlier finalized transfer.

## Sending after finalized exit

The payment preview shows the recipient amount, community commission, operating fee and total sender debit. For a WS06 sender the wallet checks finalized participation evidence for the sender’s own address. The proof and payment quote must refer to the same network, next height and previous finalized checkpoint. Before signing the wallet checks again. A changed quote requires a new preview and approval. Resubmission of a previously signed order and verification of its receipt use the original terms.

Enter the transfer amount in atoms (the default) or in UCSN with up to eight decimal places. UCSN input accepts a decimal point or comma. Switching units preserves the value. The wallet rejects amounts smaller than one atom. When entering UCSN, the preview also shows the recipient amount and total debit in UCSN before signing.

The final receipt displays the recipient credit, community commission, operating fee and sender debit from the node response to eight decimal places. The wallet checks all four amounts against the signed order. After Anna left community participation, she sent Béla 0.01000000 UCSN for a total debit of 0.01000005 UCSN. Béla remained active and sent back 0.00250000 UCSN with a 0.00001250 UCSN commission and a 0.00000005 UCSN operating fee. Both final receipts and balance changes matched the previews in a wallet screen test on a local S05 network. [Wallet–S05 round-trip test](https://github.com/neero03gds-a11y/UCSN-Coin/blob/820cb27be1fa7c35fee24db6ce69f5d09de79cf7/simulations/computational/system_lab/s05_exit_roundtrip_test.dart)

For older development networks without participation, include the genesis-bound `binding` list in the connection profile. The wallet checks its digest against the network ID. Replace an old four-field connection profile with the expanded profile printed by the test network fixture for new transfers. Previously signed orders still support receipt lookup with the old profile.

For example, sending 10 UCSN with an operating fee of 5 atoms debits an exited sender 10.00000005 UCSN and credits the recipient 10 UCSN.

## Verified test baseline (ws06-v1)

On 17 December 2026 all 26 node tests and 13 Flutter tests passed with the [wallet source](https://github.com/neero03gds-a11y/UCSN-Wallet/tree/dc5d490c544e42e4e1dc0be208a1b931d4cdb33f) and the [earlier Coin revision](https://github.com/neero03gds-a11y/UCSN-Coin/tree/1fccecf9fb14225e32cde1f8277930b979f0bd48). A separate Dart–S05 network test verified the direct owner response, finalized payment, both vote types, rejection of a modified tally and history after withdrawal. The publication fee on this test baseline is fixed at 0 atoms.

## Scope and reproduction

Use the same configuration on all three voters and the reader. For the priced network set `"settlement": "network-v2", "community": "ws06-v2", "profile_rates": [[1,17],[5,23]]` in the `payments` object. Each pair specifies the activation height and atoms per 1024 bytes. The values 17 and 23 are test inputs. The earlier fee-free `ws06-v1` network retains its original identity and journal. Production unit-price calibration and native package launch checks remain open.

Use the [matching Coin revision](https://github.com/neero03gds-a11y/UCSN-Coin/tree/820cb27be1fa7c35fee24db6ce69f5d09de79cf7), Flutter 3.41.9 and the Coin lab Python dependencies. Set `UCSN_COIN_ROOT` to the absolute path of the Coin checkout. The fixture starts three voters and a reader over loopback TCP with separate data directories.

```sh
export UCSN_COIN_ROOT=/path/to/UCSN-Coin
cd integration/cake/keys
flutter pub get --enforce-lockfile
dart tool/ws06_roundtrip.dart "$UCSN_COIN_ROOT"
flutter test -j 1 tool/s05_ui_test.dart tool/ws06_ui_test.dart
```

The Flutter test publishes, looks up and withdraws a card from an unlocked wallet, then casts both vote types on a recipient found through the payment screen. All four Flutter platform variants run on Linux. Native full Cake package acceptance is a separate check.

## Restoring a WS06 wallet on another device

The local Cake application can back up keys and sign a test message offline. To check a published profile, participation status or a payment quote, connect to a reachable node on the same S05 test network using its connection profile.

1. On the first device, record both trial addresses and select the second wallet. If you have submitted an S05 transfer, check its receipt on the sending device before initiating another transfer elsewhere.
2. Select **Titkosított mentés megjelenítése** (show encrypted backup). Follow the [cross-platform trial](12_CAKE_TRIAL_PACKAGES.md) to restore the complete backup to an empty vault using the original passphrase. The backup carries both signing keys and the active selection. The local profile draft and the locally saved signed S05 order stay on the original installation.
3. Verify both addresses and enter the connection profile for an S05 node reachable from the new device. Use **Look up** to read the finalized participation and profile state. For a withdrawn profile, use **Previous version** to read the earlier publication.
4. For an exited sender, check the 0% community commission on a new payment preview. Verify the final receipt, select the first wallet and make a new backup. After restoring in the other direction, the first address should be active.

The Dart–S05 test restores to two fresh vaults and reads the finalized state from actual local nodes. The manual Windows, iPhone simulator and macOS trial requires the WS06 ZIP for each target.

## Balance, history and device unlock in the development build

Open **Balance and history**, paste your S05 connection profile and select **Refresh** to see confirmed and available funds, reservations and pending incoming funds. Choose a direction to browse finalized transfers. Each entry shows the counterparty, amount, commission, operating fee and payment ID. Refresh the list if a new block arrives while paging.

Under **My economic activity**, select **Verify economic statement** on a v2 network with the wallet economy policy enabled. Cake verifies the wallet, voting quorum, payment settlement evidence and the economic proof against the balance checkpoint. The statement shows both directions of reference turnover, the basis used, eligibility, remaining exclusion and earned, paid and pending entitlements. If the checkpoint changes, refresh the balance before fetching the statement again. Before the first finalized block, the screen explains that a certified statement is pending. The separate community participation query remains available.

Leave **Custom commission** blank to use the network rate. Active wallets default to 0.50%. Choose a higher rate in increments of 0.01 percentage points up to 100%. Review the total debit before signing. An opted-out wallet defaults to zero commission and pays the operating fee. Enter 0.25 for a discounted transfer. The sender must participate in the community and the network must enable the discount (S05 testnet option `--wallet-economy`). Cake requests the rate from the node, shows the total and the temporary redistribution exclusion, and rechecks the quote and checkpoint before signing.

To enable **Device unlock**, open the vault with its passphrase, select **Enable on this device** and authenticate with Cake. The device's secure storage holds this vault’s unlock key. Once locked, use the Cake PIN or biometrics enabled in Cake. To revoke access select **Disable device unlock**. Keep the passphrase for restoring the encrypted backup on another device. If Cake TOTP is enabled, use the vault passphrase.

## Reproducing the 0.25% transfer

Run the send-screen test from `integration/cake/keys` with UCSN-Coin `fbb1ece` or compatible v2 source. The test creates temporary wallets and a network. The gross transfer is 1,000,000 atoms, the commission is 2,500 and the operating fee is 5. It checks the pending and final receipts, duplicate submission, balances and redistribution exclusion.

```sh
flutter test --dart-define=UCSN_COIN_ROOT=/path/to/UCSN-Coin test/ws05_discount_test.dart
```

## Fixed 50/50 request · 21 December 2026

Use a locally configured connection profile for the quoting voter on the same `--shared-levy` v2 testnet in both wallets. On the S05 send screen the recipient chooses **Create 50/50 request**, enters the payer address and gross amount, reviews the terms and signs. **Copy signed request** exports JSON for the payer. The recipient signature alone reserves no funds.

The payer chooses **Pay 50/50 request**, pastes the request, checks both addresses, both commission shares, net credit and total debit, then approves. If the checkpoint changes before approval, the recipient must sign a fresh request. Once submitted, the wallet can query the saved payment for the original receipt.

For 1,000 gross atoms, the commission is 5 atoms. The payer covers 2 and the recipient covers 3. The payer also covers the 5-atom operating fee. The debit is 1,007 and the credit is 997 atoms. Reference turnover is 1,000 atoms for the payer and 997 for the recipient. The test exercises two independent wallet vaults, three local voters and one reader.

```sh
flutter test --dart-define=UCSN_COIN_ROOT=/path/to/UCSN-Coin test/ws05_shared_test.dart
```
