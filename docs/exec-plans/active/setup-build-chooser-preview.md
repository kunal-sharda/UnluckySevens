# Setup and Build piece chooser comparison

## Purpose and Outcome
Show the proposed interaction in native Messages: setup begins with the same-style Build chooser already open, settlement active then road active, beside the normal-turn Build chooser. User clarified that the ocean is the draggable/zoomable play area and must retain its footprint. The concern is inconsistent meaning and placement of bottom piece props.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: user requested “show me what that means”; this authorizes a visual comparison, not production replacement.
- Locked proof: one isolated iPhone canonical DEBUG route, three screenshots (settlement, road, normal Build). Verify selected/queued states, enabled active piece, no publication from preview selection, stable setup board frame, chooser above stable Build dock. First attempt plus one diagnosed correction; two visual feedback rounds maximum. No iPad, release, multiplayer or broader gameplay acceptance in this checkpoint.

## Context and Boundaries
[DESIGN](../../../DESIGN.md) and [UI flows](../../product-specs/ui-flows.md) own current behavior. Existing setup props are passive progress indicators; normal Build opens a separate actionable spread. Reuse native piece art, typography and model data in an opt-in DEBUG comparison. Preserve board/camera, Core setup order, real placement/publish path and all existing production defaults. Preview-only active setup selection reflects the already-current Core step; it does not invent legal choices or publish a move. Keep unrelated build-guide edits intact. Prior lobby verification gaps remain in their own plan and are not reopened here.

## Plan of Work
1. Add a DEBUG shared chooser comparison and setup Build anchor, with setup automatically open.
2. Capture three representative states using existing fixture helpers; inspect one batch, at most one correction.
3. Show images for owner judgment, record scoped evidence, commit/push preview, clean up simulator and pause before integration.

## Approval Gate
User is the visual authority. Stop after presenting the comparison. No production integration, automatic fresh review or completion gate while approval is pending.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| CHOOSE-001 | mechanical | user; QA | Opt-in DEBUG comparison using actual assets/models; production rules/layout unchanged | Source diff; canonical preview build | report:setup-chooser-preview-native-build; report:source-diff | pass | New chooser/dock are DEBUG-only and opt-in; ordinary paths remain intact |
| CHOOSE-002 | observable | user | Three inspected states, stable board, active/queued pieces and shared chooser placement | One bounded canonical capture route | report:setup-chooser-preview-first-attempt; report:three-images-inspected | pass | Native assertions and all three captures passed first attempt |
| CHOOSE-003 | judgment | user | Owner selects the direction before integration | Three-image comparison | report:pending | pending | Awaiting visual judgment |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | no | not-applicable | Deferred until owner-approved integration |
| product-ux | no | not-applicable | User owns this visual checkpoint |
<!-- fresh-review:end -->

## Living Record
Spatial direction: board remains primary and unchanged. Setup/Build choices share 76pt item slots and the same action-well height; Build remains at the normal dock anchor. Road and Settlement keep their normal chooser positions; setup omits City and costs. Active setup piece shows selection; other piece is queued or placed. All original production paths remain behind the default-off preview flag.

## Validation and Outcome
First isolated iPhone attempt passed in `output/setup-chooser-preview` using `scripts/ui-screenshot-catalog-setup-chooser-preview.txt`, device `DECD82B7-69B6-4343-B201-01797C544C6A`, normal large text size and canonical generation. Inspected all three native images, copied unchanged to `review/setup-settlement.png`, `review/setup-road.png`, and `review/normal-build.png` for presentation. Active and queued/placed states are clear, controls fit, the board retains its footprint, and Road/Settlement keep identical slot positions across setup and Build. The setup Build dock toggles the chooser; tapping the already-current setup piece leaves game evidence unchanged. This is a visual/selection comparison, not proof of changed placement or publication behavior.

Layout scans before/after returned no findings. Doc freshness and whitespace checks passed. QA and this active plan are updated; production DESIGN, PRODUCT, decisions, UI flows, architecture and rules/protocol owners remain intentionally unchanged at the visual checkpoint. No historical cleanup is needed. No fresh review, completion gate, production integration or wider device/motion validation runs while selection is pending. The task simulator was shut down and Simulator-app absence verified. Preserve unrelated build-guide files and existing lobby verification gaps. Preview commit/push is scoped to this comparison only.
