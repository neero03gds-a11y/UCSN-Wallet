# UCSN trial wallet and offline Coin checks

2026-12-16 · [Magyar](../hu/10_UCSN_PROBATARCA.md) · [WS02](05_SPRINTS.md#ws02) · [WS03](05_SPRINTS.md#ws03) · [First payment trial](09_LOCAL_PAYMENT_TRIAL.md)

**The Cake debug build offers a direct UCSN entry in the new wallet picker.** Both numbered test accounts exist only for the lifetime of the screen. The trial creates no persistent Cake entry, provides no live receiving address and handles no real funds.

## Try it

1. In the [debug copy](09_LOCAL_PAYMENT_TRIAL.md#setup), choose to create a wallet, then select **UCSN • Próbatárca**. An existing Cake wallet can use **Settings → UCSN • Helyi próba**. The restore and hardware wallet lists exclude the trial.
2. Wallet A has fixture ID 0 and B has ID 1. Each starts with 0.90000000 UCSN. Before the first approval, the network icon at the top right lets you choose R2-P9 v1, R2-P9 v2 or DAG-2. The default is R2-P9 v1. Switching clears the preview. After approval, reset the trial to change the network.
3. Review the amount, fee and total. **Próbafoglalás jóváhagyása** creates the test request. Switch to B to see the pending receipt. **Jóváírás szimulálása** advances the local simulation manually. This action is independent of future network receipt handling.

## Results

| Check | Result |
|---|---|
| [Flutter and local preview](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49708637975) | 8 payment model tests, 6 widget tests and 6 request tests passed. |
| [Cake Wallet 6.6.1 Linux](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49708062837) | Full application check in progress. |
| [Wallet → Coin](../../integration/cake/tool/coin_check.py) | Coin accepted 18 valid requests and rejected 246 altered cases. The encoded bytes matched Coin’s reference output. |
| Three local financial replicas | Spendable, held and settled balances matched at hold and after credit in all 18 cases. Repeating the request left the settled state unchanged. |
| [Coin → Wallet](../../integration/cake/tool/lab_receipts.dart) | The separate Dart checker accepted 18 complete certificate chains. The hold remained unchanged for all 144 invalid or mismatched chains. |

The [18 cases](../../integration/cake/tool/lab_packets.dart) cover three network variants, two directions and three amount–rate pairs. For 100,000 atoms at 50 basis points, the fee is 500 atoms. The sender ends with 89,899,500 and the recipient with 90,100,000 atoms. For 100 atoms both 25 and 50 basis points yield a zero fee but different authentication codes. The separate operating fee is zero in this pinned Coin scenario.

The [Wallet code](../../integration/cake/lib/ucsn_lab/lab_proof.dart) uses `UCSN-payment-v2`. HMAC-SHA256 binds the network name, version, variant, genesis digest and seven request fields. The [Coin lab](https://github.com/neero03gds-a11y/UCSN-Coin/blob/f03b594050f62849b1df4edf84d5b5b894fa99dd/simulations/computational/system_lab/execution.py) uses public fixture keys. Anyone can reproduce the tag, so it cannot establish ownership.

## Scope

The harness supplies one preordered transfer to Coin’s original financial code. The three replicas communicate through a local queue. The harness closes and reopens their temporary databases after hold, debit and credit. The [return check](../../integration/cake/tool/check_receipts.dart) uses the original wallet data to validate two distinct votes per step, prior state and references between decisions. It also checks repeated delivery and a late hold.

The check covers the first operation, fixed opening state and public lab fixtures. The UI runs separately from the harness. Network ordering, reconnecting to a running node, a persistent UCSN wallet type, private-key signing and key recovery remain open. See [WQ06](06_QUESTIONS.md#wq06), [WQ07](06_QUESTIONS.md#wq07) and [WQ10](06_QUESTIONS.md#wq10).

## Reproduce

Tested with [Wallet 8099392](https://github.com/neero03gds-a11y/UCSN-Wallet/tree/8099392405d7296c4af4bd957c7a7e46c2a3dbe1) and [Coin f03b594](https://github.com/neero03gds-a11y/UCSN-Coin/tree/f03b594050f62849b1df4edf84d5b5b894fa99dd) on Linux x64, Flutter 3.41.9 and Dart 3.11.5. Run from `integration/cake` after [local setup](09_LOCAL_PAYMENT_TRIAL.md#setup). The Coin checkout is read-only. The harness writes to a temporary directory.

```bash
set -e
work=$(mktemp -d)
git clone --branch prototype --single-branch https://github.com/neero03gds-a11y/UCSN-Coin.git "$work/coin"
git -C "$work/coin" checkout --detach f03b594050f62849b1df4edf84d5b5b894fa99dd
dart tool/lab_packets.dart > "$work/packets.ndjson"
python3 -B tool/coin_check.py "$work/coin" "$work/receipts.json" < "$work/packets.ndjson"
dart tool/check_receipts.dart "$work/receipts.json"
```
