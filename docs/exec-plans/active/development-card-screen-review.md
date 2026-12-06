# Development-card screen review and ticket reconciliation

## Purpose and Outcome
Owner requests the next real-app screen group and a review of relevant tickets, including progress from the selected UI work. Start with Beta 1.2 and consider adjacent milestones only for existing UX/correctness, not new feature scope. No GitHub edits or closures requested.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: capture current production components for owner critique before choosing any design changes.

## Plan of Work and Locked Proof
Read current open repository issues and relevant closed baselines. Add two captures to the existing canonical Dev purchase journey: purchase confirmation, accepted new-card timing, then owned cards with held/new/playable presentation. Run only that route with ordinary layout flags absent; three captures maximum. Inspect all images. One diagnosed retry maximum. No product changes, new feature work, broader phase/accessibility matrix, network delivery or release acceptance. Preserve unrelated build-guide edits. Run diff/doc checks, shut down task simulator, commit/push harness/docs and stop for critique; no final review/completion gate while visual approval is pending.

## Approval Gate
Owner critiques the three screens before redesign. Existing acceptance of earlier Dev tutorials does not authorize a new visual direction.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| DEV-REVIEW-001 | observable | owner; #13/#14/#55 | Show current purchase, new-card timing and owned-card screens with preserved canonical behavior | Existing production purchase harness; inspect three captures | report:development-card-screen-review-native | pass | Purchase revision/resource/new-Knight changes verified; all three captures inspected |
| DEV-REVIEW-002 | mechanical | owner | Map relevant current tickets and previous progress without unsupported closure | Live GitHub readback and existing source/evidence | report:ticket-audit-2026-12-05 | pass | All 47 open issues read; relevant requirements mapped below |
| DEV-REVIEW-003 | judgment | owner | Review screens before changing their design | Owner critique | report:pending | pending | This slice delivers the comparison |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | Deferred until approved implementation |
| product-ux | yes | pending | Owner visual checkpoint first |
<!-- fresh-review:end -->

## Ticket Audit — 2026-12-05
Live GitHub connector issue search read open and closed issues for kunal-sharda/UnluckySevens. Milestone 2 is Beta 1.2; issue bodies and existing kickoff agree. Milestone-list endpoint is not exposed by the connector; no milestone membership changes made.

Current Dev group: #14 owns purchase→owned inventory→playability/timing; #13 owns canonical costs and unavailable purchase explanation; #55 owns optional teaching/preferences and uncoached discovery evidence; #22 owns cross-cutting non-color/accessibility validation. #50 (Beta 1.1) is relevant to passive VP/winning wording and secrecy, but local winner repair predates this pass and distributed winner agreement remains separate. #16 (Road Building) is closed: retain its atomic two-road contract in the later card-action group. No auto-discard, dramatic events, profiles/accounts or new curriculum added to this review.

Progress from commits 95691e4, de0c4ba and a98c1f0 and their linked local evidence:

| Ticket | Concrete progress | Still open / limit |
| --- | --- | --- |
| #19 public standings / #42 identity | Approved wooden corner tabs, names/avatars, muted score circles, local/current distinction, tap details, private local score and shared phase layout integrated; four-player and six-seat fixture evidence | Compact/large-text/localization and color-independent piece ownership coverage; six-seat fixture is not expansion gameplay |
| #13 costs | Read-only canonical costs/VP reference separated from executable-only Build; forced-phase access, cancellation and chooser/publication verified | Full unavailable Dev/mixed availability/accessibility matrix. Body still requests disabled Build rows: reconcile to owner's later separate-reference decision before closure |
| #26 reference / #55 tips | Rules/settings/help integrated, standalone Strategy removed by owner, costs/awards/original Dev totals accessible without losing table state; preference/navigation proof | #26 still mentions Strategy and old topology; reconcile wording. #55 requires uncoached discovery evidence; optional controls practice #25 is not delivered by this pass |
| #3 visual regressions | 17 clean production-layout native journeys, model/Release proof, inspected captures and board/state invariance | Broader transcript/device/large-text matrix remains |
| #47 trade symptoms / #11 acceptance | Recipient/counter editing and cancellation plus real offer/accept/maritime local publication checks; hand counts and tap paths exercised | Supporting regression evidence only; intermittent field trigger/affected-device and connected-account proof not established |
| #15 lifecycle access | Restored Game Information entry beside Settings while End Turn appears; native details/return route verified | Full bubble-bound lifecycle/device matrix remains |
| #22 accessibility | Full-name/score accessible labels, resource symbols and qualitative Bank VoiceOver restored | No claim of color-vision simulation, large-text matrix or human accessibility audit |

