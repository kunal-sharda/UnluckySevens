# Seven screen review

## Purpose and Outcome
Show the next logical UI group after the accepted trade review: exact-count discard, robber destination and adjacent-victim choice. Use actual native components and canonical UX Lab fixtures before proposing design changes. Owner flow: [Forced Seven](../../product-specs/ui-flows.md#forced-seven-discard-and-robber).

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: native UI critique needs observable evidence and owner judgment; this slice changes only capture infrastructure.

## Context and Boundaries
Continue the current corner-table DEBUG flag chain where supported; do not integrate it into forced phases or conceal existing inconsistencies. Preserve unrelated build-guide edits. No game action publication, Core/Transport changes, product redesign, productionization or reliability acceptance. Seed discard, movement and victim states separately; these are representative screens, not a played end-to-end seven.

## Plan of Work
Add one focused route/catalog, capture three states, inspect and present concise critique. Record proof and cleanup, commit/push the capture work, then stop for owner discussion.

## Approval Gate
At most three captures per round, two visual rounds. Owner selects changes after seeing the current screens. Fresh review and completion gate wait for a separately approved implementation/integration slice.

## Verification Contract and Fresh Review
Frozen proof: `scripts/ui-screenshot-catalog-seven-review.txt`, one native route through the existing canonical screenshot runner. Discard verifies exact-count progress, enabled confirmation, correction and no publication; movement/victim verify the current prompt and board presence without committing a move or steal. Check unchanged board frame between robber states, inspect all three images, run diff/doc checks and clean up the simulator. Initial attempt plus one diagnosed corrective retry; no adjacent suites or product work for harness issues.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| SEVEN-REVIEW-001 | observable | owner asks for next group | Show native discard, move and victim screens without publishing actions | Focused catalog; screenshot/source inspection | report:seven-screen-review | pass | Three native images inspected; discard selection/correction and no-publication checks passed, robber-stage board frame unchanged |
| SEVEN-REVIEW-002 | judgment | screen-group workflow | Owner critiques this group before redesign | Three screenshots and owner feedback | report:pending | pending | Visual checkpoint |
| SEVEN-REVIEW-003 | observable | owner requests consistent table throughout | Shared ocean/roster/compact bank no longer depend on local normal-turn actions; forced actions retain their controls and no End/Build | Source boundary inspection; forced-seven route and nonpublishing phase matrix | report:shared-table-phase-final; report:shared-table-review | pass | Phase matrix passed; first seven route proves shared roster/rack/hand and forced-action boundaries; later edits only address discard presentation and passive waiting |
| SEVEN-REVIEW-004 | observable | owner agrees discard feels strange | Discard uses selected-count badges on cards, minus controls and separate Confirm, preserving exact count/add/remove | Existing discard selection/correction assertions and native capture | report:shared-table-review-final | fail | Selected-card UI is visible and clipping removed, but Confirm is 0.75pt short of required bottom clearance; no further retry remains |
<!-- verification-contract:end -->

<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | Deferred to approved implementation slice |
| product-ux | yes | pending | Owner critique first |
| architecture | no | not-applicable | No runtime boundary changes |
| behavioral | no | not-applicable | No game behavior changes |
<!-- fresh-review:end -->

## Living Record
2026-12-04: Trading review accepted. Read current forced-seven contract, existing discard/robber capture routes and canonical fixtures. Locked this capture-only scope before edits. Source inspection confirms `usesBuildBowlPreview` is restricted to `isNormalPostRollActiveTurn`, so the forced phases retain their older composition even with current comparison flags. Capture this honestly; do not broaden the flag or redesign before owner critique.

## Validation and Outcome
Native route passed on its initial run; `output/seven-screen-review/run-manifest.txt` records matching built/installed hashes and route success. Inspected all three local scratch attachments: `EB1EB2E2-8A35-4C0F-859B-9992D0F5989E.png` (discard), `A23C5E85-6C2F-44A6-BA10-F9FFC2EAFEB5.png` (move), `B796047F-79A5-400F-922D-44ECD761E615.png` (victim). Native assertions prove exact-count selection/correction, current prompts, stable robber-stage board geometry and no publication. Simulator shut down, no booted devices and Simulator app not running. Diff/doc-freshness checks passed. QA and this plan own capture instructions/evidence; production product/design/architecture docs remain unchanged because no player-facing behavior is changed. No historical cleanup needed.

Visual findings for owner discussion: forced phases retain the older bank/Hand-button composition. Discard’s detached negative-count circles weaken the relationship between a selected quantity and its card; confirmation is alongside the hand. The victim instruction spans nearly the entire header. Movement/victim keep the same board frame and expose legal targets directly on the board. These are critique findings only; no UI redesign was performed. Owner judgment pending; fresh review/completion gate deferred at the visual checkpoint.

## Shared Table and Discard Comparison — 2026-12-04
Owner requests carrying the new table throughout and agrees that discard controls feel strange. Keep standard/checkpointed. Separate shared DEBUG layout eligibility from ordinary-turn action eligibility: corner roster, ocean geometry and compact bank apply across the game shell; phase-specific setup/pre-roll/end content and forced controls retain their contracts. Normal Build/Trade/End eligibility must not widen. Keep the resource hand visible during robber and passive waiting, replacing the legacy Hand prop; actionable discard replaces that hand with its selection editor. Discard preview uses the same count-on-card/minus-control language as Trade and a separate confirmation row. No rules/protocol/publication changes. This is an owner comparison, not a silent global production promotion of earlier previews.

Freeze proof before edits: existing seven route supplies exactly three captures and verifies selected-count correction, clear confirmation, new roster/rack/hand presence, no ordinary Build/End during forced actions, stable robber geometry and no publication. Add one noncapturing phase-continuity route through normal turn, waiting, incoming offer, pre-roll inspection, setup and game over to check shared roster/rack where applicable plus phase control boundaries. Build once through the canonical catalog runner, two isolated routes; initial attempt plus one diagnosed corrective retry, source/diff/doc/layout inspection, simulator cleanup. No adjacent behavioral suites, multiplayer delivery or full device matrix. Two visual rounds maximum; pause after showing the comparison. Production integration/fresh review/completion gate remain a later scoped slice.

Initial shared-table run: seven interaction assertions passed and all three images were inspected. Visual diagnosis showed the 190pt discard stack overflowed its 138pt reservation, colliding with the local tab and clipping Confirm. Phase continuity stopped at line 1347 in discard-wait: resolved mode is discard even when no local action exists, so the old waiting composer won over the persistent hand. Correct only these scoped defects: use a 144pt discard composition (52pt cards, 44pt remove targets and 44pt progress/Confirm row), reserve its actual height, preserve selected-card contrast, and route passive discard waiting to the shared read-only hand. Add explicit tab/hand and Confirm/bottom-clearance assertions. The same two-route catalog receives its one bounded corrective run; no broader tests or production scope.

Corrective seven run built successfully but stopped at the new bottom-clearance assertion: Confirm’s accessible/painted frame ends at y=848.75 against a required y<=848.0 (0.75pt short of the 12pt clearance). Inspected the retained diagnostic still: clipping is gone and selected cards retain contrast, but badge clearance from the local tab still deserves review. Do not weaken the assertion or claim this route passed. Its initial-plus-one budget is exhausted. The independent phase route never ran in that corrective catalog, so its one remaining corrective attempt runs separately on the unchanged source snapshot with no captures; this is not another discard retry. No further visual edits or capture round in this slice.

Final bounded outcome: the independent phase-continuity corrective route passed in `output/shared-table-phase-final` with matching built/installed hashes, covering normal turn, waiting, incoming offer open/close, passive discard waiting, pre-roll inspection, setup and game over. It confirms phase-specific Build/End restrictions and nonpublishing inspection. The latest discard still is diagnostic evidence in `output/shared-table-review-final/failures/testWoodCornerTabsSevenReview/simulator.png`; do not label it a passing capture. The first-run robber/victim images remain representative because their presentation was not changed in the correction. Shared layout is established only inside the DEBUG comparison. The discard clearance failure and visual badge/tab breathing room remain unfinished; no final integration claim. Both route retry budgets are exhausted.

Simulator shutdown verified no booted devices and Simulator app not running. Source/layout scan, diff check and doc-freshness passed; native builds passed, phase matrix passed, final seven route failed the documented footer bound. QA and this active plan updated; production product/design/architecture owner docs intentionally unchanged pending visual selection and integration, no historical cleanup. Preserve the five unrelated build-guide edits. Save this coherent preview with its explicit failed constraint; fresh reviewer/completion gate remain deferred.
