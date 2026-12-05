# Trading screen review

## Purpose and Outcome
Show the owner the trading group with real native components, then preview the requested persistent hand and matching dimming in Give/Get and Choose Players. Gameplay/publication semantics remain unchanged; the visual refinement is limited to the existing DEBUG table comparison.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: visual review of meaningful UI needs native evidence and owner judgment, while implementation stays within the DEBUG comparison until owner selection.

## Context and Boundaries
Use existing four-player and incoming-offer fixtures. Keep the selected wooden usernames/score circles via the existing DEBUG corner-table flag chain. Preserve unrelated build-guide edits. No publication, protocol, Core, production layout or trade semantics changes. Bank/port trading is the subsequent review group. Owner flow: [Trade](../../product-specs/ui-flows.md#trade).

2026-12-04 amendment, requested by owner: capture the missed Choose Players step; preview persistent hand plus the existing game-information background veil in the outgoing composer/recipient flow. Confine behavior to the existing DEBUG build-bowl comparison; production defaults stay unchanged. Incoming and maritime integration remain outside this refinement.

## Plan of Work
1. Add two focused capture routes and a catalog using existing fixture/components.
2. Capture at most three states, inspect them, and present concise critique.
3. Record evidence, commit/push the capture harness, clean up the simulator and pause for feedback.

## Approval Gate
Owner feedback determines the next design change. Three representative screenshots maximum per round, two rounds before reconsidering scope. No productionization, fresh review or completion gate while the visual decision is pending.

## Verification Contract and Fresh Review
Frozen proof: two-route native catalog `scripts/ui-screenshot-catalog-trading-review.txt`, `git diff --check`, `make doc-freshness`, screenshot inspection and simulator cleanup. Initial capture attempt plus one diagnosed corrective retry; no adjacent behavioral suites or full build duplication beyond the runner's build-for-testing.

Second-round proof locked before edits: one route in `scripts/ui-screenshot-catalog-trading-recipients.txt`, two captures (composer and two selected recipients), visible hand below each panel, board frame/mount unchanged, selection/Edit/cancel preserves the draft until close and no publication. Inspect the native images for matching veil and readable panel/hand separation. Same initial-plus-one-corrective-retry budget; no fresh review or completion gate before owner visual judgment.

Owner-directed correction, 2026-12-04: dim the duplicate bottom hand with the table in both outgoing draft steps. The hand was above the shared veil; put it below that veil while keeping the active trade panel above. This explicit follow-up authorizes one additional correction round, not open-ended polishing. Frozen proof is the same recipient catalog/two captures, source layer-order inspection, diff/doc checks and simulator cleanup; initial attempt plus one diagnosed corrective retry. Maritime remains unchanged. Productionization and fresh review remain behind the existing visual gate.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| TRADE-REVIEW-001 | observable | user request | Show actual chooser, populated composer, incoming offer with current comparison flags | Two-route native catalog; inspect three captures | report:trading-screen-review-native | pass | Three captures inspected; incoming waiting phase retains older layout despite flags |
| TRADE-REVIEW-002 | observable | capture-only scope | Capture taps do not publish a move or trade | Before/after action evidence in both routes | report:trading-screen-review-native | pass | Both routes passed unchanged action evidence |
| TRADE-REVIEW-003 | judgment | user request | Owner critiques this group before redesign or next group | Owner feedback | report:owner-acceptance-2026-12-04 | pass | Owner accepted dimmed-hand direction: "ok i think that's fine"; integration/reliability acceptance is separate |
| TRADE-REVIEW-004 | observable | owner follow-up | Choose Players shown; hand persists below composer/recipients, existing veil dims background, draft survives Edit and selection without publishing | Focused recipient route; screenshot and source inspection | report:trading-recipients-preview-final | pass | Two inspected captures; multi-select/Edit/cancel and board/hand/publication assertions passed |
| TRADE-REVIEW-005 | observable | owner correction | Duplicate bottom hand shares the table dimming in Give/Get and Choose Players; trade panel remains emphasized | Same recipient catalog; inspect screenshots and layer order | report:trading-dimmed-hand | pass | Both native images inspected; hand layer 2 below shared veil 2.5, trade panel 3; maritime retains 3.5 |
| TRADE-REVIEW-006 | observable | continue UI pass | Bank/port uses accepted dimmed hand/table, shows canonical exchange options; paging/close preserve board and publish nothing | Bank review catalog; source/screenshot inspection | report:trading-bank-review | pass | First/next captures inspected; page forward/back, close, stable geometry/mount and no publication passed |
| TRADE-REVIEW-007 | judgment | screen-group review workflow | Owner critiques bank/port before redesign or integration | Owner feedback | report:bank-picker-accepted-2026-12-04 | pass | Owner: "let's keep it for now and move on"; retain exchange paging |
| TRADE-REVIEW-008 | observable | continue UI pass | Incoming panel shows recipient-perspective Give/Get, uses existing responder actions; Counter stays sender-only and sends nothing while reviewed/canceled | Incoming/counter native route; source/screenshot inspection | report:trading-incoming-review-final | pass | Recipient amounts, existing controls, sender-only review, Edit/close, stable board/mount and no publication passed; three final captures inspected |
| TRADE-REVIEW-009 | judgment | grouped review workflow | Owner critiques incoming offer, counter editor and fixed-recipient review | Three native captures; owner feedback | report:pending | pending | New group checkpoint |
<!-- verification-contract:end -->

<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | Deferred until an approved integration slice |
| product-ux | yes | pending | Owner visual checkpoint first |
| architecture | no | not-applicable | No runtime boundary changes |
| behavioral | no | not-applicable | Capture-only; no gameplay changes |
<!-- fresh-review:end -->

## Living Record
### Progress
- Owner-directed dim-hand correction passed on its first native run: existing multi-select/Edit/cancel, stable geometry/mount and no-publication checks all passed. Inspected both captures; duplicate hand is dimmed with the table. Simulator shut down and Simulator quit; cleanup reported no booted devices.
- Round-two corrective run passed. Inspected both final images (composer, Maya/Theo selected). The hand fits below both panels, the shared game-info veil dims the table, and the board frame/mount and publication evidence stay unchanged. Task simulator shut down, Simulator quit, no booted devices remain. Diff/doc checks and layout scan passed.
- Round-two initial run: build passed, composer/hand separation passed and Choose Players rendered. Harness stopped at line 2002 because the button-only query missed `sendOffer`, exposed by the existing accessibility grouping as `Other` inside the preview ScrollView. Inspected xcresult summary/details, exported hierarchy, simulator still and runner log. Correction: use the existing type-agnostic `turnElement` lookup for Send Offer and Cancel. One focused corrective rerun authorized by the frozen budget; no product expansion.
- 2026-12-04: Read current Trade flow, fixture registry, capture harness and preview flag setup. Locked capture-only proof before editing.
- 2026-12-04: Initial native run passed both routes, exported exactly three screenshots; inspected each. No rerun required. `make doc-freshness` and `git diff --check` passed.
- Task simulator shut down and Simulator quit; cleanup check reported no booted devices.
### Decisions
- 2026-12-04: Owner accepts the corrected visual direction and asks for outstanding trade tickets. No further visual iteration is needed for the dimmed-hand treatment. This acceptance does not close reliability tickets or establish production integration of the DEBUG table composition; an integration slice still needs its exact proof set and fresh review.
- Owner correction: the bottom hand is background context, because Give already contains those resources. Dim it with the rest of the table in both outgoing draft steps.
- Start with chooser/composer/response; defer bank/port flow to the next group.
- Owner requested the omitted recipients step and approved keeping the hand visible with the same dimmed background as other overlays. Preview that treatment in round two; retain existing card and recipient controls for critique.
- In the outgoing preview, the recipient panel replaces the composer in one scrollable reserved area; the hand uses its ordinary bottom position. The shared veil uses the same token and opacity as Game Information, without stacking a second veil. This is not an incoming/maritime integration claim.
### Discoveries
- Existing trade capture routes use older table composition or tutorial navigation. New focused routes reuse production trade components with the current DEBUG table layout.
- Native review exposes a phase inconsistency: outgoing chooser/composer use corner-player layout, but incoming response uses the existing waiting-player shell (large bank, no corner tabs, Hand/Pending below). Do not imply the preview flags integrate that phase.
- Opening Trade replaces the persistent hand; the Give/Get panel covers most of the board and repeats selected totals alongside owned/selected card counts. Incoming exchange cards are comparatively small and lack explicit local Give/Get wording. These are critique findings, not permission to redesign in this capture slice.
- Round-two preview addresses the outgoing draft/recipient hand and dimming only. Choose Players still has no compact Give/Get recap; recorded as a critique for owner feedback, not added scope. Full accessibility/adaptive integration remains outside this one-device visual checkpoint.

## Validation and Outcome
Native proof: `output/trading-screen-review/run-manifest.txt` records both routes passed and matching built/installed extension hashes. Local ignored attachments: chooser `F6A4024C-58AF-4C8F-B47D-D52506BADB03.png`, composer `A5CE29BE-A2F3-4891-8E92-77607273A192.png`, incoming `90CEFAA7-8264-47FA-9D32-367A2A4AFC06.png` under their route directories. These binaries are scratch evidence, not durable tracked design dependencies. Build-for-testing and two capture journeys passed; no trade publication or acceptance was exercised. Owner critique pending; fresh review and completion gate intentionally deferred at the visual checkpoint. QA and this plan updated; product/design/architecture owner docs intentionally unchanged because behavior was not changed. No historical cleanup needed.

Current outgoing preview proof: `output/trading-recipients-preview-final/run-manifest.txt`, clean single-route result and two attachments: `5D44A5B5-6A4D-4148-9766-1ABE07AFF0C5.png` (composer) and `AB4A8CF7-3FD1-4E73-876D-EA082A2B70DD.png` (recipients). The initial failed selector run is diagnostic only. Final route passed; `make doc-freshness`, `git diff --check` and the Impeccable layout scan passed. QA and this active plan own the preview change; production product/design/architecture docs intentionally remain unchanged pending selection/integration. No new historical cleanup. Fresh review/completion gate remain deferred at the owner visual checkpoint.

Latest correction evidence: `output/trading-dimmed-hand/run-manifest.txt` and its clean recipient-route result. Inspected attachments `8D56623A-0F1A-427C-8B95-235B538A0F8E.png` (composer) and `8AAA5C02-28DE-4025-8930-F3464A626BCB.png` (recipients) supersede the prior hand emphasis. Build-for-testing, existing journey, doc freshness and diff checks passed. QA wording and this plan updated; production owner docs intentionally unaffected by the DEBUG-only layer correction. No historical cleanup; full integration review/completion gate remain deferred.

## Accepted Direction and Ticket Check — 2026-12-04
Owner acceptance above supersedes earlier pending-judgment notes. Live GitHub check found these trade-specific issues open: [#47](https://github.com/kunal-sharda/UnluckySevens/issues/47) wrong hand counts/untappable controls (draft-reset and solid-button fixes exist, field/new-phone reproduction and affected-device proof remain); [#11](https://github.com/kunal-sharda/UnluckySevens/issues/11) intermittent acceptance failure (shared eligibility fix exists, original report and connected-account proof remain); [#6](https://github.com/kunal-sharda/UnluckySevens/issues/6) simultaneous accepts (deterministic implementation exists, identified-build three-account convergence proof remains). [#10](https://github.com/kunal-sharda/UnluckySevens/issues/10) is optional delayed auto-decline, not a blocker to this visual treatment. Trade conversation-bubble visual ticket [#52](https://github.com/kunal-sharda/UnluckySevens/issues/52) is closed. Cross-cutting #22 accessibility and #8 multiplayer coverage remain separate.

Remaining local UI work: production integration of this accepted preview, incoming-offer layout consistency, and review of bank/port flow. The Give/Get recap on recipient selection remains an optional proposal, not an accepted requirement. This turn changes the acceptance/status record only; no source, issue status, or validated behavior changes. Plan updated; QA/product/design/architecture owner facts remain unchanged. Doc freshness and diff checks suffice; no repeated simulator run or completion claim.

## Next UI Group: Bank/Port — 2026-12-04
Owner requests continuing the UI pass. Start the next logical group with the existing maritime exchange picker, carrying forward the accepted shared veil/dimmed-hand treatment inside the DEBUG table comparison. Preserve Core-generated options, ratios, paging and explicit confirmation. No trade publication or reliability-ticket closure. Incoming-offer composition follows after this group's critique.

Validation profile remains standard; delivery posture remains checkpointed. New group budget: at most three screenshots per round, two rounds. Frozen proof before edits: one native route in `scripts/ui-screenshot-catalog-trading-bank-review.txt`, two captures (first and next legal exchange), previous/next/close, visible hand below panel, stable board/mount and no publication; source inspection confirms existing canonical options/confirm callbacks unchanged. Build only through the screenshot harness; diff/doc checks and simulator cleanup. Initial run plus one diagnosed corrective retry. Stop for owner critique; no fresh review/completion gate before selection/integration.

Native bank/port route passed on the initial run. Inspected both captures under `output/trading-bank-review/attachments/testWoodCornerTabsBankTradeReview`: `F9A5AEAE-12CD-4B29-A023-CE2EB967FA6F.png` shows 4 Wood for 1 Brick, page 1 of 20; `2A0F6C25-5D00-4734-B54B-7AFB5C786C10.png` shows 4 Wood for 1 Sheep, page 2 of 20. Table and hand dim together, panel stays above hand, confirmation is available, paging back restores the first exchange, close preserves the board/mount and action evidence. Existing Core-derived options and confirmation callback are unchanged. Build-for-testing, diff/doc checks and layout scan passed. Simulator shut down and Simulator quit; no booted devices remain.

Critique for owner judgment: paging across 20 complete exchanges is cumbersome; propose direct Give/Get resource choices with the applicable rate resolved automatically and explicit confirmation retained. This is a proposal only, not authorization to change the locked paging contract. No bank/port-rate matrix, scarcity, publication or incoming-offer acceptance is claimed by this capture. Product/design/architecture docs stay unchanged for this DEBUG comparison; QA and this active plan own the route and current design state. No historical cleanup. Fresh review/completion gate remain deferred at this new group checkpoint.

## Next UI Group: Incoming and Counter — 2026-12-04
Owner chooses to retain bank/port paging and move on; no picker redesign. Preview the incoming exchange in a focused panel with explicit recipient-perspective You give (offer.receive) / You get (offer.give), original sender/recipients and existing Core-derived Accept/Decline/Counter actions. Carry the accepted veil and dimmed hand through incoming and counter steps. Counter reuses the existing draft/recipient flow, sender-only addressing and callbacks; clarify its preview labels to Review Counter rather than implying recipient choice. The underlying waiting-player table is not globally redesigned in this slice.

Profile standard / posture checkpointed. Freeze proof before edits: one route in `scripts/ui-screenshot-catalog-trading-incoming-review.txt`, three captures (incoming, populated counter, fixed-sender review), correct local exchange labels/amounts, existing actions present and tappable, hand/panel separation, sender-only counter selection, Edit retention, close/cancel, stable board/mount and no publication. Source review must confirm Core eligibility/callbacks/protocol unchanged and preview-only gating. Native build via harness, diff/doc checks, screenshot inspection and simulator cleanup. Initial attempt plus one diagnosed corrective retry. New group has two visual rounds; stop for owner judgment, no fresh final review/completion gate yet. No new reliability/device acceptance or multi-resource edge-case coverage claim.

Initial native route passed all assertions and all three captures were inspected. Visual diagnosis: the adaptive resource grid reserves two columns even for one item, leaving a single card off-center below its heading. Correct the grid to one column for a single resource and up to two for multiple resources. Run the same frozen route once more for the bounded visual correction; no new flow or behavioral scope. Counter's final review currently shows only the fixed sender and lacks an exchange recap; retain for owner critique rather than silently redesigning that step.

Final incoming/counter proof: `output/trading-incoming-review-final/run-manifest.txt` records the bounded corrective route passed with matching built/installed extension hashes. Inspected all three final attachments: `7E862A09-9CB3-41C9-8711-D4D3C212C6F1.png` (incoming), `EFCF2045-8E5E-4536-9856-4AFEC9E82237.png` (counter editor), and `96572AAB-19D2-486C-BD85-B806C3134573.png` (fixed-sender review). Single-resource cards now center beneath their headings. The shared panel viewport extracts existing reservation/scroll behavior; incoming presentation is DEBUG-gated and uses canonical offer data and existing responder callbacks. No response or counter was sent. Waiting-player shell integration and the review exchange recap remain outside this preview. Simulator shutdown verified with no booted devices and Simulator app not running. Final `make doc-freshness` and `git diff --check` passed. QA and this plan updated; production product/design/architecture owner docs intentionally unchanged, with no historical cleanup. Owner judgment remains pending; fresh review and completion gate remain deferred at the declared checkpoint.
