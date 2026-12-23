# UCSN-Wallet · Independent sprint plan

[Magyar](../hu/05_SPRINTEK.md) · [Wallet questions](06_QUESTIONS.md) · [Requirements](01_IDEA_REGISTER.md) · [Development policy](03_DEVELOPMENT_POLICY.md) · [Eligibility](#eligibility)

2026-12-15 · Project owner approved the WS01–WS10 plan. Detailed tasks and acceptance checks are planning proposals. Local development started alongside the network.

**[WS01](#ws01), [WS02](#ws02), [WS03](#ws03) and [WS06](#ws06) are active.** The initial requirements and dependency mapping is complete. [WQ01](06_QUESTIONS.md#wq01) and [WQ02](06_QUESTIONS.md#wq02) are closed. A wallet can select one of four public statuses at a time ([W03.16](01_IDEA_REGISTER.md#w03-16)). Individual profiles are optional and have neither data verification nor a trust index ([W03.17](01_IDEA_REGISTER.md#w03-17)). The three organizational statuses require at least one verifiable public source ([W03.18](01_IDEA_REGISTER.md#w03-18)). Businesses and aid organizations must provide each of the two identifiers they hold ([W03.19](01_IDEA_REGISTER.md#w03-19)). State card fields and publication of the address on the official website are approved ([W03.20](01_IDEA_REGISTER.md#w03-20)). Businesses and aid organizations are strongly encouraged to display the address on their own channels ([W03.21](01_IDEA_REGISTER.md#w03-21)). An aid organization’s official registry entry is sufficient as its sole source ([W03.22](01_IDEA_REGISTER.md#w03-22)). The first release supports document links only ([W03.23](01_IDEA_REGISTER.md#w03-23)). Public profile withdrawal is approved ([W03.24](01_IDEA_REGISTER.md#w03-24)). Owners declare a new activity, which restarts both ratings ([W03.25](01_IDEA_REGISTER.md#w03-25)). Basic wallet functions remain available after voluntary exit ([W02.1](01_IDEA_REGISTER.md#w02-1)). [WQ26](06_QUESTIONS.md#wq26) tracks displaying the economic engine’s results. [WQ25](06_QUESTIONS.md#wq25) is closed. [W03.26](01_IDEA_REGISTER.md#w03-26) covers participation, withdrawal and ties. The eligibility view can be designed without changing Coin.

**[Cake Wallet integration sprint](07_CAKE_INTEGRATION_SPRINT.md)** · The [W-R002](08_CAKE_COMPATIBILITY.md) source review is complete. [UCSN trial wallet](10_UCSN_TRIAL_WALLET.md) · 20 passing tests. Wallet and Coin financial code agreed in 18 local cases. Testing against a running node is pending.

| Sprint | Scope | Status | Coin dependency |
|---|---|---|---|
| [WS01](#ws01) | Requirements and open questions | Active | [S01](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s01) · [S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s05) · [S10](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s10) |
| [WS02](#ws02) | Cake Wallet integration sprint and compatibility | In development, local trial passed | [S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s05) · [S10](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s10) |
| [WS03](#ws03) | Wallet and key management | Persistent local trial wallets verified | [S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s05) |
| [WS04](#ws04) | UCSN connectivity and shared API | Planned | [S01](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s01) · [S02](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s02) · [S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s05) |
| [WS05](#ws05) | Sending, receiving and payment requests | Partially integrated · see feature table below | [S01](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s01) · [S02](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s02) · [S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s05) · [S07](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s07) · [S08](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s08) |
| [WS06](#ws06) | Public profile and community voting | Active | [S02](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s02) · [S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s05) · [S10](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s10) |
| [WS07](#ws07) | Economic information and eligibility | Personal statement integrated on the development branch | [S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s05) · [S08](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s08) |
| [WS08](#ws08) | Incoming notifications and scheduling | Enter the connection profile and refresh **Balance and history** once to start watching certified holds and final credits. The status stays visible when the section is collapsed. On disconnect the wallet marks the last known state, then refreshes the ledger and history on recovery. A closed iOS wallet supports [private APNs enrollment and a node-side relay](../../integration/cake/push/README.md). Physical-device delivery, scheduling and cancellation remain to be tested or implemented. [Recipient disconnection test](../../integration/cake/keys/test/ws08_notice_test.dart) |
| [WS09](#ws09) | Security and platform checks | Planned | [S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s05) · [S06](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s06) · [S10](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s10) |
| [WS10](#ws10) | Testnet release | Planned | [S06](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s06) · [S10](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s10) |

<a id="wallet-tasks"></a>
## Open wallet implementation tasks

Cake development branch feature status on 21 December 2026.

| Sprint | Feature | Current behaviour and remaining Cake work |
| --- | --- | --- |
| [WS05](#ws05) | Scan a recipient address | The wallet can display its own address as a QR code. Connect the scanner to the send screen, validate the address and fill the recipient field. |
| [WS08](#ws08) | Notifications and scheduling | Implement UCSN event notifications, owner-authorized scheduling and cancellation. An approved operation must execute at most once after reconnecting or receiving a duplicate notification. |
| [WS05](#ws05) | 0.25% transfer | Cake requests a 25-basis-point quote from a v2 wallet-economy network, shows the total debit and temporary exclusion, and refreshes the quote before signing. [Send form to final receipt test](../../integration/cake/keys/test/ws05_discount_test.dart) |
| [WS05](#ws05) | Fixed 50/50 payment request | The recipient signs and exports the request as JSON. The payer checks it against their node and approves. Both histories display the fee split and the incoming list shows net credit. [Two-wallet network test](../../integration/cake/keys/test/ws05_shared_test.dart) |
| [WS07](#ws07) | Personal economic statement | Cake verifies and shows incoming and outgoing reference turnover, the reference basis, eligibility, remaining exclusion and earned, paid and pending entitlements at the balance checkpoint. [Three payments, two wallets](../../integration/cake/keys/test/ws07_economy_test.dart) |
| [WS06](#ws06) · [WS07](#ws07) · [WS08](#ws08) | ECO-R005 · 2026-12-24 | Open work. Declaration, notices, suspension, public appeal, community veto, exclusion, retroactive credit, one-year donations, optional public names and [network lookups](#ws04). |

## Reviewed baseline

- The [candidate study](04_MULTIPLATFORM_WALLET_BASE_ASSESSMENT.md) is complete. Cake Wallet is the first candidate. WS02 and WS09 cover licensing, compatibility and platform evidence.
- At the reviewed [Coin sprint snapshot](https://github.com/neero03gds-a11y/UCSN-Coin/blob/99b02eb4355eb6dcc973cef4c49af327d3d0c0f7/docs/prototype/SPRINTS.en.md#sprint-status), S02 is active and S01 remains open. Lab results for the [system address](https://github.com/neero03gds-a11y/UCSN-Coin/blob/99b02eb4355eb6dcc973cef4c49af327d3d0c0f7/docs/prototype/GENESIS_SYSTEM_ADDRESS.md), [read replica catch-up](https://github.com/neero03gds-a11y/UCSN-Coin/blob/99b02eb4355eb6dcc973cef4c49af327d3d0c0f7/docs/prototype/READ_REPLICA_CATCHUP.md) and [overlapping payments](https://github.com/neero03gds-a11y/UCSN-Coin/blob/99b02eb4355eb6dcc973cef4c49af327d3d0c0f7/docs/prototype/PAYMENT_OVERLAP.md) inform WS04–WS06. Application behavior needs separate verification.
- [W03.13](01_IDEA_REGISTER.md#w03-13) defines voter eligibility. [Coin Q52](https://github.com/neero03gds-a11y/UCSN-Coin/blob/99b02eb4355eb6dcc973cef4c49af327d3d0c0f7/docs/prototype/QUESTIONS.en.md#q52) still lists eligibility as open. The [lab code](https://github.com/neero03gds-a11y/UCSN-Coin/blob/99b02eb4355eb6dcc973cef4c49af327d3d0c0f7/simulations/computational/system_lab/system_address.py) tracks votes by wallet pair and type. [WQ15](06_QUESTIONS.md#wq15) tracks proof of activity and prior settlement.

<a id="ws01"></a>
## WS01 · Requirements and open questions

[W01](01_IDEA_REGISTER.md#w01) · [W03.13](01_IDEA_REGISTER.md#w03-13) · [W03.14](01_IDEA_REGISTER.md#w03-14) · [W03.15](01_IDEA_REGISTER.md#w03-15) · [W03.16](01_IDEA_REGISTER.md#w03-16) · [W03.17](01_IDEA_REGISTER.md#w03-17) · [W03.18](01_IDEA_REGISTER.md#w03-18) · [W03.19](01_IDEA_REGISTER.md#w03-19) · [W03.20](01_IDEA_REGISTER.md#w03-20) · [W03.21](01_IDEA_REGISTER.md#w03-21) · [W03.22](01_IDEA_REGISTER.md#w03-22) · [W03.23](01_IDEA_REGISTER.md#w03-23) · [W03.24](01_IDEA_REGISTER.md#w03-24) · [W03.25](01_IDEA_REGISTER.md#w03-25) · [W03.26](01_IDEA_REGISTER.md#w03-26) · [W04.6](01_IDEA_REGISTER.md#w04-6) · [W05.1](01_IDEA_REGISTER.md#w05-1) · [W08.2](01_IDEA_REGISTER.md#w08-2) · [WQ01](06_QUESTIONS.md#wq01) · [WQ02](06_QUESTIONS.md#wq02) · [WQ03](06_QUESTIONS.md#wq03) · [WQ04](06_QUESTIONS.md#wq04) · [WQ18](06_QUESTIONS.md#wq18) · [WQ25](06_QUESTIONS.md#wq25) · [W02.1](01_IDEA_REGISTER.md#w02-1) · [WQ26](06_QUESTIONS.md#wq26)

Separate accepted rules, proposals and prototype evidence. [W08.3](01_IDEA_REGISTER.md#w08-3) defines the ten features for the first test release and deferred work.

**Completion** — Each planned feature has a requirement, owning sprint and acceptance check. The project owner has agreed the scope of the first release. Remaining dependencies are assigned to their sprints.

<a id="ws02"></a>
## WS02 · Cake Wallet integration sprint and compatibility

[W-R002 · Detailed compatibility assessment](08_CAKE_COMPATIBILITY.md) · [S03](https://github.com/neero03gds-a11y/UCSN-Coin/blob/b6e68cb66ef62dbb63b06c3322ae79bf60ee1105/docs/prototype/SPRINTS.en.md) lab trials are complete. S01 payment notices and the joint trials below remain open.

[Cake Wallet integration sprint](07_CAKE_INTEGRATION_SPRINT.md) · [Ten features](07_CAKE_INTEGRATION_SPRINT.md#scope) · [Joint trial with Coin](07_CAKE_INTEGRATION_SPRINT.md#coin)

[W08.1](01_IDEA_REGISTER.md#w08-1) · [W08.2](01_IDEA_REGISTER.md#w08-2) · [WQ05](06_QUESTIONS.md#wq05) · [WQ06](06_QUESTIONS.md#wq06)

Start with W-R001. Record the candidate revision, licensing conditions, dependencies and custom code needed. Assess addressing, signing and state queries first. If blocked, apply the same criteria to Stack Wallet, then Coin Wallet.

**Completion** — The report identifies reusable components and obstacles per platform. A documented compatibility trial and a separate decision support the final choice.

<a id="ws03"></a>
## WS03 · Wallet and key management

2026-12-16 · Verified two trial wallets across Windows x64 → iPhone 16 Pro simulator → Windows x64. [Results](11_PERSISTENT_TRIAL_WALLETS.md#windows-and-ios-recovery).

2026-12-16 · [Persistent local trial wallets verified](11_PERSISTENT_TRIAL_WALLETS.md) · Encrypted storage, switching, reopening, challenge signing and recovery into a second Linux profile verified.

2026-12-16 · [UCSN trial wallet](10_UCSN_TRIAL_WALLET.md) · Local switching between two accounts and selection of their fixture keys verified. Final address format and cross-device recovery remain open.

[W01](01_IDEA_REGISTER.md#w01) · [W02](01_IDEA_REGISTER.md#w02) · [WQ07](06_QUESTIONS.md#wq07) · [WQ08](06_QUESTIONS.md#wq08) · [W02.1](01_IDEA_REGISTER.md#w02-1) · [WQ26](06_QUESTIONS.md#wq26)

Design creation, import, backup, recovery and switching between owned wallets. Match the mapping of identity, addresses and keys to the Coin specification.

**Completion** — Recovery on a new device works with test keys. Switching wallets selects the correct addresses, data and signing key. Invalid backups produce a clear error.

**Voluntary exit** — Test zero and positive balances. A zero balance alone must not trigger exit, and a positive balance must not prevent it. After exit, use test keys to check access to remaining funds, an incoming credit, sending, exactly-once settlement of an in-progress payment and recovery on another device. [WS07](#ws07) checks the loss of participation rights and its stated reason.

<a id="ws04"></a>
## WS04 · UCSN connectivity and shared API

**ECO-R005 · 2026-12-24** – Use [Coin S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#eco-r005-records) identifiers to retrieve current participation, wallet history, a declaration, case, suspension, appeal, ballot revision, decision, retroactive credit, donation instruction or settlement receipt. Restore the view from the network on reinstall. If a query fails, show the last verified state and time, or explicitly mark the state unknown on first use.

[Joint trial with Coin](07_CAKE_INTEGRATION_SPRINT.md#coin) · Once the base version is ready, use two test wallets to check network state, signed sending, exactly-once credit and reconnection.

[W02](01_IDEA_REGISTER.md#w02) · [W03.12](01_IDEA_REGISTER.md#w03-12) · [W04.6](01_IDEA_REGISTER.md#w04-6) · [W05.3](01_IDEA_REGISTER.md#w05-3) · [W09](01_IDEA_REGISTER.md#w09) · [WQ09](06_QUESTIONS.md#wq09) · [WQ10](06_QUESTIONS.md#wq10) · [WQ24](06_QUESTIONS.md#wq24)

Specify network identification, system address checks, state queries, fee previews and reconnection. Label simulated responses and live node responses separately.

**Completion** — The client detects a wrong network, excludes the system address from payment destinations and reconciles pending operations on reconnect. Record the API version and test evidence.

<a id="ws05"></a>
## WS05 · Sending, receiving and payment requests

[W04.2](01_IDEA_REGISTER.md#w04-2) · [W04.3](01_IDEA_REGISTER.md#w04-3) · [W04.4](01_IDEA_REGISTER.md#w04-4) · [W04.5](01_IDEA_REGISTER.md#w04-5) · [W04.6](01_IDEA_REGISTER.md#w04-6) · [WQ11](06_QUESTIONS.md#wq11) · [WQ12](06_QUESTIONS.md#wq12) · [WQ13](06_QUESTIONS.md#wq13)

After address or QR entry show the amount, levy, any U fee, total debit and net credit. M01 transfers arrive without recipient action. Receive only initiates shared-levy requests when supported by the network.

**Completion** — A request alone reserves no funds. After certified reservation and initiation, payment completes exactly once. On reconnect, final credit takes precedence over a delayed notice. Document whether ECO-R004 is supported.

<a id="ws06"></a>
## WS06 · Public profile and community voting

**Community veto · [W05.5](01_IDEA_REGISTER.md#w05-5) · 2026-12-24** – Open the reason and verifiable event history from the algorithm’s alert. Separate the reasoned motion, the target’s response, voting and decision lookup. Preview the target declaration and case ID before signing. Card trust and data-verification votes do not count. Test rejection, adoption, resubmission and an unauthorised vote. Reopen a closed case from its receipt.

**Ballot test (negative / positive)** – Show both percentages and counts. Finalise 51/49 as exclusion, 49/51 and 50/50 without exclusion, and 0/0 without a rating. Reopening the same alert must reach the same case. Neither the alert nor an interim negative majority can activate a veto.

<a id="eco-r005-pairs"></a>
**Private address activity · [Coin S08](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#eco-r005-pairs)** – In the case view, show the observation window and both addresses with separate rows for the count and total paid from A to B and from B to A. Open the corresponding final entries from each count. Distinguish unknown classification and incomplete history from zero settlements. Keep local contact names on the device. Test the equal-volume examples at different cadences, duplicate receipts and a pending transfer reaching finality. Opening the case must not publish the entire contact network.

<a id="eco-r005-evidence"></a>
**Ledger evidence · [Coin S08](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#eco-r005-evidence)** – Before signing, show the allegation, target wallet, window, rule version and transactions verifiable from the receipt. Distinguish pending data, rejection with reason and a verified pattern. Explain beside “Verified pattern” that the community decides whether fraud occurred. The affected owner must see the same evidence when appealing. Resubmission must reopen the original record even after an accepted appeal. Test a genuine but unrelated transaction and two customers making legitimate payments to one shop.

**Public appeal · [W05.7](01_IDEA_REGISTER.md#w05-7)** – The suspended wallet can file a signed public ledger message bound to the case and retrieve it from its receipt. Following a substantive appeal, test keeping and revising a vote. Changing one of three negative votes in a 3–2 ballot yields two negative and three positive votes, still five in total.

2026-12-17 · The development wallet can submit signed profile messages and two independent kinds of vote to the S05 test network. The [feature list and test guide](13_COMMUNITY_PROFILE.md) covers eligibility, history and remaining release work.

[W03](01_IDEA_REGISTER.md#w03) · [W03.7](01_IDEA_REGISTER.md#w03-7) · [W03.8](01_IDEA_REGISTER.md#w03-8) · [W03.9](01_IDEA_REGISTER.md#w03-9) · [W03.10](01_IDEA_REGISTER.md#w03-10) · [W03.11](01_IDEA_REGISTER.md#w03-11) · [W03.12](01_IDEA_REGISTER.md#w03-12) · [W03.13](01_IDEA_REGISTER.md#w03-13) · [W03.14](01_IDEA_REGISTER.md#w03-14) · [W03.15](01_IDEA_REGISTER.md#w03-15) · [W03.16](01_IDEA_REGISTER.md#w03-16) · [W03.17](01_IDEA_REGISTER.md#w03-17) · [W03.18](01_IDEA_REGISTER.md#w03-18) · [W03.19](01_IDEA_REGISTER.md#w03-19) · [W03.20](01_IDEA_REGISTER.md#w03-20) · [W03.21](01_IDEA_REGISTER.md#w03-21) · [W03.22](01_IDEA_REGISTER.md#w03-22) · [W03.23](01_IDEA_REGISTER.md#w03-23) · [W03.24](01_IDEA_REGISTER.md#w03-24) · [W03.25](01_IDEA_REGISTER.md#w03-25) · [W03.26](01_IDEA_REGISTER.md#w03-26) · [W05.1](01_IDEA_REGISTER.md#w05-1) · [W06.1](01_IDEA_REGISTER.md#w06-1) · [WQ14](06_QUESTIONS.md#wq14) · [WQ15](06_QUESTIONS.md#wq15) · [WQ16](06_QUESTIONS.md#wq16) · [WQ25](06_QUESTIONS.md#wq25)

The publisher pays to publish the card edited under Profile. Entering an address reveals the Info request button. Opinion handles data accuracy and trust separately. Donations use ordinary transfers to addresses published by organizations.

**Card preview and approval** — For initial publication and updates, check that all completed public fields appear, there are no per-field switches and owners cannot edit their community ratings. Saving a draft, previewing and cancelling approval must send no profile message. Display the data cost before approval. After network acceptance, retrieve the card from another wallet and compare it with the preview.

**Completion** — Check retrieval with an offline recipient, missing profile and revised profile. Test both eligibility rules, counts, percentages, no votes and replacing a previous response. The owner cannot edit community results. Check that the previous version can be retrieved and identified. Revising an eligible card for the same activity must restart only data verification. Verify that Profile offers exactly the four approved statuses and that verifying data requires no special status.

**Individual and status change check** — Sending and incoming credits must work without a public profile. Switch a previously rated business to Individual. Check single selection in the editor and changes to the public card only on publication. After publication neither the card nor My Profile should show data verification, a trust index or vote counts. The Opinion button must remain absent even after a completed transfer and resync. Keep previous organizational votes. Returning to business status must start fresh data verification.

**Individual as voter** — After a completed donation transfer, an Individual may rate the aid organization’s reliability. The same transfer must not make the Individual eligible to receive ratings.

**Source checks** — Block publication without a source for each organizational status. Exempt Individuals. Test the official company record and own website separately and together. The sender must be able to open each link independently. Links alone must not trigger a verified badge. Publishing a replacement link must restart data verification and preserve trust.

**Document links** — Check that the editor accepts links without offering file attachments. Verify that the published profile message contains the card and URL but no file contents. Take the recipient wallet offline, retrieve the card and open the document from it. The card must remain readable when the external source is unavailable. After publishing a replacement link, verify the old URL on the historical card and the new URL on the current card.

**Profile withdrawal** — Publish a card and retrieve it with the sender’s wallet. Check that withdrawal submits a new owner-signed system message to the graph. After confirmed withdrawal, Info request must show “Public profile withdrawn” even when the recipient is offline, after resync or when an older response arrives late. The previous card must appear only in history. Neither a never-published profile nor a failed lookup should produce the withdrawal message.

Check retention of earlier trust ratings. Test sending, receiving a credit and settling a payment started before withdrawal, all with the same wallet address.

**Entirely new activity** — Test both owner choices at the same address. First update the current card. Then set a new activity and supply the details and sources required for the selected status again. Preserve trust in the first case. In the second, both tallies start at “No ratings”. Check that republication after withdrawal and resync never copy old votes to the new activity. Previous cards and ratings remain retrievable. Confirm that a data verification vote does not change the trust index and vice versa.

**Voting and withdrawal** — Test each assessment independently. Show 1/1 after the first vote in favor. Add one opposing vote and check for no verification majority or 50% trust, respectively. Withdrawing the opposing vote restores 1/1. Withdrawing the last vote shows 0 and “No ratings” without a percentage. A change to one tally must leave the other unchanged. Resync must not reinstate a withdrawn vote.

**Transfer-independent change** — Check that an owner can publish a new activity without a transfer. If the only completed transfer between the two wallets predates the change, an otherwise eligible voter can vote again. Count only the fresh vote. If no transfer has ever settled between the wallets, trust voting remains unavailable under [W03.13](01_IDEA_REGISTER.md#w03-13).

**Aid organization without a website** — Supply the required identifiers and link only to the organization’s official public registry entry. The card must be publishable. The sender must be able to open the entry, and eligible participants must be able to vote on data accuracy. The link alone must not grant a verified badge. After removing the sole source, the wallet must request a source before publishing the revision.

**Recommended address publication** — Test a business and an aid organization whose own website is the sole source and allows verification of the published details but omits the wallet address. Card publication and data verification voting must remain available. Repeat with the address on the website or another public channel the organization manages. Publishing the address must not automatically grant a verified badge.

**State card** — Check the official country name, acting institution’s name and official link separately. Require the institutional identifier if one exists. Otherwise an empty field must not block publication. Open the official page from the card. Test matching, different and missing UCSN addresses, plus an unavailable page. Only a matching address meets the address requirement. A match alone must not grant community verification.

**Organization identifiers** — Use distinct tax and registration numbers on both business and aid organization cards. Check labels and values in the editor and on the retrieved recipient card. Change each number separately and confirm the other value is unchanged. Publication must restart data verification and preserve trust. The wallet must ask Individuals for neither number.

**Publication requirements** — Test [all four cases](01_IDEA_REGISTER.md#w03-19) for both businesses and aid organizations. If the organization omits an identifier it holds, the wallet should flag that field and block publication. If the organization lacks the identifier, an empty field must not block publication. A verifiable public source remains required in all four cases. Determining why a field is empty remains open ([WQ14](06_QUESTIONS.md#wq14)).

<a id="ws07"></a>
## WS07 · Economic information and eligibility

[W04](01_IDEA_REGISTER.md#w04) · [W05](01_IDEA_REGISTER.md#w05) · [W05.1](01_IDEA_REGISTER.md#w05-1) · [WQ17](06_QUESTIONS.md#wq17) · [WQ18](06_QUESTIONS.md#wq18) · [W02.1](01_IDEA_REGISTER.md#w02-1) · [WQ26](06_QUESTIONS.md#wq26)

**Redistribution · 2026-12-24** – [W05.4](01_IDEA_REGISTER.md#w05-4) declaration, [W05.5](01_IDEA_REGISTER.md#w05-5) community veto and exclusion, [W05.6](01_IDEA_REGISTER.md#w05-6) donations. In Profile → Redistribution, preview, sign and publish the [ECO-R005 declaration](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/research/en/2026-12-23_voluntary_redistribution_donation.md#eco-r005-declaration). Show neutral, participating, suspended or excluded status separately from pending review, M03/M05 economic restrictions and donation validity.

Donations may remain off. A one-year instruction offers **25%, 50%, 75%, 100%**. Beneficiaries can be verified aid organisations or miners maintaining the network. The declaration and donation each require independent consent to publish a name. Open history from the [Coin S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#eco-r005-records) receipt after confirmation.

**Acceptance tests**

- A neutral wallet can pay without a declaration. Cancelling approval publishes nothing and does not activate participation.
- Test signing both without a name and with a separately approved name. The published content must match the preview. If the owner deselects the name option, omit any previously entered name from the public message.
- After disconnection, keep the approved request pending until publication is verified. Retrying or restoring must result in only one participation record.
- Suspicion alone must not trigger exclusion. Owners retain access to their funds after verified exclusion. Test expiry of the one-year donation independently of participation.
- Show “Suspended” on the first confirmed negative vote even with a positive majority. Show the start and amounts held by cycle in the private view. Verify reinstatement and exactly one retroactive settlement after acceptance using the [Coin S08](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#eco-r005-appeal) test.

<a id="wallet-coin-icon"></a>
**UCSN coin icon** · Approved 2026-12-16. When building the Wallet interface, use the [official copper-to-cyan coin artwork](../images/UCSN-Coin_rez-cian.png) wherever the UCSN-Coin icon appears. Scale this image proportionally for each icon size so the full circular rim and the left-to-right copper-to-cyan transition remain visible.

Use verified network data on the home screen and in the owner's Profile to show available and reserved funds, pending entries, reference turnover, eligibility and entitlements.

**Exit and re-entry** — Compare the participation state, eligibility and entitlements shown in Profile with verified network data before and after each change. A local toggle alone cannot establish eligibility. Indicate when the new state cannot yet be verified.

**Completion** — Available funds match verified state. Distinguish earned, paid and outstanding amounts, suspension reason and last update. Verify that balances, turnover, entitlements and eligibility appear only in the personal view. Check their absence from the public profile message, preview and retrieved card.

Completion includes reviewing the [eligibility inventory](#eligibility).

<a id="ws08"></a>
## WS08 · Automation and notifications

<a id="eco-r005-inbox"></a>
**Internal inbox · [W05.7](01_IDEA_REGISTER.md#w05-7)** – Notify the affected owner of case opening, suspension, publication of the appeal, decision and credit. Notify case voters of the appeal and the option to reconsider their vote. Keep encrypted recipient messages separate from the public ledger appeal. Show unread status and history by case. On reconnect, deliver missed events in order without duplicates. Reading a notice cannot change the outcome.

**One-year donations · [W05.6](01_IDEA_REGISTER.md#w05-6) · 2026-12-24** – Show allocated and retained amounts, start and expiry from [Coin S08](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#eco-r005-settlement) receipts. Test each beneficiary type at all four rates with and without a public name. Include mixed recipients, zero entitlement, both sides of expiry and offline settlement. On reconnect, fetch missing receipts only. The Wallet must not originate a second transfer.

[W01](01_IDEA_REGISTER.md#w01) · [W04.6](01_IDEA_REGISTER.md#w04-6) · [W07](01_IDEA_REGISTER.md#w07) · [W09](01_IDEA_REGISTER.md#w09) · [WQ19](06_QUESTIONS.md#wq19) · [WQ20](06_QUESTIONS.md#wq20)

Define notification events, owner-authorized schedules, cancellation boundaries and offline behavior. External provider integrations remain later research under POST-R001.

**Completion** — Delayed or repeated notices, offline recovery and fee changes cause no duplicate or unauthorized payment. List deferred features separately.

<a id="ws09"></a>
## WS09 · Security and platform checks

[W01](01_IDEA_REGISTER.md#w01) · [W02](01_IDEA_REGISTER.md#w02) · [W08.2](01_IDEA_REGISTER.md#w08-2) · [WQ21](06_QUESTIONS.md#wq21) · [WQ22](06_QUESTIONS.md#wq22)

Use separate records for iOS, Android, macOS, Windows and Linux. Cover builds, installation, local locking, backup, recovery, upgrades and network loss.

**Completion** — Each release candidate platform passes reproducible checks from a clean installation. Record versions, results and reasons for skipped, failed and successful cases. Resolve release blockers.

Completion includes reviewing the [eligibility inventory](#eligibility).

<a id="ws10"></a>
## WS10 · Testnet release

[W02](01_IDEA_REGISTER.md#w02) · [W04](01_IDEA_REGISTER.md#w04) · [W05](01_IDEA_REGISTER.md#w05) · [W08.2](01_IDEA_REGISTER.md#w08-2) · [WQ23](06_QUESTIONS.md#wq23)

Prepare installers for supported platforms, testnet configuration, release notes, known limitations, issue reporting and recovery instructions.

**Completion** — An external tester independently installs, syncs, receives test funds, makes a payment, backs up and restores. Release requires an available testnet, verified packages and a separate release decision.

Completion includes reviewing the [eligibility inventory](#eligibility).

<a id="eligibility"></a>
## Conditional eligibility · initial inventory

The [W05.2](01_IDEA_REGISTER.md#w05-2) overview will be available in the wallet. Extend this inventory during development. Binding initial rules to genesis remains a [proposal](01_IDEA_REGISTER.md#w05-3).

| Action | What should the user see? | Still open |
|---|---|---|
| Voluntary exit | Participation, voting and redistribution eligibility end. Access to funds, sending, receiving and recovery remain available. | [W02.1](01_IDEA_REGISTER.md#w02-1) · [WQ26](06_QUESTIONS.md#wq26) |
| Data verification | After 30 continuous days of economic inactivity, voting and revision pause until activity resumes. Active wallets can vote during M03 exclusion without a prior transfer between the parties. The target card must not have Individual status. | [W03.17](01_IDEA_REGISTER.md#w03-17) · [W03.14](01_IDEA_REGISTER.md#w03-14) · Network evidence ([WQ15](06_QUESTIONS.md#wq15)) |
| Trust vote | Individuals may also rate businesses, aid organizations or states after at least one completed transfer between the two wallets. Individuals cannot receive ratings. Transfers completed before a change of activity count. | [W03.25](01_IDEA_REGISTER.md#w03-25) · [W03.17](01_IDEA_REGISTER.md#w03-17) · Network evidence of completion |
| Vote revision and withdrawal | The latest accepted response counts per wallet pair and type until withdrawn. A voter can withdraw it at any time. Inactivity alone leaves previous votes valid. Count data verification votes only for the current card version. Trust votes carry over only for the same activity. | [W03.15](01_IDEA_REGISTER.md#w03-15) · [W03.25](01_IDEA_REGISTER.md#w03-25) · [W03.26](01_IDEA_REGISTER.md#w03-26) · [WQ25](06_QUESTIONS.md#wq25) |
| Community redistribution | M05 suspends eligibility after 30 continuous days of economic inactivity. Show any M03 exclusion separately. | Timing and status from the API |
| ECO-R005 · [W05.4](01_IDEA_REGISTER.md#w05-4)–[W05.7](01_IDEA_REGISTER.md#w05-7) | Track verified declaration, temporary suspension, appeal, community decision and one-year instruction independently. Name and donation are optional. | Voting rules, effect and anniversary under [S08](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#eco-r005-settlement). |
| Profile publication and updates | The publisher previews the card and approves the data cost. | [W05.1](01_IDEA_REGISTER.md#w05-1) · Fee preview and available funds |
| Shared-levy request | Network support and payer approval are separate conditions. | ECO-R004 and unavailable state |

**Before release.** In WS07 assign each condition a source and plain-language explanation. In WS09 check met, unmet and unverifiable conditions where applicable. In WS10 reconcile the list against all screens and current rules. Correct omissions and link the report to WQ22 and WQ23.

## Progress log

For each change update sprint status, affected WQ and next step in both languages. Record date, version, result, limitations and evidence link at completion. Track Coin discrepancies locally.

| Date | Sprint | Result | Next step |
|---|---|---|---|
| 2026-12-15 | WS01 | Independent plan, 24 questions and initial eligibility inventory created. | Resolve WQ01, WQ02 and WQ03, then define release scope under WQ04. |
| 2026-12-15 | WS01 | [WQ01](06_QUESTIONS.md#wq01) · [W03.14](01_IDEA_REGISTER.md#w03-14) · Activity rule accepted. Network proof and testing remain pending. | [WQ02](06_QUESTIONS.md#wq02) · Effect of profile changes on verification. |
| 2026-12-15 | WS01 | [WQ02](06_QUESTIONS.md#wq02) · [W03.15](01_IDEA_REGISTER.md#w03-15) · A revised card requires fresh data verification. Retain trust and the previous card. | [WQ03](06_QUESTIONS.md#wq03) · Statuses and fields. Remaining voting rules → [WQ25](06_QUESTIONS.md#wq25). |
| 2026-12-15 | WS01 | [WQ03](06_QUESTIONS.md#wq03) · [W03.16](01_IDEA_REGISTER.md#w03-16) · Four public statuses approved. | Multiple selection, fields and publication rules remain open. |
| 2026-12-15 | WS01 | [WQ03](06_QUESTIONS.md#wq03) · [W03.16](01_IDEA_REGISTER.md#w03-16) · A wallet can have only one public status at a time. | Next up are public fields for each status. |
| 2026-12-15 | WS01 | [WQ03](06_QUESTIONS.md#wq03) · [W03.17](01_IDEA_REGISTER.md#w03-17) · Individuals may remain anonymous. Community data verification does not apply to their cards. | Field list and publication conditions for other statuses remain open. |
| 2026-12-15 | WS01 | [WQ03](06_QUESTIONS.md#wq03) · [W03.17](01_IDEA_REGISTER.md#w03-17) · Individuals have no trust index and cannot receive trust votes. | Individual voting rights are unchanged. Check both directions in [WS06](#ws06). |
| 2026-12-15 | WS01 | [WQ03](06_QUESTIONS.md#wq03) · [W03.18](01_IDEA_REGISTER.md#w03-18) · The three organizational statuses require at least one verifiable public source. | [WS06](#ws06) covers source checks. Displaying the wallet address on the organization’s website remains open. |
| 2026-12-15 | WS01 | [WQ03](06_QUESTIONS.md#wq03) · [W03.19](01_IDEA_REGISTER.md#w03-19) · Request the tax number and registration number in two separate fields. | Publication requirements and public institution identifiers remain open. Check in [WS06](#ws06). |
| 2026-12-15 | WS01 | [WQ03](06_QUESTIONS.md#wq03) · [W03.19](01_IDEA_REGISTER.md#w03-19) · Businesses and aid organizations must provide their tax number and registration number if they hold both. If they have only one, only that number is required. | [WS06](#ws06) covers all four cases. Public institution identifiers are next. |
| 2026-12-15 | WS01 | [WQ03](06_QUESTIONS.md#wq03) · [W03.20](01_IDEA_REGISTER.md#w03-20) · Five State card requirements approved. The institutional identifier is mandatory if it exists. | Check address matching in [WS06](#ws06). Website rules for the other two organizational statuses remain open. |
| 2026-12-15 | WS01 | [WQ03](06_QUESTIONS.md#wq03) · [W03.21](01_IDEA_REGISTER.md#w03-21) · Businesses and aid organizations are strongly encouraged to display their UCSN wallet address on their website and other public channels they manage. | [WS06](#ws06) checks the recommendation separately from the State requirement. |
| 2026-12-15 | WS01 | [WQ03](06_QUESTIONS.md#wq03) · [W03.22](01_IDEA_REGISTER.md#w03-22) · An aid organization’s official, publicly verifiable registry entry is sufficient as its sole source. It does not need its own website. | [WS06](#ws06) checks publication with a single source. Document attachments are next. |
| 2026-12-15 | WS01 | [WQ03](06_QUESTIONS.md#wq03) · [W03.23](01_IDEA_REGISTER.md#w03-23) · The first release supports document links only. Files remain on external storage. | [WS06](#ws06) checks the profile message and opening links. Card withdrawal remains open. |
| 2026-12-15 | WS01 | [WQ03](06_QUESTIONS.md#wq03) · [W03.24](01_IDEA_REGISTER.md#w03-24) · Owners can withdraw their public profile at any time with a new signed system message. Previous cards and trust ratings are retained, and financial operations continue unchanged. | [WS06](#ws06) checks lookups and financial operations. Republication remains open. |
| 2026-12-15 | WS01 | [W03.25](01_IDEA_REGISTER.md#w03-25) · An entirely new line of activity starts fresh data verification and trust ratings. Previous ratings remain in history only. | [WQ03](06_QUESTIONS.md#wq03) · How to establish an activity change remains open. |
| 2026-12-15 | WS03 | [W02.1](01_IDEA_REGISTER.md#w02-1) · Owners voluntarily relinquish all community and economic participation rights. Balances may remain in the wallet. Owners retain control of the funds, can send and receive, and can restore the wallet with the correct recovery material. | [WQ26](06_QUESTIONS.md#wq26) · Re-entry rules remain open. |
| 2026-12-15 | WS07 | [WQ26](06_QUESTIONS.md#wq26) · The UCSN-Coin economic engine determines economic eligibility and entitlements. The wallet displays the network-confirmed result. | Check network confirmation and consistency of displayed data. |
| 2026-12-15 | WS06 | [W03.25](01_IDEA_REGISTER.md#w03-25) · Changing activity is independent of transfers. A transfer completed before the change still counts toward trust voting eligibility. | [WQ03](06_QUESTIONS.md#wq03) · How to establish a complete change of activity remains open. |
| 2026-12-15 | WS06 | [W03.25](01_IDEA_REGISTER.md#w03-25) · Owners set their own activity and provide the required details and sources again for each new activity. The community votes separately on data accuracy and trust. | [WQ03](06_QUESTIONS.md#wq03) · Decision on who declares a change of activity closed. |
| 2026-12-15 | WS01 | [WQ03](06_QUESTIONS.md#wq03) · [W05.1](01_IDEA_REGISTER.md#w05-1) · Before publication the owner previews the card and approves the data cost. Personal economic information stays off the card. Community ratings are read-only for the owner. | [WS06](#ws06) checks publication and [WS07](#ws07) checks separation of economic data. |
| 2026-12-15 | WS01 | [WQ25](06_QUESTIONS.md#wq25) · [W03.26](01_IDEA_REGISTER.md#w03-26) · Voting rules approved. | [WS06](#ws06) checks ties and withdrawal of the final vote. |
| 2026-12-15 | WS01 / WS02 | [W08.3](01_IDEA_REGISTER.md#w08-3) · [Cake Wallet integration sprint](07_CAKE_INTEGRATION_SPRINT.md) · Feature scope and integration sequence accepted. | [Joint trial with Coin](07_CAKE_INTEGRATION_SPRINT.md#coin) · Once the base version is ready, before external testing. |
| 2026-12-15 | WS02 | [W-R002 · Detailed compatibility assessment](08_CAKE_COMPATIBILITY.md) · Three revisions, 66 files and five targets. v6.6.1 is proposed for the first trial. | [WQ05](06_QUESTIONS.md#wq05) · Build and code measurements. [WQ06](06_QUESTIONS.md#wq06) · Exact amounts, signing and Coin confirmation. |
| 2026-12-15 | WS02 | [W08.4](01_IDEA_REGISTER.md#w08-4) · [First local payment trial](09_LOCAL_PAYMENT_TRIAL.md) · The two balances and commission match the Coin reference. | Full build, signing and network reconciliation pending. |
| 2026-12-15 | WS02 | [Linux x64 checks](09_LOCAL_PAYMENT_TRIAL.md#linux) · [Cake Wallet 6.6.1](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49638657002) · Both the original release and UCSN debug builds compiled. The standalone window check passed. | Next, open the embedded screen from Cake settings and repeat the local transfer. |
| 2026-12-15 UTC | WS02 | [Cake 6.6.1 settings](09_LOCAL_PAYMENT_TRIAL.md#linux) · Hidden and enabled menu checks and the [native Linux trial](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49666167910) passed. The test entered settings directly with a fixture wallet. | Check the full path from the test wallet dashboard next. Key management and the joint Coin trial remain open. |
| 2026-12-16 | WS02 | [First launch with a new Cake wallet](09_LOCAL_PAYMENT_TRIAL.md#onboarding) · [Successful run](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49690835956) · Both wallets completed two word challenges, reached the local transfer from the dashboard and returned. | Recovery, UCSN addressing and signing, and the joint network trial remain open. |
| 2026-12-16 | WS02 / WS03 | [UCSN trial wallet](10_UCSN_TRIAL_WALLET.md) · 18 local payments, three replicas, replay and return checks. | WQ06, WQ07 and WQ10 remain open. |

Reviewed sources · [Wallet main 2b97ee2](https://github.com/neero03gds-a11y/UCSN-Wallet/tree/2b97ee2e92c40999b9023e99c6c81c0efc01354d) · [Coin main c9ba66f](https://github.com/neero03gds-a11y/UCSN-Coin/tree/c9ba66fada6bc00f6749adb5a85beadf3e6bcd69) · [Coin prototype 99b02eb](https://github.com/neero03gds-a11y/UCSN-Coin/tree/99b02eb4355eb6dcc973cef4c49af327d3d0c0f7)
