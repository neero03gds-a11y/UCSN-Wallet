# W-R001 – Selection of a multi-platform wallet base

[Coin ↔ Wallet](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/docs/en/10_WALLET_INTEGRATION.md) · [Sprints](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md) · [Questions](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md) · [Change tracking](03_DEVELOPMENT_POLICY.md#sync)

2026-12-15 · PROPOSED · preliminary source-code and documentation review; no fork, compilation, security audit or actual UCSN integration measurement.

> **2026-12-15 – Project owner approval (W08.2):** the proposed order is accepted; Cake Wallet is the primary starting point, with actual integration still subject to compatibility and licensing assessment. The assessment does not establish verified compatibility.

## Goal and selection criteria
Under W08.1 and the project owner's expanded request, the common wallet for iOS, Android, macOS, Windows and Linux should start from an existing, preferably shared codebase. The main goal is minimizing the code that must actually be rewritten and unnecessary external service dependencies. The platform list is the assessment target; final release priority is open. Licensing and local owner control are screening criteria.

## Shortlist

| Candidate | Platforms (vendor documentation, source/releases) | Technology and licensing observations | Preliminary assessment |
|---|---|---|---|
| Cake Wallet | iOS, Android, macOS, Windows, Linux | Flutter/Dart, shared cw_core, separate chain packages, MIT project license | 1. Primary integration candidate; specific guide for adding a new native wallet type |
| Stack Wallet | iOS, Android, macOS, Windows, Linux | Flutter/Dart, common Wallet abstraction, chain implementations, GPL-3.0; local notification and transaction-tracking components | 2. Strong fallback; distributed derivative GPL obligations, dependencies and native build require separate review |
| Coin Wallet (CoinSpace) | iOS, Android, macOS, Windows, Linux, web, Tor | Vue web interface, Electron/PhoneGap packaging, separate chain packages, MIT project license; documented server-dependent PIN unlock | 3. Broad platform coverage; assess and if needed replace backend dependency for UCSN's autonomous key/unlock model |
| OneKey | iOS, Android, macOS, Windows, Linux, browser extension | React Native/Electron, shared packages; current O-SSL license does not grant general modification/distribution rights | Excluded from direct code-reuse shortlist absent separate permission |

Cake's current README does not consistently list Windows, but the [Windows build guide](https://github.com/cake-tech/cake_wallet/blob/86d9eb9003eecd3336e45f83207d7dd30162031e/docs/builds/WINDOWS.md) and [official releases](https://github.com/cake-tech/cake_wallet/releases) establish a Windows version; uniform versions and chain features across platforms have not been established. Stack's [build documentation](https://github.com/cypherstack/stack_wallet/blob/eb58d470bb2b31def8853ccdbd296141d3bd32dc/docs/building.md) includes native dependencies. Kaspium is officially an Android/iOS MIT Flutter project; it remains a DAG reference. Electrum, BlueWallet, Edge, Unstoppable, Sparrow, Trust Wallet Core and BDK retain their earlier roles (see candidate list 02); they have not established equivalent coverage of all five platforms through a common app or are not complete wallet applications.

## Functional fit – initial Cake Wallet assessment

| UCSN requirement | Existing component/reference | Required UCSN extension |
|---|---|---|
| Dashboard, balance, history, pending transfers | Common WalletBase, dashboard, transaction history, pending transaction | UCSN available/reserved balance, network finality state and economic data |
| Creation, import, recovery, multiple wallets | WalletService, new wallet/recovery views, wallet list, backup | UCSN identity, address/key/signature standards, network wallet creation; key-format compatibility not assumed |
| Send, QR, levy choice | Send view, QR scanner, transaction/fee preview, Money | UCSN signed transaction format, levy and total debit display; verified network settlement |
| Receive (W04.1–W04.3) | PaymentRequest URI/invoice parser, receive view; PayJoin as a separate protocol reference | Receive initiates only addressed shared-levy requests. Native request, messaging, bilateral authorization and atomic settlement; ECO-R004 integration open |
| Contact card, address resolution, own profile | Address book, AddressResolverService, existing views | UCSN address-to-public-profile binding, status data, links to sources and documents ([W03.23](01_IDEA_REGISTER.md#w03-23)) |
| Verification, trust index, opinion | UI and integration patterns; no equivalent ready feature verified | Separate tallies and voting processes under W03.1–W03.8; network proofs |
| Economic data, redistribution, aid | Balance, list and transaction interfaces | UCSN economic state, reference turnover, eligibility, community claim/credit and aid recipient profiles |
| Security, PIN, biometrics, backup | auth, biometric_auth, backup, wallet service | Integrate native UCSN key management, local owner control and security validation on each platform |
| Notifications | Background synchronization; complete UCSN push support across platforms not verified | Fast message channel for requests/transactions, notification adapters, resynchronization; offline and platform-specific limits |
| Recurring/scheduled transfers | No ready reusable general feature verified | Separately research owner authorization, scheduling, signing and offline execution; no external spending authority |

The network is authoritative for native economic rules and community status. The existing wallet can supply only the interface, general wallet infrastructure and compatible cryptographic components. Existing multicoin and provider features are not necessarily UCSN requirements; assess removal/disablement cost as well.

## Proposed selection gate (later, separately approved)
1. Check a pinned stable upstream version's license, dependencies, platform builds and fundamental local key/backup functions; compare Cake and Stack and, if needed, Coin Wallet.
2. Fit the expected UCSN Wallet Core/API contract to the shared application's internal interfaces. First use a minimal test-network probe (balance, address, signed transaction creation/send, network-state query); do not change economic rules.
3. Measure changed/new files, added handwritten code, per-platform changes, required dependencies/backend services and build/test results with equal feature scope. Do not assign a percentage of reused code without measurement.
4. Project owner determines the final base following measurement. This assessment does not start implementation.

## Sources and inspected code locations (2026-12-15)
- Cake: [README](https://github.com/cake-tech/cake_wallet/blob/86d9eb9003eecd3336e45f83207d7dd30162031e/README.md), [MIT license](https://github.com/cake-tech/cake_wallet/blob/86d9eb9003eecd3336e45f83207d7dd30162031e/LICENSE.md), [new non-EVM wallet type guide](https://github.com/cake-tech/cake_wallet/blob/86d9eb9003eecd3336e45f83207d7dd30162031e/docs/ADDING_NEW_WALLET_TYPES.md), [WalletBase](https://github.com/cake-tech/cake_wallet/blob/86d9eb9003eecd3336e45f83207d7dd30162031e/cw_core/lib/wallet_base.dart), [WalletService](https://github.com/cake-tech/cake_wallet/blob/86d9eb9003eecd3336e45f83207d7dd30162031e/cw_core/lib/wallet_service.dart), [PendingTransaction](https://github.com/cake-tech/cake_wallet/blob/86d9eb9003eecd3336e45f83207d7dd30162031e/cw_core/lib/pending_transaction.dart), [PaymentRequest](https://github.com/cake-tech/cake_wallet/blob/86d9eb9003eecd3336e45f83207d7dd30162031e/lib/utils/payment_request.dart), [AddressResolverService](https://github.com/cake-tech/cake_wallet/blob/86d9eb9003eecd3336e45f83207d7dd30162031e/lib/core/address_resolver/address_resolver_service.dart).
- Stack: [README](https://github.com/cypherstack/stack_wallet/blob/eb58d470bb2b31def8853ccdbd296141d3bd32dc/README.md), [GPL license](https://github.com/cypherstack/stack_wallet/blob/eb58d470bb2b31def8853ccdbd296141d3bd32dc/LICENSE), [Wallet abstraction](https://github.com/cypherstack/stack_wallet/blob/eb58d470bb2b31def8853ccdbd296141d3bd32dc/lib/wallets/wallet/wallet.dart), [TransactionNotificationTracker](https://github.com/cypherstack/stack_wallet/blob/eb58d470bb2b31def8853ccdbd296141d3bd32dc/lib/services/transaction_notification_tracker.dart), [releases](https://github.com/cypherstack/stack_wallet/releases).
- CoinSpace: [README](https://github.com/CoinSpace/CoinSpace/blob/a2655e5435b76508948d695de130bb24c889210d/README.md), [MIT license](https://github.com/CoinSpace/CoinSpace/blob/a2655e5435b76508948d695de130bb24c889210d/LICENSE), [web package](https://github.com/CoinSpace/CoinSpace/blob/a2655e5435b76508948d695de130bb24c889210d/web/package.json), [server package](https://github.com/CoinSpace/CoinSpace/blob/a2655e5435b76508948d695de130bb24c889210d/server/package.json), [PIN-unlock explanation](https://support.coin.space/hc/en-us/articles/115001633607-Why-do-I-need-a-passphrase-and-a-PIN).
- OneKey: [README](https://github.com/OneKeyHQ/app-monorepo/blob/ef950d29d0f9fa41930397dbf4b675d24d14b1f2/README.md), [O-SSL license](https://github.com/OneKeyHQ/app-monorepo/blob/ef950d29d0f9fa41930397dbf4b675d24d14b1f2/LICENSE.md); licensing must be checked independently for the version and dependencies actually considered for reuse.
- [Kaspium](https://github.com/azbuky/kaspium_wallet); [BlueWallet](https://github.com/BlueWallet/BlueWallet); [Electrum](https://github.com/spesmilo/electrum).

Presence of code locations and documented features does not establish UCSN compatibility, security compliance or uniform cross-platform operation.
