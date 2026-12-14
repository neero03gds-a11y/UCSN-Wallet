# Technology candidates

2026-12-14 · PROPOSED · preliminary ideas; no fork or compatibility measurements.

| Candidate | Potential reuse to investigate |
|---|---|
| [Cake Wallet](https://github.com/cake-tech/cake_wallet) | Primary research candidate; Flutter/Dart, multi-chain modular interface; possible cw_ucsn adapter |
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
