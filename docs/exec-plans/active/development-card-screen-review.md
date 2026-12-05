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