Closed #51 already owns the Bank bars/trade quantities baseline; this pass preserves and restores accessibility around it rather than claiming a newly closed ticket. #33 editable profiles and #38 history hardening are not completed by avatar placeholders or displaying existing saved-device win rate. No newly closed ticket is justified by this review alone. User-approved later decisions supersede stale issue presentation wording, but remaining correctness/accessibility criteria still apply.

## Validation and Outcome
Initial native route passed with three inspected captures in output/development-card-screen-review: B40811B5… purchase, 76564A7B… new Knight, 400DC9F5… owned cards. Before/after evidence records revision9→10, one sheep/wheat/ore spent and one new Knight added; inspecting/dismissing does not play a card. No retry used. Task simulator shut down and Simulator closed. QA owns the recurring ticket-check workflow; product/architecture/design owner docs intentionally unchanged until a new direction is selected. No historical cleanup needed; no GitHub writes/closures.

Critique observations for owner: purchase panel mixes confirmation with verbose Bank teaching; the new-card modal repeats timing guidance and retains the old Hand→Dev Cards navigation wording despite the persistent hand. Its preference footer is cramped against Got it. Owned-card stacks rely on outline/dimming and can simultaneously display New and a playable outline when old/new copies coexist; passive VP appears disabled rather than explained. These are presentation findings, not permission to change rules or broaden this round.

Fixture limitation: the default turn fixture seeds award owners (UXTestFixture.makeState defaults), and TurnReducer recomputes awards on the accepted action. The displayed scores therefore normalize from 7/4 to 5/2 across this test purchase. This is not presented as a real-game scoring regression or new acceptance evidence for #50; no fixture/rules scope was added.

Owner visual critique remains pending; final fresh reviews/completion gate intentionally deferred. Diff/doc-freshness checks pass before delivery.

Follow-up 2026-12-05: owner subsequently authorized GitHub reconciliation and evidence-backed closure. The separate lightweight tracking slice in [ticket-progress-reconciliation.md](ticket-progress-reconciliation.md) updates 19 issue bodies, including Beta 1.1 implementation/device handoff and this UI pass. No issue meets all remaining closure criteria; none closed. Earlier "no GitHub writes requested" statements describe the initial capture checkpoint only. Dev visual approval remains pending and no new product implementation is authorized by the tracking pass.

## Approved preview round — 2026-12-05
Owner requests a native visual trial before proceeding: clarify Bank toggles both resource/Dev supply using approximate thirds, omit empty-dot explanation, point to Dev types in Build Costs; reduce new-card repetition; owned cards show explicit playable/new status and full-strength passive “2 hidden VP” without “Already counted”. Standard/checkpointed posture remains. Implement behind a DEBUG-only devCardsPolishPreview flag; preserve current production routing pending approval. Reuse real components/canonical models without rules or private-data changes. Exact proof: existing buy/timing/owned journey (three captures), canonical publication/no-play assertions and spacing inspection, at most one diagnosed correction/rerun. No broader phase/a11y matrix, fresh review or completion gate before visual approval. Clean simulator and commit/push preview after scoped doc/diff checks. #13/#14/#55 remain open.

