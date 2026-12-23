# UCSN-Wallet – ideas and requirements register

[Wallet sprints](05_SPRINTS.md) · [Wallet questions](06_QUESTIONS.md) · [Coin ↔ Wallet](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/docs/en/10_WALLET_INTEGRATION.md) · [Coin sprints](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md) · [Coin questions](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md) · [Change tracking](03_DEVELOPMENT_POLICY.md#sync)

**15 December 2026.** The current design follows [W03.5](#w03-5) and [W03.7](#w03-7) for separate data verification and trust votes, [W04.3](#w04-3) for Receive and [W08.2](#w08-2) for the primary candidate. [W06.1](#w06-1) excludes a separate network-native aid directory; the address-based contact card and ordinary transfer suffice. Under [W03.9](#w03-9), the contact card is displayed only after the Info request button initiates a direct request to the recipient. [W03.10](#w03-10) excludes owner editing of the community index and proposes researching profile changes as graph transaction messages. [W03.11](#w03-11) accepts publishing actual public profiles in graph state at the publisher's data cost, allowing lookups while recipients are offline. [W03.12](#w03-12) defines a genesis-bound reserved logical system-message address as a design principle. Earlier alternatives remain for history. [W04.4](#w04-4) defines display and measurement. [ECO-R004](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/research/en/2026-12-05_joint_levy.md) and the [supplementary fee formula](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q39) remain open.

2026-12-14 · updated: 2026-12-15 · W-IDEAS-001 · living design register, not a protocol specification.

Labels: BASELINE = approved UCSN-Coin principle; IDEA = research proposal; OPEN = no final decision; REJECTED = not to be redesigned; DEFERRED = later research.

<a id="w01"></a>
## W01 – Autonomy and ownership
- BASELINE: exclusive owner control; external parties cannot spend on behalf of the owner without owner authorization.
- BASELINE: owner-initiated automation is permitted; no dependency on general-purpose smart contracts.
- REJECTED: wallet capacity cap, minimum balance requirement, holding fees and asset confiscation for inactivity (G01/M05).
- IDEA (2026-12-14): a single common wallet technology; separate revocable local settings and roles. The common wallet principle was confirmed by decision W03.1.

<a id="w02"></a>
## W02 – Wallet identity and keys
**2026-12-22 · Requirement for new wallets.** Personal details are required before issuing a valid UCSN identifier. At first registration the user chooses which supported provider and account to link for quick sign-in.

- Activation must stop if name, date of birth or residential address is missing. Completing the form alone does not verify its contents.
- The registrar must recognize the same verified person across providers. Only one active economic entitlement may be issued per person, including concurrent requests.
- On a new device or wallet the user returns to the existing registration using the same account at the originally linked provider. A different account or matching email address alone cannot establish entitlement or authorize relinking.
- Quick sign-in grants access to registration. Transfers still require wallet-key approval. Personal details and the persistent identity identifier must stay out of payment QRs and the public ledger.
- The current prototype's local wallet creation flow does not implement activation. Selecting an identity verifier, recovering a lost quick sign-in account and migrating existing wallets remain open.
- OPEN: consensus-verifiable creation, wallet identity/address relationship, multiple addresses, recovery, address privacy, signature scheme.
- IDEA: HD keys, encrypted local storage, backups, local biometric/PIN protection, QR addressing and address book; standards and compatibility to be assessed.

<a id="w02-1"></a>
### W02.1 – Wallet deactivation and voluntary exit
2026-12-15 · ACCEPTED · Project owner decision · [WQ26](06_QUESTIONS.md#wq26)

**Deactivation is a voluntary exit from the system. The owner gives up all participation rights. Emptying the wallet is optional and a positive balance does not prevent exit.**

- The owner initiates exit. A zero balance alone does not trigger exit. The owner retains control of funds left in the wallet.
- **Basic wallet functions remain available.** The private key still allows the owner to sign transfers and spend the balance. The address can receive transfers. The owner can restore the wallet on another device with the correct recovery material.
- The owner relinquishes redistribution eligibility and all community participation rights, including data verification and trust voting. The [eligibility overview](#w05-2) should identify voluntary exit as the reason.
- [Public profile withdrawal](#w03-24), local locking and [M05 economic inactivity](#w03-14) are separate events. None constitutes an owner’s decision to exit.
- [Irrevocably initiated payments](#w04-6) must still settle. Show reserved funds separately from the spendable balance.

**Community participation.** The UCSN-Coin economic engine determines economic eligibility and entitlements. The wallet displays the network-confirmed result. The wallet communicates the owner’s participation choice. The engine’s rules also apply on re-entry, including the treatment of previously earned but unpaid entitlements. The wallet sets no waiting period of its own and does not recalculate eligibility. [WQ26](06_QUESTIONS.md#wq26) tracks network confirmation of participation changes.

**2026-12-17 · Accepted.** Finalized voluntary exit suspends casting or changing data and trust votes. Previously cast votes continue to count under the card version and activity rules that applied to them. Votes can still be explicitly withdrawn. An outgoing payment does not cancel an exit. To vote again, the owner needs a network-confirmed re-entry and the applicable voting eligibility.

**2026-12-17 · Accepted.** After a voluntary exit is finalized, new transfers from that wallet incur 0% community commission. The sender still pays the operating fee and the recipient receives the full intended amount. The recipient’s participation status does not affect the sender’s fee. Once re-entry is finalized the active sender rules apply to new transfers. An irrevocably initiated payment settles on its originally approved terms.

<a id="w03"></a>
## W03 – Wallet statuses
- BASELINE: equal fundamental economic rights; roles do not confer privilege.
- [W03.16](#w03-16) defines the four public contact card statuses.
- IDEA: display donations as an activity with no separate economic entitlement.
- OPEN: how to set, change and withdraw a status, verification evidence and boundary between public and local data.
- BASELINE: voluntary state participation without mandatory GDP-proportional contribution (G15).

<a id="w03-1"></a>
### W03.1 – Common wallet, public status and community verification
2026-12-15 · ACCEPTED (wallet design direction, not a final protocol rule) · Source: project owner's decision during wallet idea collection.

- All participants can use the same common wallet; no separate wallet types are to be built for individuals, businesses, organizations, states or other participants.
- The owner's selected status is externally visible, together with the public data associated with the wallet.
- In the first release the card links to company and organization documents ([W03.23](#w03-23)). See [W03.18](#w03-18) for the source requirement.
- Community verification is indicated by a separate, externally visible marker. A selected status alone is not equivalent to community verification. Individual cards are exempt ([W03.17](#w03-17)).
- [W03.16](#w03-16) defines the status list. New wallet registration follows [W02](#w02). Status alone does not grant economic entitlements.
- OPEN: storage format for fields and links, publication and update rules, and the community verification process, evidence and revocability.
- IDEA: separate the public wallet profile from private keys, local data and network financial entitlements; distinguish verification states (e.g. self-declared and community-verified).

<a id="w03-2"></a>
### W03.2 – Recipient contact card and community trust status
2026-12-15 · PROPOSED → ACCEPTED (project owner approval, 2026-12-15; wallet design direction, not a final protocol rule) · Source: project owner's idea for a recipient contact card on address entry and community trust.

- After entering (or pasting) a recipient address and before transaction approval, the sender may request the associated public wallet profile as a contact card using the Info request button (W03.9).
- The card should show the recipient's selected status, published identifying information, links to public documents and sources, and community verification status.
- The sender should be able to open the linked sources and independently check the published information; displaying a source alone does not constitute verification.
- The verification marker should be able to show how many distinct community participants have verified the profile; it should also indicate if the community has withdrawn its trust. Community trust status is not a self-declaration by the owner.
- IDEA: distinguish active verification, not yet verified, community trust withdrawn, and unavailable/stale status on the card; withdrawal of trust alone does not restrict owner control. An address without a profile remains usable.
- OPEN: address-to-profile resolution and verifiable binding, data freshness, verifier eligibility and uniqueness, counting active and withdrawn attestations, conditions for granting and withdrawing collective trust, and querying authoritative network state. The trust marker is not a payment guarantee.

<a id="w03-3"></a>
### W03.3 – Community verification by voting majority
> Clarified by decision W03.5: verification of published data and assessment of reliability are separate. Historical text is retained.

2026-12-15 · ACCEPTED (wallet design direction, not a final protocol rule) · Source: project owner's approval of the W03.2 concept and the voting-majority principle.

- Data verification uses a majority of valid votes. Trust is a separate percentage rating ([W03.7](#w03-7), [W03.26](#w03-26)).
- IDEA (simplest interpretation of the majority principle): compare valid supporting and opposing votes. A supporting majority points towards verification; an opposing majority points towards withdrawal of trust. With no votes there is no established majority; a tie provides no majority.
- IDEA: the W03.2 contact card should show supporting and opposing vote counts, the resulting community status and, optionally, the share of supporting votes.
- [W03.26](#w03-26) clarifies the original majority rule. A single valid vote counts. Vote lifetime and how to label an opposing majority on a never-verified card remain open.
- Verification status is informational; the common wallet and owner control principles of W03.1–W03.2 remain unchanged.

<a id="w03-4"></a>
### W03.4 – Community trust index
> Partially SUPERSEDED by W03.5: replacing the verification marker is rejected; the separate trust index and open formula proposal remain. Historical text is retained.

2026-12-15 · PROPOSED (alternative wallet design direction) · Source: project owner's suggestion that a trust index alone may suffice instead of a community verification classification.

- On the W03.2 recipient card, a continuously changing numeric trust index could express the community's opinion instead of binary verification and withdrawal-of-trust labels. The owner's chosen status and public sources remain visible.
- IDEA (simple unweighted metric): let P be the number of valid supporting votes and N the number of valid opposing votes. Then I = 100 × P / (P + N), provided P + N > 0. A value of 50 indicates equal support and opposition; with no votes, the index is unrated, not zero.
- IDEA: display the total number of votes beside the index, with P and N in the details. Distinguish the absence of votes from unavailable or stale data. The metric represents voters' opinions, not independent identity proof or a payment guarantee.
- OPEN: final index formula, scale, vote weighting and treatment over time, and whether the W03.1–W03.3 verification marker should disappear entirely or remain as separate evidence. The relationship between the W03.3 majority principle and the W03.4 index is not yet finalized.
- The trust index is informational; it does not confer special economic entitlements or restrict owner control.

<a id="w03-5"></a>
### W03.5 – Separation of data verification and trust index
2026-12-15 · ACCEPTED (wallet design direction, not a final protocol rule) · Source: project owner's clarification of the distinct meanings of the two concepts.

- **Community data verification:** attests that published profile data have been checked and match verifiable sources. The verification marker concerns the data, not the organization's reliability.
- **Community trust index:** reflects the community's assessment of the organization's reliability. It is not evidence that published data match the sources, nor a payment guarantee.
- The W03.2 recipient card displays the two independently, alongside the chosen status and accessible public sources. Verified data may be accompanied by a high or low trust index, or an unrated status.
- The W03.3 voting-majority principle remains an accepted design direction for data verification decisions; calculation of the trust index is separate. See [W03.7](#w03-7) and [W03.26](#w03-26) for tally rules.
- IDEA: display the number of data verifiers and the number of trust ratings separately; allow re-evaluation of the validity of prior verification for modified published data.
- OPEN: criteria for verifiable sources and matches, verification scope and freshness, verifiable binding to the wallet address, eligibility/review rules for verification and trust votes, and trust-index formula and scale.
- The common wallet and owner control apply. New wallet registration follows [W02](#w02). The W03.4 alternative of replacing the verification marker is SUPERSEDED by this decision; the numeric trust index idea remains.

<a id="w03-6"></a>
### W03.6 – Simple recipient contact card presentation
2026-12-15 · ACCEPTED (interface design direction, not a finished application interface) · Source: project owner's approval of the illustrative W03.5 card.

- Show the published name and selected status at the top of the card when available. Only cards eligible for data verification display its marker and vote count ([W03.17](#w03-17)).
- Separately display the community trust index as a number and a simple visual bar, together with the trust rating count.
- Public sources and documents can be opened using the links on the card.
- The example name and figures (Minta Kft., 24 verifiers, 91.4/100, 140 ratings) are illustrations, not actual data, requirements or a final index scale. The data structure, presentation details, index formula and state-handling rules remain open.

<a id="w03-7"></a>
### W03.7 – Simple percentage-based vote ratios
2026-12-15 · ACCEPTED (wallet design calculation principle, not a final protocol rule) · Source: project owner's decision in favor of simple percentage-based vote totals.

- Data verification and trust votes are tallied separately as two distinct assessment processes, using simple vote counts without additional vote weighting in the percentage metric.
- Each response's share is 100 × valid votes for that response / total valid votes in that assessment. With zero votes, there is no rating rather than 0%.
- For data verification, display the share and count of votes confirming or rejecting the data match; the W03.3 majority principle informs verification status under [W03.26](#w03-26).
- The trust index is the percentage of votes supporting the organization's reliability. The simple W03.4 formula is accepted in this respect. The card also shows the total number of votes; details show how many people voted for each response.
- Example (illustrative): data verification, 24/25 = 96% confirming a match; trust assessment, 128/140 = 91.43% rating the organization reliable. The two percentages are not combined.
- OPEN: proof of W03.13 eligibility, vote lifetime, network proof of withdrawal, exact data-verification state transitions and network implementation. No complex scoring is planned for the simple percentage tally.

<a id="w03-8"></a>
### W03.8 – Opinion button on recipient contact card
2026-12-15 · ACCEPTED (interface design direction, not a finished application feature) · Source: project owner's decision enabling the sender to verify and vote from the contact card.

- The Opinion button on Entrepreneur/company, Aid organization and State cards lets the sender vote separately on data accuracy and the recipient’s reliability. Individual cards omit the Opinion button ([W03.17](#w03-17)).
- Under W03.5–W03.7, data verification and trust rating are separate decisions and votes; neither automatically implies the other.
- IDEA (simple interface example): data verification options “Data match” / “Data do not match”; trust rating options “Reliable” / “Not reliable”. The sender can open the published sources needed for checking. One assessment may be submitted independently; the other is not mandatory.
- IDEA: following explicit confirmation, display the sender's submitted opinion and, after network acceptance, the updated tally. Sending funds and expressing an opinion are separate operations.
- OPEN: verification of W03.13 eligibility, timing, network proof of withdrawal, verification evidence, signing and network recording. The button placement does not determine eligibility rules.

<a id="w03-9"></a>
### W03.9 – Direct on-demand contact-card request
> Offline availability refined by W03.11: published profiles can also be retrieved from graph state.
2026-12-15 · ACCEPTED (design direction, not a finished protocol) · Source: project owner's decision.

- After a valid address is entered or pasted, display an “Info request” button; entering the address alone must not trigger a data request. This refines the W03.2, W03.6 and W06.1 display flow.
- When pressed, the sender wallet requests the voluntarily published contact-card data directly from the recipient wallet using the existing UCSN messaging infrastructure. Direct logical addressing may use network relays and need not imply a direct device-to-device connection.
- PROPOSED: an available recipient wallet automatically replies with its public profile. The reply-to-address binding must be verifiable; separate network-verifiable evidence is required for data-verification and trust tallies, rather than relying on the recipient's assertions.
- A request is not a payment and creates no separate browsable profile directory. If no reply arrives, display unavailability; this alone must not restrict ordinary M01 transfers.
- OPEN: offline recipient behavior and later replies, message format, address-bound signature/revision, verifiable voting state, possible storage or cache, expiry, resource and fee costs. Previously suggested public-profile replication is not an accepted baseline requirement. Test actual message traffic and the impact on financial progress (Q61–62, Q66).

<a id="w03-10"></a>
### W03.10 – Owner cannot edit community index; profile changes as transaction messages
> W03.11 accepts graph publication as a design direction; the hash-only alternative alone does not meet offline availability.
2026-12-15 · ACCEPTED (no owner editing of the index); PROPOSED (recording profile changes in the graph) · Source: project owner's decision and suggestion.

- A public-profile owner cannot overwrite their own community trust index or community data-verification tally. These are states calculated from separate network-accepted valid votes using the W03.7 counts; a value asserted in a recipient wallet reply is not evidence. See [W03.13](#w03-13) for eligibility.
- PROPOSED: an owner-initiated profile change may enter the certified graph/state register as a separate type of signed transaction-like data message, not necessarily a payment. Changing the selected status or public data does not confer authority to change community votes.
- Compare a minimal full profile-change payload with a smaller address/wallet-ID-bound revision + profile hash + signature. The new message may refer to the prior accepted revision, allowing the W03.9 direct contact-card request to check that the returned profile matches and is current. A profile hash alone cannot supply the profile when the recipient is offline.
- Open: representation in both researched block architectures (R2-P9 / DAG2), data fields, state-update ordering, network handling of updates and [withdrawal](#w03-24), applicability of verification votes to changed data while keeping trust separate, message size, storage/communication load and fees (Q52, Q62, Q66). This proposal does not introduce a separate browsable directory or select the final graph architecture.

<a id="w03-11"></a>
### W03.11 – Public profile published in graph, publisher pays data cost
2026-12-15 · ACCEPTED (design requirement, not a finished protocol) · Source: project owner's decision.

- An organization submits its intended public profile from its own wallet as a transaction-like data message into the certified graph state register. The publisher bears the data cost of publication and later profile-data updates. Public profiles remain voluntary, with the common wallet and ordinary transfers unchanged.
- The graph must store the retrievable public card content. A profile hash alone is insufficient. The card must be bound to the wallet address or wallet ID, signed by the owner and verifiable as the latest accepted revision. The first release uses external document links under [W03.23](#w03-23).
- The Info request button remains manually initiated (W03.9). The current published profile must also be retrievable from nodes serving certified graph state when the recipient wallet is offline. Direct recipient replies remain possible; the ordering of graph lookup versus direct requests is open. If no public data is available, show a clear status. This refines the offline case in W03.9 and W06.1.
- The two community tallies are independent of owner-controlled profile data (W03.10); both must be displayed with verifiable evidence of network-accepted votes. No separate browsable aid directory (W06.1).
- Measure profile-message data costs on the testnet: actual encoded size, transmission, verification, durable storage, updates and offline lookup. Open as of 2026-12-15: fee formula and accounting, mining-cost alignment, treatment of query costs, data storage and recovery, address/revision proof, data contents and size cap, proof of [withdrawal](#w03-24) and retrieval of old revisions, R2-P9/DAG2 mapping (Q39, Q62, Q66). The W03.10 hash-only alternative cannot meet the accepted offline feature on its own; hashes may still be used as evidence. Specifying publication costs does not change M01 or the 33/67 split.

**2026-12-17 · Accepted.** On publication and each profile update the owner pays for the encoded size of the signed message at the current network data rate. The owner sees and approves the exact charge before signing. A changed quote requires fresh approval. Voting, withdrawing a vote or card, and looking up current or historical cards are free. The charge enters the protocol operating fee settlement. Calibrating a production unit price requires measurements.

<a id="w03-12"></a>
### W03.12 – Genesis-bound reserved system message address
2026-12-15 · ACCEPTED (design principle; protocol implementation and testing remain open) · Source: project owner's approval.

- A permanent logical system address bound to network genesis is the common destination for protocol-managed system messages. On joining the network, every participating unit (node, wallet, miner and other protocol participant) must know this address and bind it to its own network. IDEA: derive it deterministically from the verified genesis/network ID or obtain a verified fixed address from authenticated network configuration; an arbitrary neighbor's assertion alone is insufficient. It is not a financial wallet address, has no spendable balance, owner or private key, and cannot be accepted as a payment recipient.
- W03.11 profile publication and updates, [profile withdrawal](#w03-24), community data-verification and trust votes, and other separately defined future system-message types may use it. The message includes the logical destination, type, source, subject wallet ID, ID/revision or ordering data, signed payload and applicable fee data. Eligibility and independence of community ratings remain unchanged (W03.7, W03.10).
- The system address is not a physical network endpoint. Evaluate reusing existing destination/type-based routing, certified admission and state handling so authorized network nodes process the messages in a decentralized manner and update graph state associated with the subject wallet. Genesis itself remains unchanged. No central recipient wallet, new coordinator or fee transferred to the system address; W03.11 data costs are handled through protocol fee accounting.
- The system address does not replace ordinary payment addresses, W03.9 targeted profile requests, W04 payment-request addressing or the financial state machine.
- OPEN: choice of a reserved address encoded in genesis versus a distinct system address derived deterministically from the network ID/genesis hash (without a self-referential hash); address format, variant and test/mainnet separation, message types and versions, routing, accepting nodes, authentication, ordering, exactly-once processing, storage and fee rules. Test valid system messages, rejection of wrong-network, unknown-type, invalid-signature, duplicate-effect and payment-to-system-address cases, and unchanged ordinary financial progress (Q20, Q21, Q61, Q62, Q66; S05/S10). The [genesis system address](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/GENESIS_SYSTEM_ADDRESS.md) works in all three lab variants. Production parameters remain open.

<a id="w03-13"></a>
### W03.13 – Who can vote on a contact card?
2026-12-15 · ACCEPTED · Project owner decision on eligibility under [Q52](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q52).

- **Data verification.** The owner of any active wallet may vote on whether another wallet’s public data match the sources. No prior transfer between the two wallets is required. The target card is subject to the exception in [W03.17](#w03-17).
- **Trust index.** At least one transfer between the voting and rated wallets must already have completed. A request, hold or pending transfer alone is insufficient. A completed transfer never enables a trust vote about an Individual ([W03.17](#w03-17)).
- **Revision.** A voting wallet may have one valid vote of each type per rated wallet. A newly accepted response replaces the previous one of the same type. Additional transfers carry no extra voting weight. The [two percentage tallies](#w03-7) remain independent.
- **Implementation.** The [lab](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/GENESIS_SYSTEM_ADDRESS.md) already stores votes by type, rated wallet and voting wallet. Sequence numbers retain the latest accepted response. Checks for activity and completed transfers are pending.
- [W03.14](#w03-14) defines the activity rule. [W03.15](#w03-15) covers profile updates. [W03.26](#w03-26) covers withdrawal, participation and ties.

<a id="w03-14"></a>
### W03.14 – How activity affects voting
2026-12-15 · ACCEPTED · Project owner decision · [WQ01](06_QUESTIONS.md#wq01)

- **Data verification.** Apply M05 to the activity requirement in [W03.13](#w03-13). After 30 continuous days without owner-initiated economic activity, the wallet loses the ability to cast or revise data verification votes until activity resumes. An automatic community credit alone does not count as owner activity.
- **Existing votes.** Inactivity alone leaves previously accepted votes valid and included in the tallies. Data verification votes apply only to the version reviewed ([W03.15](#w03-15)).
- **Reactivation.** Data verification rights return automatically when the network confirms renewed economic activity by the owner. An M03 time-based economic exclusion restricts neither type of vote. This automatic restoration concerns M05 inactivity. After [voluntary exit](#w02-1) the wallet uses the network-confirmed participation state.
- **Trust votes.** At least one completed transfer between the voting and rated wallets is still required. The 30-day condition applies only to data verification.
- **Implementation.** The [eligibility overview](#w05-2) should distinguish voting rights from redistribution eligibility. [WQ15](06_QUESTIONS.md#wq15) tracks network evidence of owner activity, verification of the time boundary and proof of a completed transfer. The wallet shows unknown status separately.

<a id="w03-15"></a>
### W03.15 – What happens when a contact card changes?
2026-12-15 · ACCEPTED · Project owner decision · [WQ02](06_QUESTIONS.md#wq02)

- **Data verification.** When the owner publishes a revised card, prior verification no longer applies. Fresh verification applies only to eligible cards ([W03.17](#w03-17)). Only votes cast on the new version count. Until the first vote, the wallet shows “No ratings” as specified in [W03.7](#w03-7). Saving a local draft leaves the published card unchanged.
- **Trust index.** Updating the card for the same activity leaves trust counts and percentages unchanged. For an entirely new activity, see [W03.25](#w03-25).
- **History.** The previous public card must remain retrievable from the graph. The wallet must clearly label a historical version when the user views it.

[WQ14](06_QUESTIONS.md#wq14) tracks proof that a vote refers to a particular version and retrieval of previous versions. [WQ16](06_QUESTIONS.md#wq16) covers the planned checks.

<a id="w03-16"></a>
### W03.16 – Public contact card statuses
2026-12-15 · ACCEPTED · Project owner decision · [WQ03](06_QUESTIONS.md#wq03)

In the first release, [My Profile](#w05-1) will offer four public contact card options.

- Individual
- Entrepreneur/company
- Aid organization
- State

“Entrepreneur/company” is a single option. The list excludes “Miner” and “Validator”. Community members can verify card data without a special verifier status. [W03.13](#w03-13) and [W03.14](#w03-14) continue to govern voting eligibility.

**A wallet can have only one public status at a time.** [My Profile](#w05-1) allows a single selection from the four options. Choosing a different status replaces the previous selection in the draft. The new status replaces the old one on the public card when the owner publishes the change.

Under [W03.15](#w03-15), the new card requires fresh data verification unless its status is Individual ([W03.17](#w03-17)). Previous trust votes are retained, but Individuals have no trust index. The previous status remains visible on the historical card.

[W03.18](#w03-18) covers sources, [W03.19](#w03-19) covers business and aid organization identifiers, and [W03.20](#w03-20) defines the State card requirements. [W05.1](#w05-1) defines visibility and editing. Additional fields remain open ([WQ03](06_QUESTIONS.md#wq03)).

<a id="w03-17"></a>
### W03.17 – Individual contact cards and anonymity
2026-12-15 · ACCEPTED · Project owner decision · [WQ03](06_QUESTIONS.md#wq03)

- **Public profiles are optional.** Individuals can send and receive transfers without a name, nickname, bio, website or public card. If no card is published, the wallet shows the entered address. It never publishes locally stored personal data automatically.
- **No community data verification.** The Individual card has no data verification marker, verification count or verification vote, even when the owner shares information voluntarily. The wallet does not label the individual as awaiting verification.
- **No personal trust index.** The trust index measures the reliability of businesses, aid organizations and states. No one can cast or revise trust votes about an Individual. Neither the recipient card nor My Profile shows a personal score, percentage, vote count or “No ratings” label. The card omits the Opinion button.
- **Individuals as voters.** Individuals can vote on recipients with any of the other three statuses under [W03.13](#w03-13) and [W03.14](#w03-14). For example, they can rate an aid organization’s reliability once their donation transfer has completed.
- **Status changes.** Switching to Individual removes both assessments from the new card. Under [W03.15](#w03-15), existing votes about the organization are retained without becoming personal ratings. Switching to any of the other three statuses starts fresh data verification for the new card.
- **Limits of anonymity.** Owners need not disclose their identity. Wallet addresses and transfers may still be linkable. Previous public cards remain retrievable from the graph, so changing status cannot anonymize information already published.

**Public contact card fields** · The [source requirement](#w03-18), [identifier rules](#w03-19) and [State card fields](#w03-20) are approved. For other statuses the last column lists proposals ([WQ03](06_QUESTIONS.md#wq03)).

| Status | Identifiers required if held | Additional information |
|---|---|---|
| Individual | Neither | Name or nickname, bio, website. All may be omitted. |
| Entrepreneur/company | Tax number, registration number | Business name, registered office, website, company information |
| Aid organization | Tax number, registration number | Organization name, registered office, activities, optional website (see [W03.22](#w03-22)) |
| State | Institutional identifier if one exists | Required fields include the official country name, acting institution’s name, official website and UCSN wallet address published there ([W03.20](#w03-20)). |

<a id="w03-18"></a>
### W03.18 – Verifiable sources for organizational cards
2026-12-15 · ACCEPTED · Project owner decision · [WQ03](06_QUESTIONS.md#wq03)

Publishing an **Entrepreneur/company**, **Aid organization** or **State** card requires at least one verifiable public source. [Individuals](#w03-17) can still use the wallet without a public profile or source.

- **Official company information page.** Link to the public entry for the specific business so the sender can compare it with the card.
- **Own website.** The organization can supply a public page where the sender can check the details on the card.

Owners may supply both links in [My Profile](#w05-1). After [Info request](#w03-9), the sender can open each source separately. Providing a link alone does not establish that the data match. The community votes on that question. Publishing a change to a source link follows [W03.15](#w03-15).

State cards require the official page specified in [W03.20](#w03-20). For business and aid organization channels, see the recommendation in [W03.21](#w03-21). An aid organization can use its official registry entry as its sole source ([W03.22](#w03-22)).

<a id="w03-19"></a>
### W03.19 – Tax number and registration number
2026-12-15 · ACCEPTED · Project owner decision · [WQ03](06_QUESTIONS.md#wq03)

[My Profile](#w05-1) provides separate **tax number** and **registration number** fields. The publication rule applies independently to each field. **Businesses and aid organizations must provide each of the two identifiers they hold.** Individuals are asked for neither number.

| Identifiers held | Identifiers required for publication |
|---|---|
| Both | Tax number and registration number |
| Tax number only | Tax number |
| Registration number only | Registration number |
| Neither | Neither. A [public source](#w03-18) is still required. |

Show each published identifier under its own label on the recipient card so the sender can check it against [public sources](#w03-18). Supplying the numbers does not replace the required source or establish community verification. For the same activity, publishing a change to either identifier restarts data verification and preserves the trust index under [W03.15](#w03-15).

State cards follow the institutional identifier rule in [W03.20](#w03-20).

<a id="w03-20"></a>
### W03.20 – Required information for State cards
2026-12-15 · ACCEPTED · Project owner decision · [WQ03](06_QUESTIONS.md#wq03)

| Field | Publication requirement |
|---|---|
| Country | Provide the official country name. |
| Acting public institution | Provide the institution’s name separately from the country name. |
| Official website | Link to the official government or institutional page. |
| UCSN wallet address | The linked official page must display the full UCSN wallet address associated with the card. |
| Institutional identifier | Provide the identifier if the acting institution has one. |

The sender can open the official page from the card and compare its published address with the address entered in the wallet. A missing or different address fails the requirement. If the page is unavailable, the match cannot be checked. A match alone does not grant a verified badge. Community data verification and trust remain separate assessments.

For State cards, the official page is the required source under [W03.18](#w03-18). Changes to published details follow [W03.15](#w03-15).

<a id="w03-21"></a>
### W03.21 – Publishing the wallet address on an organization’s own channels
2026-12-15 · ACCEPTED · Project owner decision · [WQ03](06_QUESTIONS.md#wq03)

**Businesses and aid organizations are strongly encouraged to display their UCSN wallet address on their website and other public channels they manage.** Examples include the organization’s official social media profile and fundraising page. Senders can compare the address they received with the one published by the organization.

- The recommendation also applies when the organization uses its own website as a verification source. An address missing from that site alone does not block card publication or community data verification.
- At least one [verifiable public source](#w03-18) is still required. Publishing a wallet address alone does not grant a verified badge.
- For [State cards](#w03-20), the official government or institutional page must display the matching UCSN wallet address.

<a id="w03-22"></a>
### W03.22 – Official registry entry for an aid organization
2026-12-15 · ACCEPTED · Project owner decision · [WQ03](06_QUESTIONS.md#wq03)

**An aid organization’s official, publicly verifiable registry entry is sufficient as its sole source. It does not need its own website.** In [My Profile](#w05-1), the organization can supply a link to its own official registry entry as the only source. This satisfies [W03.18](#w03-18). The organization must still provide the identifiers it holds under [W03.19](#w03-19).

The sender can open the entry from the card and compare the registered details with the published information. Supplying the link alone does not grant a verified badge. The community votes on whether the details match. If the registry does not list the wallet address, the entry alone cannot establish that the address belongs to the organization. The recommendation in [W03.21](#w03-21) still applies.

<a id="w03-23"></a>
### W03.23 – Documents on contact cards in the first release
2026-12-15 · ACCEPTED · Project owner decision · [WQ03](06_QUESTIONS.md#wq03)

**The first release supports document links only. Files remain on external storage.**

- Owners enter a link to a public document in [My Profile](#w05-1). The first release offers no file upload or direct file attachment.
- The [card stored in the graph](#w03-11) includes the document URL alongside the public profile fields. The file contents do not enter the profile message or increase its size.
- Senders can open the link from the card. The card remains retrievable when the recipient’s wallet is offline. Opening the document depends on the external source being available.
- Publishing a replacement link follows the profile revision rule in [W03.15](#w03-15). A historical card retains the previous link. If the external file changes at the same URL, the link alone cannot establish what the file previously contained.

<a id="w03-24"></a>
### W03.24 – Public profile withdrawal
2026-12-15 · ACCEPTED · Project owner decision · [WQ03](06_QUESTIONS.md#wq03)

- **Withdrawal.** Owners can withdraw their public profile at any time under [My Profile](#w05-1). The wallet submits a new [system message](#w03-12) signed by the owner to the graph. The message identifies the wallet and the card being withdrawn.
- **Address lookup.** When withdrawal is the latest verified state, [Info request](#w03-9) displays **“Public profile withdrawn”**. The sender’s wallet must not present a cached older card as current. A never-published profile and an unavailable or unverified lookup must not trigger the withdrawal message.
- **History.** Previous card versions remain retrievable from the graph as [historical records](#w03-15). Existing trust ratings are retained. Profile withdrawal does not mean the community has withdrawn trust.
- **Financial operations.** Withdrawal applies to the public profile only. The address remains usable. Balance handling, outgoing transfers, incoming credits and settlement of payments in progress continue unchanged.

[WQ14](06_QUESTIONS.md#wq14) covers proof of withdrawal and message ordering. For an entirely new activity see [W03.25](#w03-25). Deactivation is a separate decision ([W02.1](#w02-1)).

<a id="w03-25"></a>
### W03.25 – An entirely new activity at the same wallet address
2026-12-15 · ACCEPTED · Project owner decision · [WQ03](06_QUESTIONS.md#wq03)

Owners set their activity in [My Profile](#w05-1). They indicate whether they are updating the current card or starting a new activity. For each new activity they provide the [details required for the selected status](#w03-16) and [public sources](#w03-18) again. The community votes separately on data accuracy and the organization’s reliability.

**An entirely new line of activity starts fresh data verification and trust ratings. Previous ratings remain in history only.** This also applies when the owner publishes a card for an entirely new activity at the same address after [withdrawal](#w03-24).

| Change | Data verification | Trust index |
|---|---|---|
| Card updated for the same activity | Fresh verification required | Existing ratings continue to count. |
| Profile represents an entirely new activity | Fresh verification required | Only votes for the new activity count. |

Both tallies for a new activity start with zero votes. Each shows “No ratings” until its first valid vote under [W03.7](#w03-7). Neither a prior verification badge nor positive or negative votes carry over. The [Individual exemption](#w03-17) still applies. Restarting ratings does not affect the balance or transfer history.

**Changing activity requires no transfer.** The wallet does not infer the change date from transfer history. The [existing trust voting condition](#w03-13) still applies. A voter with a prior completed transfer between the two wallets may cast a fresh vote without another transfer. The old vote remains in history.

<a id="w03-26"></a>
### W03.26 – Vote withdrawal, participation and ties
2026-12-15 · ACCEPTED · Project owner decision · [WQ25](06_QUESTIONS.md#wq25)

- In [Opinion](#w03-8), voters can withdraw their own data verification or trust vote at any time. Remove the withdrawn response from its tally and leave the other tally unchanged. Withdrawal does not count as a negative vote.
- There is no minimum participation threshold. Calculate each [assessment](#w03-7) from its first valid vote. Always display each assessment’s valid vote count, including zero. [Individual cards](#w03-17) remain exempt from both assessments.
- The two tallies are independent. A tie in one does not change the other.

| Valid votes in the relevant assessment | Data verification | Trust index |
|---|---|---|
| 0, including after the last vote is withdrawn | No ratings | No ratings |
| 1 in favor, 0 against | Majority in favor (1/1) | 100% (1/1) |
| 1 in favor, 1 against | No verification majority (1/2) | 50% (1/2) |

A tie requires equal positive counts on both sides. Show no percentage when there are zero votes.

<a id="w04"></a>
## W04 – Transactions and economic display
- IDEA: balance, available/reserved funds, pending transfers, history, payment requests, send/receive, QR, commission choice and preview of total debit.
- BASELINE: under M01, the recipient receives the intended amount; the sender bears commission and any separate operating fee. The M06/M10 unified/dynamic fee direction remains under study.
- BASELINE: universal fee choice under G14; normal 0.50%, discounted 0.25% and voluntarily increased as starting values; final rate and operating fee remain open. G14 fee choices apply to participating senders. A sender with a finalized voluntary exit pays the 0% community commission defined in [W02.1](#w02-1).
- BASELINE: M02 rolling reference up to 365 days; incoming economic turnover first, outgoing if absent, excluding community credits. M03 proportional cumulative exclusion.
- BASELINE: M05 suspends eligibility after 30 days of owner inactivity; automatic community credits are not owner activity. New activity may restore eligibility absent remaining exclusion.
- IDEA: show reference turnover, eligibility, exclusion duration, accrued and paid community shares; verified network state, not the local app, is authoritative.

<a id="w04-1"></a>
### W04.1 – Payment request with shared levy
2026-12-15 · PROPOSED (wallet feature idea, protocol integration not approved) · Source: project owner's suggestion for payment requests in the Receive menu; [ECO-R004 – Joint community levy](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/research/en/2026-12-05_joint_levy.md).

- SUPERSEDED (W04.3 – only the parallel ordinary request option): alongside ordinary payment requests in the Receive menu, allow preparation of a request proposing voluntary sharing of the community levy with the payer.
- IDEA: the recipient enters the requested amount and proposed levy split (e.g. 50/50); the request recipient, i.e. prospective sender, sees the terms, their total debit and the recipient's net credit in advance. Both parties separately authorize their own contribution; the sender may decline the request.
- Under the illustrative ECO-R004 gross model, T=1000 UCSN, r=0.5%, equal contributions from both parties give a total levy of 5 UCSN, sender contribution of 2.5 UCSN and recipient contribution of 2.5 UCSN. The sender's total debit is 1002.5 UCSN + U (if a separate operating fee exists), and the recipient's net credit is 997.5 UCSN. The total community levy is not reduced.
- OPEN: meaning of net or gross requested amount, levy rate and split handling, separate operating fee liability, rounding, expiry, withdrawal, reference turnover and eligibility implications, protocol-level atomic settlement of both parties' authorizations.
- The accepted M01 default (sender pays the full levy and recipient receives the intended amount) remains unchanged. Shared levy can become an operational wallet feature only after separate approval of ECO-R004 and necessary network support.

<a id="w04-2"></a>
### W04.2 – Addressed payment request and approval
2026-12-15 · ACCEPTED (wallet workflow design direction; ECO-R004 protocol integration remains unapproved) · Source: project owner's clarification of delivery and fulfillment of a shared-levy payment request.

1. In the Receive menu, the prospective recipient creates a shared-levy payment request, specifying the actual payer's wallet address, the requested amount and the proposed levy-sharing terms.
2. The recipient authorizes their own contribution and sends the request to the payer's address. Sending the request itself does not move funds or grant control over the payer's assets.
3. The actual sender receives the request in their own wallet, reviews the recipient contact card, amount, levy split and total debit (W03, W04.1), and may approve or decline it.
4. After the payer approves, the payment transaction is initiated from their own wallet. The network verifies both parties' authorizations and settles the payment and levy under the approved terms; successful fulfillment is indicated based on verified network state.
- OPEN: request delivery by address, notification, identifier and authentication, expiry, withdrawal, single-use fulfillment and the W04.1 settlement and protocol conditions. Existing network support is not assumed.

<a id="w04-3"></a>
### W04.3 – Receive menu exclusively for shared-levy payment requests
2026-12-15 · ACCEPTED (wallet workflow design direction; ECO-R004 protocol integration remains unapproved) · Source: project owner's clarification that there is no separate ordinary receive action or ordinary payment request.

- For an ordinary transfer, the sender transfers funds to the address; the recipient does not need to create a request or approve the transfer. The incoming transaction and credit appear under the network rules.
- The wallet's “Receive” action is used exclusively to initiate a shared-levy payment request addressed to the actual payer, as described in W04.1–W04.2.
- There is no separate ordinary payment request option in this menu. The earlier parallel ordinary-request proposal in the first bullet of W04.1 is SUPERSEDED.
- The M01 ordinary sending and settlement rule remains unchanged. Actual shared-levy functionality remains contingent on ECO-R004 integration approval and network support.

<a id="w04-4"></a>
### W04.4 – Conditional transaction operating fee
2026-12-15 · ACCEPTED (measurement and display requirement, not a final fee algorithm) · Source: project owner's decision and [UCSN-Coin M10/G12 test-network cost measurement](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/decisions/en/2026-12-05_ECONOMIC_CONSENSUS.md#m10-testnet-miner-cost).

- Measure actual network/resource costs of transactions and data packets on a physical test network. If, following depletion of both reserves, the 33% mining levy share is inadequate, investigate a separate operating fee covering the shortfall that goes entirely to mining/network maintenance. The 67% community share is not reduced; sufficient coverage requires no such fee.
- If a separate operating fee applies, the wallet shows it separately from the community levy, included in total debit before transaction approval. The network is authoritative for the calculation. Responsibility for any separate fee in a shared-levy request remains open under W04.1.
- Measurement results, fee formula and parameters are not yet available; the wallet does not independently set fees.

<a id="w04-5"></a>
### W04.5 – Immediate reservation and parallel settlement

2026-12-15 · ACCEPTED (owner decision on launch order) · [S01](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s01) · [Q01](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q01) · [Isolated test](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/experiments/hold_notice/PARALLEL.md)

The first financial action after payer authorization and validation is to reserve the full debit immediately. For ordinary M01 transfers this includes the amount, levy and any U. On certified hold, enqueue the authenticated transaction details and start settlement in parallel. Neither delivery nor a storage acknowledgement is a prerequisite. A payment request alone reserves nothing. Failed holds cannot trigger positive notices. A retry retains the same transaction ID.

The wallet displays a verified notice as pending. Verify the reference, recipient, amount and hold proof together. Missing ACK alone cannot release funds or create a second debit. A delayed notice must never revert an already credited payment to pending. See [W04.6](#w04-6) for the obligation and spendability.

<a id="w04-6"></a>
### W04.6 – Irrevocable settlement obligation

2026-12-15 · ACCEPTED (owner decision, protocol requirement) · [S01](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#s01) · [Q01](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q01) · [Q02](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.en.md#q02) · [Restart experiment](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/experiments/hold_notice/COMMITMENT.md#english)

After a durable certified hold and the launch of notification and settlement, the network must irrevocably credit the original amount to the original recipient exactly once. Launch means scheduling both operations. Delivery and acknowledgement are independent. Neither party disconnecting, message loss, timeouts nor restart can cancel the obligation. Only a certified debit for that same payment may consume the hold. After interruption the network resumes from retained evidence with the same identity and no new owner approval.

A request, intent or delivery ACK alone proves no guarantee. The receiver may see “Guaranteed, awaiting credit” only after verification of the obligation bound to the amount, recipient and transaction. Only verified final credit makes the funds spendable. When evidence cannot be verified the wallet shows pending. Late notices cannot reverse a credit.

The obligation survives outages. Completion requires available evidence, connectivity and a functioning quorum. No fixed deadline is guaranteed. The restart experiment does not validate production wallet guarantees. W04.6 resolves the open policy in W04.5.

<a id="w05"></a>
## W05 – Community settlement
- BASELINE: equal and time-proportional shares; fee-free payment of the designated community share.
- OPEN: G09 individual staggered 30-day payout dates are the prior baseline, not a final technical requirement.
- IDEA: December 9 M06 continuous claim-based settlement, partial payments, wallet creation order and time-windowed frozen-list rounds; PROPOSED, not finalized. Separate earned and spendable amounts; exact window and rounding remain open.
- BASELINE: M06 network-wide 30-day economic cycle and 210,000-block issuance baseline are distinct from wallet payout and M05 activity window.

<a id="w05-1"></a>

### W05.1 – My Profile: personal settings and community economic overview
2026-12-15 · ACCEPTED (interface design direction, not a finished application feature) · Source: project owner's approval of a single Profile menu for information and profile settings concerning the owner's own wallet and identity.

- My Profile enables the owner to configure their own wallet profile and review information concerning them. The common wallet provides the same menu to every participant. Owners can withdraw their public profile here ([W03.24](#w03-24)). Owners also [set their activity](#w03-25) here.
- Public profile: edit selected status, published name and details, links to sources and documents ([W03.23](#w03-23)), and display data-verification status and vote count, community trust index and rating count (W03). Omit both assessments for Individuals. For voluntary publication, see [W03.17](#w03-17). Organizational cards require at least one verifiable public source ([W03.18](#w03-18)). Businesses and aid organizations must enter the identifiers they hold in separate tax and registration number fields ([W03.19](#w03-19)). State cards require the fields in [W03.20](#w03-20).
- Community economy overview: redistribution eligibility and status, reference turnover, earned, paid and outstanding community shares, last owner activity, any suspension/exclusion (W04–W05). Earned and actually spendable funds are separate; network rules govern decisions and settlement.

**Editing and publishing the card** · ACCEPTED · 2026-12-15 · [WQ03](06_QUESTIONS.md#wq03)

1. **Public information.** Owners edit their own details. Every completed field in this section appears on the published card. There are no per-field visibility switches. Owners can only view the [community ratings](#w03-10) on their own card.
2. **Personal economic information.** Balances, turnover, entitlements and eligibility stay in a separate view. The wallet excludes these fields from both the public profile message and the recipient card. This rule governs card content and leaves network transaction visibility unchanged.
3. **Preview.** Owners see the proposed card as senders will see it after an Info request. Previewing or saving a draft leaves the current public card unchanged. Before signing a first publication, an update or a profile for an entirely new activity, the preview displays this warning. “Your profile details will be public and permanently recorded on the UCSN blockchain. You can withdraw your profile later, but previously published versions will remain accessible.”
4. **Publication.** Before first publication and each update, the wallet shows the [data cost charged to the publisher](#w03-11). It submits the profile message to the graph only after the owner approves. Cancelling leaves the prior state unchanged.

- OPEN: final field list, naming of network states and API mapping. Presentation introduces no new economic entitlement or payout date.

<a id="w05-2"></a>
### W05.2 – In-wallet overview of conditional eligibility
2026-12-15 · ACCEPTED · Project owner decision

- Consolidate all conditional eligibility rules at the end of development. Make the overview accessible and understandable inside the wallet. Collect conditions throughout development.
- The UCSN-Coin economic engine determines economic eligibility and entitlements. The wallet displays the network-confirmed result.
- **Interface proposal.** Under Profile → Eligibility, list the action, its conditions, current state, unmet requirements and next available step. Distinguish an unverified state. Show dates only when supported by network data.
- The [sprint plan](05_SPRINTS.md#eligibility) contains the initial list. WS07 covers the view, WS09 checks consistency and WS10 performs the final completeness review before release. The overview reflects applicable rules and grants no additional entitlements.

<a id="w05-3"></a>
### W05.3 – Eligibility rules and genesis
2026-12-15 · PROPOSED · Project owner suggestion, [WQ24](06_QUESTIONS.md#wq24)

Genesis could record initial network eligibility rules or a version and digest of their precise definition. In the latter case the wallet needs separate access to the definition to verify and explain it. [Lab code](https://github.com/neero03gds-a11y/UCSN-Coin/blob/99b02eb4355eb6dcc973cef4c49af327d3d0c0f7/simulations/computational/system_lab/system_address.py) includes the initial economic configuration in the genesis digest. The [reviewed configuration](https://github.com/neero03gds-a11y/UCSN-Coin/blob/99b02eb4355eb6dcc973cef4c49af327d3d0c0f7/simulations/computational/system_lab/system_address_scenario.json) does not yet include a complete eligibility rule set.

Current eligibility follows from rules in effect at the relevant time and verified wallet data. For example, network history establishes whether a prior transfer qualifies for a trust vote. Genesis stays unchanged. Rule activation and version verification remain open. The Wallet can update and translate the W05.2 explanations locally.

<a id="w05-4"></a>
### W05.4 – Declaration and enrolment in community redistribution
2026-12-23 · Updated 2026-12-24 · Sprint requirement · [WS07](05_SPRINTS.md#ws07) · [Coin ECO-R005](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/research/en/2026-12-23_voluntary_redistribution_donation.md)

Every wallet starts neutral. In the owner’s Profile, the **Redistribution** view should let the owner read, sign and publish the participation declaration. Publication is required for enrolment. Financial transactions and access to the balance require no declaration.

**Optional public name.** Owners may publish the declaration under the wallet identifier alone or include their name alongside it. The default omits the name. “Publish my name too” requires separate approval. The Wallet must not automatically copy a profile name. Supplying a name does not verify identity or affect eligibility or the amount due.

Before signing, preview the public text, version, wallet identifier and optional name. Explain that publication links the name to the wallet and that the ledger history may remain readable. Cancelling must publish nothing. The signature must cover the choice and any displayed name. Keep balances, payment history and donation settings out of the public declaration.

Show active participation only after verifying publication. Suspected fraud may trigger community review. Display exclusion only on evidence of a verified community vote to exclude. A donation to aid organisations or network miners is a separate, optional one-year instruction. Its expiry alone does not end participation.

<a id="w05-5"></a>
### W05.5 – Community veto and exclusion from redistribution

2026-12-24 · Sprint requirement · [WS06](05_SPRINTS.md#ws06) · [WS07](05_SPRINTS.md#ws07) · [Coin S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#eco-r005-records)

Open the target declaration and case from a behavioural alert. Preview the observation period, reason and verifiable ledger reference. The alert alone neither proves fraud nor counts as a vote. On opening a case the initiator checks the target wallet and signs the request. The first valid negative vote confirming the suspicion suspends redistribution eligibility upon ledger confirmation, regardless of earlier positive votes. Offer the [W05.7](#w05-7) appeal action at that point.

Offer two explicit choices. **Negative (−) – exclude from redistribution. Positive (+) – retain participation.** Eligible voters confirm the choice together with the case ID and target wallet. Show valid counts and percentages for each side, the total valid count, the target’s response and case status separately from profile ratings.

A **strict excess of negative votes** decides a validly closed ballot. More negative than positive votes means a community veto and exclusion. A positive majority or a tie does not result in exclusion. With no valid votes display “No valid votes” without percentages. Interim percentages are informational only.

A rejected motion closes the case. A final, adopted veto affects only redistribution from its effective time. Funds, sending, receiving and recovery remain available. Restoring the same wallet or signing a fresh declaration cannot override an effective exclusion.

<a id="w05-6"></a>
### W05.6 – One-year donations to aid organisations and miners

2026-12-24 · Sprint requirement · [WS07](05_SPRINTS.md#ws07) · [WS08](05_SPRINTS.md#ws08) · [Coin S08](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.en.md#eco-r005-settlement)

Participants may keep their full share or donate **25%, 50%, 75% or 100%** of their actual community redistribution for one year. The chosen percentage is the aggregate across all beneficiaries.

- **Verified aid organisation** – use the address and verified card, following the [W06.1](#w06-1) address check.
- **Miners maintaining the network** – use a network-verified mining beneficiary. Selection and allocation among miners remain open. Track donations separately from base rewards and operating fees.

Preview beneficiary type and identifier, total percentage, any split, retained share, start and expiry. Donors may opt into a public name separately from the declaration. Omit it by default. Never copy a name from the profile or declaration. Explain that publication may permanently link the name to the wallet. The owner signs the previewed details. Expiry alone does not end participation.

<a id="w05-7"></a>
### W05.7 – Internal messages, public appeal and retroactive credit

2026-12-24 · Sprint requirement · [WS06](05_SPRINTS.md#ws06) · [WS07](05_SPRINTS.md#ws07) · [WS08](05_SPRINTS.md#ws08)

1. **Notice.** Show the case, reason, effective time and available actions in the affected owner’s Wallet inbox. “Open” leads to the verified case. Suspension affects only community redistribution. Funds, payments and recovery remain available.
2. **Public appeal.** Let the affected owner select “File appeal” from the case, write a reason and add ledger references. Preview the message and warn about permanent public visibility. After separate approval, sign and publish the text on the ledger linked to the case. Never copy the private notice or personal statement into the appeal. Cancelling sends nothing.
3. **Reconsideration.** For a substantive appeal, show previous voters the appeal and their own vote. They may keep it or sign a revision. Preserve prior ballots in history and count only the latest valid version. Filing and acceptance are distinct events.
4. **Credit.** Acceptance lifts the suspension for that case. Show retroactive levy entitlements by original period with the credit receipt. Pending amounts remain unavailable to spend.

<a id="w06"></a>
## W06 – Aid and verification
- BASELINE: voluntary donations without automatic special rewards or privileges; common economic terms.
- REJECTED (W06.1): a separate network-native aid recipient and organization directory, searchable campaign database, dedicated donation-history and reporting dataset. The common W03 public profile remains.
- OPEN: scope and storage of personal data in the W03 public profile, owner consent and role evidence.

<a id="w06-1"></a>
### W06.1 – Donations directly to a wallet address with external web information
2026-12-15 · ACCEPTED (design requirement) · Source: project owner's decision.

- Aid organizations are strongly encouraged to include their UCSN wallet address in payment details on their website and other public channels they manage ([W03.21](#w03-21)). Anyone can transfer to the address under the common economic terms (M01). The organization can publish donation purposes, descriptions and reports on its own channels. An organization without a website can use its official registry entry as the card’s sole source ([W03.22](#w03-22)).
- The sender enters or pastes the recipient's wallet address into their own UCSN-Wallet. When the Info request button is pressed, the wallet requests the W03 contact card directly from the recipient and displays it if a reply arrives (W03.9), including selected public status and details, linked sources, community data verification and the separate trust index, where available. Recipient details can therefore be checked using the existing address-based feature; no separate aid menu or browsable network directory is needed. Under W03.11, a graph-published profile remains retrievable while its recipient is offline.
- A donation is an ordinary UCSN transfer, not a distinct transaction type; no recipient-initiated receive operation is needed (W04.3). No automatic special rewards or privileges, new consensus data fields or aid database are introduced. Ordinary transaction history remains available.
- External services may independently publish information or list public wallet addresses; any later API connection under W09.1 / POST-R001 is optional and not required for core operation.

<a id="w07"></a>
## W07 – Settings and automation
- IDEA: default commission choice, address book, notifications, scheduled or recurring owner-directed transfers, authorization and revocation.
- OPEN: scheduling, signing and execution while the app is offline; no external spending authority.

<a id="w08"></a>
## W08 – Interface, platforms and modules
- IDEA: mobile (iOS, Android) and desktop (macOS, Windows, Linux) targets; final platform list and priority open.
- IDEA: adapt an existing open-source wallet interface and key management; native UCSN adapter and common SDK/API.
- IDEA: separate developer/diagnostic wallet role; verification of network state and proofs.

<a id="w08-1"></a>
### W08.1 – Design starting from an existing wallet
2026-12-15 · ACCEPTED (design direction, not a final technology choice) · Source: project owner's decision to start wallet design from an existing wallet.

- Avoid unnecessarily redesigning common wallet functions and workflows. Use an existing open-source wallet as a starting point; assess which elements can be retained or adapted and which require UCSN-specific development.
- IDEA: use Cake Wallet, previously ranked as the primary candidate, as the first design and compatibility assessment reference (see [technology candidates](02_TECHNOLOGY_CANDIDATES.md)). This is not a final selection.
- Extend existing functionality with the W03 common wallet profile, recipient contact card, data verification and trust index, and UCSN economic and aid features.
- Actual code reuse requires prior licensing, security, maintainability and network compatibility assessment. The documentation stage still excludes forking and implementation; beginning development requires a separate decision.

<a id="w08-2"></a>
### W08.2 – Cake Wallet as primary base and Apple release
2026-12-15 · ACCEPTED (selection and work-organization direction, not verified compatibility or a completed release) · Source: project owner's approval of the [W-R001 assessment](04_MULTIPLATFORM_WALLET_BASE_ASSESSMENT.md) and stated Apple publishing capability.

- Cake Wallet is the primary UCSN-Wallet starting point subject to compatibility and licensing assessment; Stack Wallet is the fallback candidate and Coin Wallet the third alternative.
- Target a shared codebase covering iOS, Android, macOS, Windows and Linux. Determine the final upstream version, actually reusable code and release order after the W-R001 measurement gate.
- The project owner stated that they can handle publishing for Apple platforms. This is a future work-organization option, not a completed release, signing or approval.
- The documentation stage remains unchanged for now: no fork or app implementation; beginning development and actual platform releases require separate coordination.

<a id="w08-3"></a>
### W08.3 – Cake Wallet base version and first joint trial

2026-12-15 · ACCEPTED · Project owner decision · [WQ04](06_QUESTIONS.md#wq04) · [Cake Wallet integration sprint](07_CAKE_INTEGRATION_SPRINT.md)

- Integrate the [ten features](07_CAKE_INTEGRATION_SPRINT.md#scope) of the first test release into one shared Cake Wallet base. Defer scheduled and recurring transfers and APIs for external providers.
- Document the integration sprint first. As soon as the base version is ready, [connect it to the UCSN-Coin test environment](07_CAKE_INTEGRATION_SPRINT.md#coin). Joint testing precedes external release.
- The W08.2 revision and compatibility assessment remains open. The detailed technical plan is proposed. Documentation alone starts no fork, implementation or test run.

<a id="w08-4"></a>
### W08.4 – Parallel development starts

2026-12-15 · ACCEPTED · [First local payment trial](09_LOCAL_PAYMENT_TRIAL.md)

The owner authorized Wallet development in parallel with Coin. Local trials use isolated fixtures. Wallet work leaves Coin code and sprint plans unchanged. This supersedes the earlier documentation-only phase in W08.1–W08.3. External release remains a separate decision.

<a id="w08-5"></a>
### W08.5 – Hungarian and English interface for release

2026-12-17 · Accepted release requirement. UCSN screens and UCSN menu entries in Cake must be available in Hungarian and English. Labels, status messages, confirmations and errors follow the language selected in Cake.

Before release, exercise wallet creation, unlock, wallet switching, lock, backup and restore in each language, including the response to an incorrect passphrase. Switching languages must preserve wallet identifiers and backup contents. The current WS03 trial screen uses Hungarian labels.

<a id="w09"></a>
## W09 – Later integrations
- DEFERRED: separate logical communications channel, off-chain encrypted messaging, separate communication keys.
- DEFERRED: provider-independent UCSN API/SDK, Revolut and other financial providers, Open Banking and fiat/crypto conversion (POST-R001). No verified partnership or support.

### W09.1 – External provider APIs and interoperability
2026-12-15 · ACCEPTED (architectural extensibility requirement) · Source: project owner's decision enabling API connectivity to other providers; [POST-R001, 2.3](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/research/en/2026-12-14_post_working_version_integrations.md#provider-api-extensibility).

- The UCSN-Wallet design must allow provider-independent API connections to external services. Integrations are optional; essential financial wallet operation must not depend on external providers.
- IDEA: a shared versioned API/SDK and separate provider adapters; bidirectional interoperability (access external services from the wallet and separately authorized UCSN functions from external applications). Examples: payment, banking, conversion, merchant and accounting integrations; no verified provider support.
- Access should be user-authorized, purpose-limited and revocable; private keys remain within the wallet, and providers gain no independent disposal or consensus rights. Transactions require owner approval or previously explicitly authorized, scoped owner automation.
- OPEN: API contract, authentication, permissions, privacy, auditing, provider adapters, regulatory conditions and partner APIs. Extensibility is a design principle; specific provider integrations remain deferred until a working core version under POST-R001.

## Governing sources
- [UCSN-Coin current source map](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/docs/en/09_CURRENT_SOURCES.md)
- [Economic consensus](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/decisions/en/2026-12-05_ECONOMIC_CONSENSUS.md)
- [M01–M10](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/research/en/2026-12-07_mathematical_economic_concept.md)
- [POST-R001](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/research/en/2026-12-14_post_working_version_integrations.md)
