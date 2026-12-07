# Dimmed steal-card animation preview

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: new high-judgment interactive motion surface needs native visual approval before publication/lifecycle integration.

## Purpose and Scope
Owner requests the same dimmed face-down card-pick, random resource reveal and transfer toward hand for Knight and seven steals. Build a DEBUG-only native comparison with shared real resource-card art, real fixture hands and Core-selected resource. Choices do not map to resources or affect RNG. Only selected card reveals. No game state publication, opponent inventory inspection or actual resource transfer in preview. Normal production flows stay unchanged pending approval.

## Approval Gate and Locked Proof
Show owner up to three screenshots (seven fan, seven reveal, Knight reveal) plus native motion recording. Two capture journeys, unchanged canonical fingerprint throughout, repeat selection disabled, final animation state reached; no real send. Initial plus one diagnosed retry maximum. Inspect images and a short native recording segment. Reduced Motion/Skip Animation branches source-reviewed at this preview boundary, no full accessibility matrix. Do not run fresh completion reviews or completion gate before visual approval. Run doc/diff checks, scoped commit/push, simulator cleanup. Rule/publication/lifecycle integration is next approved slice, not implied by prototype. Existing #14 Dev lifecycle/#15 lifecycle and robbery coverage retain remaining acceptance, no ticket closure.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| STEAL-001 | mechanical | owner | DEBUG preview only, canonical RNG, no publication/private opponent faces | Source and native build | DEBUG source and both initial native builds/journeys | passed | No publication or opponent resource-face inspection |
| STEAL-002 | observable | owner | Pick/reveal/transfer sequence and unchanged state in both routes | Two native journeys and video | output/steal-animation-preview; output/knight-steal-animation-final | partial | Both initial journeys pass; final shared brightness correction passes Knight; seven correction blocked before interaction by host expansion timeout |
| STEAL-003 | judgment | owner | Dimmed tabletop with restrained readable fan and reveal | Three native images and recording | Native fan/reveal and output/knight-steal-animation-final/steal-preview.mp4 | pending | Awaiting owner checkpoint |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | Deferred until approved integration |
| product-ux | yes | pending | Owner visual checkpoint first |
<!-- fresh-review:end -->

## Living Record
Production DESIGN/ui-flows/rules/architecture intentionally unaffected until preview approval. Active plan owns temporary preview decisions; no historical cleanup. Preserve unrelated build-guide dirty files. Assets are reused; no new binary assets.

Live ticket check: #61 is the adjacent event-choreography idea (pre-public), now narrowed by this explicit owner request to private Knight/seven card selection; no broader dramatic events imported. #18/#59 own production/catch-up attribution and replay, not immediate steal UX; #17 prohibits stolen-resource disclosure in public transcript. #9 excludes immediate stolen cards and #45 is an optional rule variant, both out of scope. No issue closure or milestone expansion.
Preview composition: up to five selectable backs represent the randomized choice, one for a one-card hand; positions never map to resource types. Selected resource comes from an isolated Core reducer result after tap, no opponent faces read by the presentation. Prototype transfer visually approaches hand but does not alter real counts. Production must commit exactly once, handle failures/reopen/zero-card/single-victim cases, private reveal and canonical receipt before acceptance.

Initial both native routes pass, including reveal/finish/state invariance. Inspected fan/reveal and native recording frames: disabled PlainButtonStyle fades selected resource throughout reveal (not just transfer). Single bounded correction: identity card ButtonStyle retains full-opacity art while button remains disabled to block repeat picks. Same two routes/three images/video rerun; no scope expansion.
Seven correction run stopped at prepareExpandedScreenshot host-expansion wait (line7873) before picking, same recurring harness instability as result review. No further seven retries. Its original journey passed but revealed-card brightness was not accepted. Run only Knight's remaining correction attempt to verify the identical shared component and capture final motion; do not claim both final routes pass. Keep failed evidence separate.

Final Knight correction passes pick/reveal/finish, disabled-repeat and unchanged-fingerprint assertions. Inspected final recording fan and finished state and opaque reveal screenshot; trimmed nine-second native clip for owner. Seven final correction remains unverified after host harness failure, retry budget exhausted. Reduced Motion/Skip branches source-reviewed only. Production integration, accessibility matrix and fresh reviews remain behind visual approval.
