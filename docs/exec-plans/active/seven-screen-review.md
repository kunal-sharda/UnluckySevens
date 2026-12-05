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
