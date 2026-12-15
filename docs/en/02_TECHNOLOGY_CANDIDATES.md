# Technology candidates

[Current W08.2 decision](01_IDEA_REGISTER.md#w08-2) · [Compatibility trial](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q65) · [Platforms](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q70)

2026-12-14 · PROPOSED · preliminary ideas; no fork or compatibility measurements.

| Candidate | Potential reuse to investigate |
|---|---|
| [Cake Wallet](https://github.com/cake-tech/cake_wallet) | Primary research candidate; Flutter/Dart, multi-chain modular interface; possible cw_ucsn adapter |
| [Stack Wallet](https://github.com/cypherstack/stack_wallet) | W-R001: strong five-platform Flutter fallback; GPL-3.0 |
| [Coin Wallet](https://github.com/CoinSpace/CoinSpace) | W-R001: broad platform coverage, MIT; assess server dependency |
| [OneKey](https://github.com/OneKeyHQ/app-monorepo) | W-R001: excluded from direct reuse under current license absent separate permission |
| [Kaspium](https://github.com/azbuky/kaspium_wallet) | DAG wallet connectivity, Natrium-based Flutter interface |
| [Electrum](https://github.com/spesmilo/electrum) | Python diagnostic/prototype wallet; replace Bitcoin-specific components |
| [Edge](https://github.com/EdgeApp/edge-core-js) | Modular multi-network engine and adapters |
| [Unstoppable Wallet](https://github.com/horizontalsystems/unstoppable-wallet-android) | Native mobile interface and architecture |
| [BlueWallet](https://github.com/BlueWallet/BlueWallet) | Mobile interface and Bitcoin wallet functions |
| [Sparrow](https://github.com/sparrowwallet/sparrow) | Desktop interface and transaction tools |
| [Trust Wallet Core](https://github.com/trustwallet/wallet-core) | Multi-chain cryptographic engine and new-chain adaptation |
| [Bitcoin Dev Kit](https://github.com/bitcoindevkit/bdk) | Key and Bitcoin transaction patterns; not a native UCSN engine |

- Reuse candidates: UI, key storage, backups, QR, address book, local protection, subject to security and license checks.
- Native UCSN adaptation: addressing, signed transaction format, networking, consensus proof verification, economic state and aid.
- Possible architecture: interface → shared wallet functions → UCSN Wallet Core/adapter → UCSN API/SDK → UCSN-Coin network. The economic engine remains on the network.
- Cake Wallet and Flutter are primary research candidates, not an approved final technology choice. The SDK may initially reside in the wallet repository and later be separated if needed.
- Later review: exact versions, upstream licenses, dependencies, platforms, key compatibility, maintainability and actual code reuse. Third-party code does not automatically become MIT-licensed.

2026-12-15: [W-R001 – Multi-platform wallet base assessment](04_MULTIPLATFORM_WALLET_BASE_ASSESSMENT.md) – preliminary source-based comparison, Cake remains primary candidate.