Preview attempt1 passes buy/inspect/no-play assertions. Inspected three captures show a retained larger system content size, including pre-existing header/Bank/footer truncation and tall tips. This is not accepted as the normal-size comparison. Use the one allowed correction with UI_SCREENSHOT_CONTENT_SIZE=large (ordinary system default) and the same journey; no product workaround or broader accessibility run. Retain attempt1 as diagnostic evidence for #22, not accessibility approval. Generation initially failed on sandbox cache creation before compilation; permitted escalation generated/built successfully.

Preview attempt2 passes at explicit standard large text size. Inspected native attachments in output/dev-card-polish-preview-normal: F9971DD6… owned, 7EC16146… purchase, 9D8B883E… new Knight. All five card identities/statuses fit; Knight shows 1 playable/1 new on separate lines; full-strength passive VP reads 2 hidden VP without action outline or Already counted. Shortened purchase guidance names both supplies, approximate thirds and Build Costs. New-card explanation preserves next-turn/one-action/before-or-after-roll timing while removing obsolete breadcrumb; 12pt separates Got it and preferences. Board and footer source geometry unchanged. Purchase evidence still rev9→10 with sheep/wheat/ore5→4 and one new Knight; opening/dismissing/owned inspection changes no game state. Existing fixture award-normalization limitation above still applies.

Native preview is behind uls.debug.devCardsPolishPreview, enabled only by explicit UI_SCREENSHOT_DEV_POLISH_PREVIEW=1 and cleared on other catalog runs. Production owner docs intentionally unchanged pending visual approval. Fixed-size owned-row typography is preview-only; accessibility/compact proof and hardening remain #14/#22 acceptance. Layout detector reports no findings (not native visual proof), bash syntax/diff/doc checks pass. No third run or new scope. Fresh review/completion gate deferred at the requested visual checkpoint. No historical cleanup.

Cleanup verified: task simulator DECD82B7-69B6-4343-B201-01797C544C6A is Shutdown; Simulator process absent. Only the three Dev component files, preview flag harness and this plan are staged; unrelated build-guide work is preserved.

## Owner follow-up: fitted Dev row and opened Bank — 2026-12-05
Owner requests replacing the long new-card explanation with a single effect sentence for each kind, retaining timing subtitle, fitting the owned row into the existing slot, and showing Bank supply/overlap. Prior screenshot pixel comparison found identical ocean bounds (59,652)–(1146,2111) and pixel-identical board crop before/after; the preview row itself grew to 98pt inside a 72–76pt slot. Keep board/ocean/hand-zone geometry fixed. Standard/checkpointed preview continues. Exact proof: one native journey with three captures (Bank revealed before buying, new-card effect, owned cards), canonical no-action-on-inspection assertions, board-frame invariance across Bank/owned states, inspection of indicator visibility. Start at explicit standard large text; one diagnosed correction/rerun maximum. Reuse #13/#14/#55; closed #51 remains the coarse-supply baseline, not a new closure. Do not expose exact public Bank/deck counts. No full accessibility matrix or production promotion before approval.

Follow-up attempt1 passed all canonical and board-frame assertions. Three screenshots inspected: Bank indicators are present, but the first four groups have less than 1pt clearance at their occluding neighbor; hand counts are unobscured. Owned preview shrank from 98 to 76pt and clears the ocean/footer visually. Use the one bounded correction to fit the minimum 72pt slot exactly (24pt art +24pt name +20pt status +4pt gaps) and shift resource supply marks left3pt inside their exposed card area. Bank adjustment is DEBUG-preview-only and does not change supply semantics, counts, public rail width or Dev indicator placement. Rerun same three-capture route; no extra device/state matrix.

Follow-up final attempt2 passes. Inspected output/dev-bank-spacing-final native attachments: AAB951BC… Bank, 0162B996… owned cards, 289C5DDD… Knight effect. All resource/Dev supply marks are unobscured with inset margin; private hand numbers remain separate and visible. Bank remains coarse thirds, with no exact public count added. Owned content is 72pt and clears ocean/footer; art/statuses are smaller, awaiting owner visual judgment. Bank toggle and owned-card inspection preserve the exact measured board frame and canonical state; accepted purchase remains rev9→10 with expected resource/new-Knight changes. No third run. Preview-only typography/accessibility limitations remain under #14/#22. Detector/diff/doc checks pass; active review plan updated, production design/product/architecture/QA facts intentionally unchanged pending approval. No historical cleanup; fresh review/completion gate deferred at the visual checkpoint.

