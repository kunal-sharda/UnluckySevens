# Ownership cue preview (#22)

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: [audit](color-blind-accessibility-audit.md) calls for non-color cues. Visual direction needs owner review.
- Approval gate: pending owner inspection of the native board before production and expanded proof.

## Locked proof
DEBUG-only four-player fixture with matching marks on pieces and tabs. Inspect one iPhone 17 Large capture and check seat labels, public identity and no state change. One initial run and one diagnosed correction. Preserve visual hierarchy, ordinary production state and hit targets. No fresh review or gate before approval. Broader #22 includes transcript, preference, simulation, contrast and human checks.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| MARK-001 | observable | #22 | Compare four owners on board and tabs | testOwnershipCuePreview and screenshot | report:ownership3 | pass | DEBUG only |
| MARK-002 | judgment | owner | Visual direction approved | owner review | report:pending | pending | Await review |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | report:pending |
| product-ux | yes | pending | report:pending |
<!-- fresh-review:end -->

Attempt 1 failed at compile time, before any simulator or test attachments. The dedicated fixture needs Foundation for its DEBUG preference lookup. Add the missing import and retry the same fixture.

Visual round 1 passed its harness but the default layout supplied no free first candidate for the fourth seat. Only three symbols appeared on pieces. For round 2, explicitly select a vacant pair of adjoining edges and give their outer endpoints to different owners. Require all four owners before accepting the fixture. Same isolated route and proof. No expansion or production changes.

Round 2 passed testOwnershipCuePreview. Installed and built extension hashes match. Native inspection confirms a circle, triangle, square and cross on tabs and pieces, including the two Alex tabs and touching blue and orange roads. Canonical state unchanged. This only demonstrates placement. Small marks still require owner feedback, contrast and human evaluation. Approval remains pending. QA and product owners unchanged for DEBUG comparison. No full gate or fresh production review at this checkpoint.
