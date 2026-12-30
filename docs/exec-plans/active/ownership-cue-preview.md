# Ownership cue preview (#22)

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: [audit](color-blind-accessibility-audit.md) calls for non-color cues. Visual direction needs owner review.
- Approval gate: approved for an off-by-default Settings toggle only.

## Locked proof
DEBUG-only four-player fixture with matching marks on pieces and tabs. Inspect one iPhone 17 Large capture and check seat labels, public identity and no state change. One initial run and one diagnosed correction. Preserve visual hierarchy, ordinary production state and hit targets. No fresh review or gate before approval. Broader #22 includes transcript, preference, simulation, contrast and human checks.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| MARK-001 | observable | #22 | Compare four owners on board and tabs | testOwnershipCuePreview and screenshot | report:ownership3 | pass | DEBUG only |
| MARK-002 | judgment | owner | Visual direction approved | owner review | report:owner-opt-in | pass | Approved as optional |
| MARK-003 | mechanical | owner | Default off, local persistence and matching marks after changes on same scene | AppPreferencesTests, GameBoardSceneTests | report:color22unit | pass | Device preference |
| MARK-004 | observable | owner | Toggle from Settings and return with unchanged state and board | testOwnershipCuePreview, testUtilitySettingsIntegration | report:color22-live | pass | Inspect default, enabled and restored state |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:color-review-2026-12-30 |
| product-ux | yes | pass | report:color-review-2026-12-30 |
<!-- fresh-review:end -->

Attempt 1 failed at compile time, before any simulator or test attachments. The dedicated fixture needs Foundation for its DEBUG preference lookup. Add the missing import and retry the same fixture.

Visual round 1 passed its harness but the default layout supplied no free first candidate for the fourth seat. Only three symbols appeared on pieces. For round 2, explicitly select a vacant pair of adjoining edges and give their outer endpoints to different owners. Require all four owners before accepting the fixture. Same isolated route and proof. No expansion or production changes.

Round 2 passed testOwnershipCuePreview. Installed and built extension hashes match. Native inspection confirms a circle, triangle, square and cross on tabs and pieces, including the two Alex tabs and touching blue and orange roads. Canonical state unchanged. This only demonstrates placement. Small marks still require owner feedback, contrast and human evaluation. Approval remains pending. QA and product owners unchanged for DEBUG comparison. No full gate or fresh production review at this checkpoint.

### Approved implementation · 2026-12-30
Owner approved #3 and requested Color Blind Mode off by default in Settings. Standard validation, approved checkpoint. Change only local live player tabs and road and structure layers. Keep shared bubble output independent of the sender’s preferences. Lock proof to MARK-003 and MARK-004 on iPhone 17 Large, inspected Settings and live states, one diagnosed correction per failed route, fresh review, doc freshness, diff check and completion gate. Preserve separate #22 audit obligations.

The 20 preference and 23 SpriteKit tests passed, including recreation of preferences and invalidating both cached piece layers on the same scene. On iPhone 17 at Large the ownership route passed with matching build and install hashes. Inspected enabled, disabled and Settings images. The two Alex tabs use different symbols, the matching pieces include adjacent roads and the disabled board restores plain colors. The harness verified each accessibility value, mount and canonical evidence. Local-only scope keeps the shared image renderer unchanged.

testUtilitySettingsIntegration also passed from the lobby including Tutorial Tips, Rules, Help and Privacy visibility. The earlier DEBUG-only and pending approval notes describe the preview stage and are superseded by the approved toggle. Broader #22 audit and device acceptance stay separate.

Independent constraint and product UX review passed MARK-001 through MARK-004. Both screenshots of Settings show the option between Skip animations and Tutorial pop-ups. The lobby retains visible Privacy Policy and shows off as expected. Simulator removed and cleanup verified. DESIGN, UI flows and QA updated. Core, protocol, decisions and historical audit unchanged.

The selected standard contract, doc freshness and whitespace passed. Global completion gate stopped before its build on the pre-existing plan validation errors and four unrelated iPad workbench files. Scoped builds and tests above passed.