Final follow-up cleanup verified: target simulator Shutdown, Simulator process absent. Commit/push only three preview components, the focused UI harness update and this plan; preserve unrelated build-guide changes.

## Portrait cards and staged teaching — owner follow-up
Owner rejects square owned-card props, requests restoring portrait proportions, slight downward placement and a compact ready/new status on one line. Keep board and ocean dimensions unchanged. First-purchase general guidance versus per-kind/every-purchase effect cadence is awaiting the concise owner clarification. Independent settled visual work proceeds under standard/checkpointed posture: 34×40 portrait cards, 24pt name, 12pt status and two 2pt gaps (80pt content), offset down4pt so its top matches the prior centered72pt row. Bottom requires 8pt more room; inspect footer clearance and do not claim a literal72pt fit. Status uses “1 ready · 1 new”, no parentheses, derived only from existing canonical status. Exact proof: same Bank/new/owned native journey with board invariance, standard large text, one diagnosed correction maximum; no cadence changes until answer. Preview only; final approval/review/gate deferred.

Portrait-ready attempt1 passes; three native attachments inspected in output/dev-portrait-ready-preview. Owned capture9D1C0E35… shows intact34×40 portrait cards, “1 ready · 1 new” without truncation, full-strength2 hidden VP, clear ocean/footer separation. Bank and Knight effect captures unchanged; canonical purchase/no-inspection-action and board-frame invariance assertions pass. No correction used. Doc/diff checks pass. Existing AppPreferences tracks actionCardTiming as one category shared by action types, not per-type seen history; the requested first-purchase/general versus per-new-type cadence is genuinely new behavior and remains pending owner clarification, not implemented by this layout slice. No cadence/source changes or new preferences were made. Active plan updated; production owner docs intentionally unchanged at the visual checkpoint; no historical cleanup. Fresh review/completion gate deferred until approval.

Portrait-ready cleanup: target simulator Shutdown and Simulator process absent. Preserve unrelated build-guide edits; commit/push only the owned prop and this review plan.

## Approved integration — 2026-12-05
Owner approved the portrait/ready-line direction and requested production integration, count-extreme checks, and no VP timing labels. The prior preview/clarification checkpoint is superseded by [Dev teaching integration](dev-card-teaching-integration.md), which owns the standard/direct cadence, count, native capture and review proof. Earlier preview evidence remains historical.

## Monopoly / Year of Plenty capture checkpoint — 2026-12-06
Owner requests current screens before critique. Standard profile, checkpointed posture; no production design change. Locked proof: two native capture journeys on turn-after-roll, three screenshots total (Monopoly selected, Year of Plenty empty and two selected), unchanged canonical evidence, enabled confirmation after selection; never publish either draft. Align stale playable-card harness helper with approved persistent hand and accessible card buttons. Initial run plus one diagnosed retry, serial canonical catalog runner; inspect all three images, doc-freshness/diff checks, commit/push scoped harness and plan, then shut down simulator. Approval and production reviews remain pending; no completion claim or completion gate for this visual checkpoint. Owner product/design/architecture docs intentionally unchanged.

Capture result: both native journeys passed on the initial run, with three inspected PNGs under `output/dev-resource-screen-review/attachments/`. Canonical evidence stayed unchanged and selected drafts enabled confirmation. Current UI shows truncated play labels, faint resource faces, bank counts prominent during Monopoly, and the normal footer/End turn still present during choice. These are observations for owner critique, not newly authorized implementation. This capture does not prove publication or connected-device delivery. `make doc-freshness` and `git diff --check` passed. No Tier 1 facts changed, no historical cleanup needed; only this active plan and screenshot harness changed. Completion/review gates remain deferred at the visual checkpoint.
