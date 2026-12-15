# UCSN-Wallet · Open questions and checks

[Magyar](../hu/06_KERDESEK.md) · [Sprint plan](05_SPRINTS.md) · [Eligibility inventory](05_SPRINTS.md#eligibility)

2026-12-15 · 2 closed decisions and 23 open items. **D** requires an owner decision, **C** depends on Coin data or an interface, and **M** requires a Wallet measurement or test. Keep IDs stable. When closing an item, record the date and a link to the decision or result next to the entry and update the sprint log. Coin questions are references. Track Wallet work here.

**Next decision** · [WQ03](#wq03) – Can a contact card display one status or several at a time?

## [WS01](05_SPRINTS.md#ws01) · Requirements and open questions

| ID | Type | Question and completion criteria | References |
|---|---|---|---|
| <a id="wq01"></a>WQ01 | D | **CLOSED · 2026-12-15** · [W03.14](01_IDEA_REGISTER.md#w03-14) · After 30 days of M05 inactivity, casting and revising data verification votes is suspended. Existing votes remain valid and renewed activity restores eligibility. M03 does not restrict voting. The trust vote condition is unchanged. | [W03.13](01_IDEA_REGISTER.md#w03-13) · [Q41](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q41) · [Q52](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q52) |
| <a id="wq02"></a>WQ02 | D | **CLOSED · 2026-12-15** · [W03.15](01_IDEA_REGISTER.md#w03-15) · Publishing a revised card requires fresh verification. Keep the trust index and allow retrieval of the previous card from the graph. [WQ25](#wq25) tracks the remaining voting decisions. | [W03.13](01_IDEA_REGISTER.md#w03-13) · [Q52](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q52) · [Q66](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q66) |
| <a id="wq03"></a>WQ03 | D | **PARTIALLY DECIDED · 2026-12-15** · [W03.16](01_IDEA_REGISTER.md#w03-16) · Individual, Entrepreneur/company, Aid organization, State. **Can a contact card display one status or several at a time?** Define fields, visibility, editing, links, attachments and withdrawal rules. | [W03.1](01_IDEA_REGISTER.md#w03-1) · [W05.1](01_IDEA_REGISTER.md#w05-1) · [Q51](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q51) · [Q71](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q71) |
| <a id="wq04"></a>WQ04 | D | **What belongs in the first test release?** Identify required and deferred features, how to show unsupported operations and the proposed platform order. | [W04.3](01_IDEA_REGISTER.md#w04-3) · [W07](01_IDEA_REGISTER.md#w07) · [W08.2](01_IDEA_REGISTER.md#w08-2) · [Q49](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q49) · [Q53](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q53) · [Q56](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q56) |
| <a id="wq25"></a>WQ25 | D | **Which rules govern the tallies?** Decide how to handle withdrawal of an individual vote, minimum participation and ties separately for data verification and trust. | [WQ02](#wq02) · [W03.7](01_IDEA_REGISTER.md#w03-7) · [W03.15](01_IDEA_REGISTER.md#w03-15) · [Q52](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q52) |

## [WS02](05_SPRINTS.md#ws02) · Cake Wallet compatibility

| ID | Type | Question and completion criteria | References |
|---|---|---|---|
| <a id="wq05"></a>WQ05 | M | **Which pinned Cake Wallet revision needs the least custom integration work?** Compare versions, licenses, dependencies, reusable modules, affected files and platform constraints. | [W08.2](01_IDEA_REGISTER.md#w08-2) · [Q65](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q65) · [Q70](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q70) |
| <a id="wq06"></a>WQ06 | C | **Which minimum API can demonstrate compatibility?** Specify the interfaces and test fixtures for a joint addressing, signing, state query and test transfer trial. | [W08.2](01_IDEA_REGISTER.md#w08-2) · [Q21](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q21) · [Q25](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q25) · [Q65](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q65) |

## [WS03](05_SPRINTS.md#ws03) · Wallet and key management

| ID | Type | Question and completion criteria | References |
|---|---|---|---|
| <a id="wq07"></a>WQ07 | C | **How do addresses and keys map to a wallet?** Obtain agreed test vectors for multiple addresses, key rotation and recovery. | [W02](01_IDEA_REGISTER.md#w02) · [Q21](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q21) |
| <a id="wq08"></a>WQ08 | D | **How should multiple wallets and local protection work?** Specify import, backup, switching, PIN, biometric unlock and recovery failure feedback. | [W01](01_IDEA_REGISTER.md#w01) · [W02](01_IDEA_REGISTER.md#w02) · [Q21](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q21) · [Q70](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q70) |

## [WS04](05_SPRINTS.md#ws04) · UCSN connectivity and shared API

| ID | Type | Question and completion criteria | References |
|---|---|---|---|
| <a id="wq09"></a>WQ09 | C | **How does the client verify the network and events?** Identify API version, connection process, system address, event ID, state proof and error codes. | [W03.12](01_IDEA_REGISTER.md#w03-12) · [W04.6](01_IDEA_REGISTER.md#w04-6) · [Q20](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q20) · [Q23](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q23) · [Q25](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q25) · [Q61](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q61) |
| <a id="wq10"></a>WQ10 | M | **How does state recover on reconnect?** Measure reconciliation of pending entries, stale reply detection and the effect of repeated events. | [W04.6](01_IDEA_REGISTER.md#w04-6) · [Q01](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q01) · [Q02](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q02) · [Q05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q05) · [Q24](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q24) |
| <a id="wq24"></a>WQ24 | C | **How does the wallet identify initial and currently effective eligibility rules?** Assess a genesis-bound version and rule digest, access to a verifiable rule definition, activation of later revisions and feedback for an unknown version. | [W05.3](01_IDEA_REGISTER.md#w05-3) · [W03.12](01_IDEA_REGISTER.md#w03-12) · [Q20](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q20) · [Q25](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q25) · [Q48](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q48) |

## [WS05](05_SPRINTS.md#ws05) · Sending, receiving and payment requests

| ID | Type | Question and completion criteria | References |
|---|---|---|---|
| <a id="wq11"></a>WQ11 | C | **When is a fee preview valid?** Identify the network fee source, validity period, rounding and approval process for changed terms. | [W04.4](01_IDEA_REGISTER.md#w04-4) · [Q25](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q25) · [Q39](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q39) · [Q67](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q67) |
| <a id="wq12"></a>WQ12 | C | **When can a shared-levy request be enabled?** Confirm ECO-R004 support, matching terms for both parties, expiry, cancellation and exactly-once settlement. | [W04.2](01_IDEA_REGISTER.md#w04-2) · [W04.3](01_IDEA_REGISTER.md#w04-3) · [Q64](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q64) · [Q68](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q68) · [Q69](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q69) |
| <a id="wq13"></a>WQ13 | M | **Does the wallet track payment state correctly?** Exercise reservation, notice, pending state and final credit with outages and delayed receipts. | [W04.5](01_IDEA_REGISTER.md#w04-5) · [W04.6](01_IDEA_REGISTER.md#w04-6) · [Q01](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q01) · [Q02](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q02) · [Q53](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q53) |

## [WS06](05_SPRINTS.md#ws06) · Public profile and community voting

| ID | Type | Question and completion criteria | References |
|---|---|---|---|
| <a id="wq14"></a>WQ14 | C | **How is the latest published profile verified?** Resolve direct reply and graph lookup order, freshness, size, retention and proof of publisher charges. How can a previous version be retrieved from the graph, and what proves which version a data verification vote covers? | [W03.15](01_IDEA_REGISTER.md#w03-15) · [W03.9](01_IDEA_REGISTER.md#w03-9) · [W03.11](01_IDEA_REGISTER.md#w03-11) · [Q62](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q62) · [Q66](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q66) |
| <a id="wq15"></a>WQ15 | C | **How does the network prove the two voting conditions?** Obtain separate evidence of activity and a settled transfer with the rated wallet. Show unknown status when evidence is unavailable. M05 activity must be available independently of M03 exclusion. | [W03.13](01_IDEA_REGISTER.md#w03-13) · [W03.14](01_IDEA_REGISTER.md#w03-14) · [Q41](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q41) · [Q52](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q52) |
| <a id="wq16"></a>WQ16 | M | **Do both tallies remain correct after a revision?** Check counts and percentages with no votes, repeated transfers, revised votes and resync. Check just before, at and after the 30-day boundary, retained votes and reactivation during an M03 exclusion. Saving a draft must leave both tallies unchanged. After publication only data verification restarts. Confirm that the first new vote and a resync exclude old verification votes, and that the previous card can be retrieved separately. | [W03.7](01_IDEA_REGISTER.md#w03-7) · [W03.8](01_IDEA_REGISTER.md#w03-8) · [W03.13](01_IDEA_REGISTER.md#w03-13) · [W03.14](01_IDEA_REGISTER.md#w03-14) · [W03.15](01_IDEA_REGISTER.md#w03-15) · [Q52](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q52) · [Q66](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q66) |

## [WS07](05_SPRINTS.md#ws07) · Economic information and eligibility

| ID | Type | Question and completion criteria | References |
|---|---|---|---|
| <a id="wq17"></a>WQ17 | C | **How are verified economic states displayed?** Map sources and update times to reference turnover, entitlements, payouts and reasons for suspension. | [W05](01_IDEA_REGISTER.md#w05) · [W05.1](01_IDEA_REGISTER.md#w05-1) · [Q25](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q25) · [Q40](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q40) · [Q41](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q41) · [Q43](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q43) · [Q44](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q44) |
| <a id="wq18"></a>WQ18 | D | **Where and in what detail can users see all conditional eligibility rules?** The overview is accepted. Confirm placement under Profile, state labels, explanations and available next actions. | [W05.2](01_IDEA_REGISTER.md#w05-2) · [Q25](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q25) · [Q41](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q41) · [Q52](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q52) · [Q53](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q53) |

## [WS08](05_SPRINTS.md#ws08) · Automation and notifications

| ID | Type | Question and completion criteria | References |
|---|---|---|---|
| <a id="wq19"></a>WQ19 | D | **What happens to a scheduled transfer while offline?** Define authorization lifetime, editing and cancellation boundaries, missed dates and changed fees. | [W01](01_IDEA_REGISTER.md#w01) · [W07](01_IDEA_REGISTER.md#w07) · [Q64](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q64) · [Q72](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q72) |
| <a id="wq20"></a>WQ20 | M | **Which events require a new notification?** Check for duplicate notices and regressions to older state when returning from the background. | [W04.6](01_IDEA_REGISTER.md#w04-6) · [W07](01_IDEA_REGISTER.md#w07) · [Q05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q05) · [Q72](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q72) |

## [WS09](05_SPRINTS.md#ws09) · Security and platform checks

| ID | Type | Question and completion criteria | References |
|---|---|---|---|
| <a id="wq21"></a>WQ21 | M | **Which platforms have verified recovery and upgrade behavior?** Provide installation, backup, recovery and migration records per platform. | [W02](01_IDEA_REGISTER.md#w02) · [W08.2](01_IDEA_REGISTER.md#w08-2) · [Q49](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q49) · [Q54](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q54) · [Q70](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q70) |
| <a id="wq22"></a>WQ22 | M | **Is the eligibility overview complete and consistent?** Compare every conditional action against the matching screen and network state. Test missing evidence separately. | [W05.2](01_IDEA_REGISTER.md#w05-2) · [Q25](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q25) · [Q52](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q52) · [Q53](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q53) |

## [WS10](05_SPRINTS.md#ws10) · Testnet release

| ID | Type | Question and completion criteria | References |
|---|---|---|---|
| <a id="wq23"></a>WQ23 | D | **Under which conditions can the test build ship?** Record supported platforms, final eligibility review, known issues, release owner and release decision. | [W05.2](01_IDEA_REGISTER.md#w05-2) · [W08.2](01_IDEA_REGISTER.md#w08-2) · [Q49](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q49) · [Q55](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q55) · [Q56](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q56) |
