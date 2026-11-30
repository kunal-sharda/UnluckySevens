# Lobby tabletop visual checkpoint

## Purpose and Outcome
Show a native preview of the proposed lobby using production board/robber rendering and theme assets. User wants less wood/gold, centered Unlucky Sevens on the expanded lobby, Tutorial and Settings side by side below Start Game, and the existing compact Open Lobby entrance. No shipping redesign is approved yet.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Exact proof for the paired-footer revision: one isolated iPhone `testLobbyTabletopMotionPreview` route seeded `lobby-ready`, retaining one screenshot. Assert Tutorial and Settings share a row below Start, are hittable, do not overlap and retain at least 44-point height; inspect centered title, visible Player Record, ocean, tags and footer. Motion is unchanged and uses the prior video evidence. Source/layout scan, `git diff --check`, and `make doc-freshness`. Canonical generation; one attempt plus at most one diagnosed correction, then stop/report. No entrance or production acceptance claims.
- After the capture, continue the user's grouped screen critique using existing atlas/PDF screenshots; do not expand into production integration.

## Context and Boundaries
[Design](../../../DESIGN.md) owns current production visual language; [QA](../../quality/qa.md) owns harness execution. Reuse native table, board, robber, SF Symbols and theme colors. Keep all candidate layout behind DEBUG and an explicit opt-in. Other dirty files belong to concurrent work and must not be staged or reverted. Animation replay/tap-to-settle is a requested follow-up, not implemented by this composition preview; Open Lobby retains its real action.

## Plan of Work
1. Add a DEBUG-only lobby composition and opt-in harness route.
2. Capture the current expanded ready-lobby revision with real components; retain earlier comparisons and compact entrance proof separately.
3. Present the native image/video and wait for owner feedback.

## Approval Gate
User judges the latest native revision. The explicit paired Tutorial/Settings request authorizes the bounded round in Execution Settings and then continuation to the next critique group. Stop before productionization, fresh review or completion gate while final acceptance is pending.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| LOB-001 | mechanical | user; repo boundary | DEBUG-only footer rearrangement; retain native ocean/art/tags/title/hops | Source inspection; harness build | file:MessagesExtension/Sources/Developer/LobbyTabletopPreviewView.swift; artifact:output/lobby-paired-footer-preview | pass | Canonical harness build and source scan passed; callbacks retained |
| LOB-002 | observable | user | Tutorial and Settings adjacent below Start, accessible and nonoverlapping; centered title and retained board | testLobbyTabletopMotionPreview; inspect screenshot | artifact:output/lobby-paired-footer-preview | pass | Native row alignment, separation, hittability, 44-point heights and footer assertions passed; screenshot inspected |
| LOB-003 | judgment | user | Owner accepts less ornamental native composition | User screenshot feedback | report:pending | pending | Approval gate |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | Deferred until approval and productionization |
| product-ux | yes | pending | Deferred until approval and productionization |
<!-- fresh-review:end -->

## Living Record
### Current direction
User clarified that all player and join/+ backgrounds should share a slightly off-white face, not white lettering. Remove the title wrapper. “Pop” means visual emphasis, not a raised or extruded board. The user rejected replacing the ocean with felt. Restore the native blue ocean, applying only a translucent dark blue tint to deepen and slightly desaturate it; keep the hex artwork flat and unchanged. Keep the original wood Start; place matching subtle Tutorial and Settings buttons side by side beneath it, moving Settings out of the header. Keep Player Record at upper left.

Slow the six little hops per direction to 0.9 seconds each in a sixteen-second cycle; use eased horizontal travel and smooth low lift, retaining eight-point height. The isolated ornament may update at 60 Hz without invalidating the board. The recording hold becomes eighteen seconds.

Preserve the square table, centered warm New York serif title, visible Player Record and paired Tutorial/Settings beneath Start. The earlier stretched table, single large leap, cream Start and title wrapper were rejected. Serif branding remains a DEBUG experiment; production DESIGN owns the SF-only contract until acceptance/integration.

### Boundaries and retained findings
Start Game and name editing are visual-only in this checkpoint. The requested fresh-entrance replay/tap-to-skip policy is still deferred; Open Lobby must retain its actual open action. No rules, transport, publication or production host behavior changes are included.

An initial animation attempt stayed still behind a scene-phase gate. After consulting exact Apple [scenePhase](https://developer.apple.com/documentation/swiftui/environmentvalues/scenephase), [onAppear](https://developer.apple.com/documentation/swiftui/view/onappear(perform:)) and [onDisappear](https://developer.apple.com/documentation/swiftui/view/ondisappear(perform:)) contracts, this local ornament starts on appearance and pauses on disappearance, subsequent inactive scene transitions or Reduce Motion. No undocumented-platform claim or repo-wide workaround was made. Runtime system-setting/lifecycle acceptance remains deferred.

Earlier native A/B, serif-title and framed-title captures passed their scoped build/layout checks. The original compact capture passed in `output/lobby-tabletop-preview-round1-attempt3`; a subsequent entrance journey stalled in `output/lobby-tabletop-preview-round2` and stopped at its retry budget. Later user-authorized rounds seed the ready lobby directly and do not claim to fix that journey. Early inherited accessibility-size and propagated root-identifier failures were exploratory, not final evidence.

The prior large-leap capture `output/lobby-cross-table-preview` passed mechanical/observable proof but was rejected in user judgment. Its button contrast targeted the wrong controls. Do not treat that appearance as approved. Prior frame/lettering evidence remains in `output/lobby-framed-title-preview` and `output/lobby-proportions-preview`.

## Validation and Outcome
Paired-footer revision passed the first canonical target-only iPhone capture under `output/lobby-paired-footer-preview`, using `UI_SCREENSHOT_CONTENT_SIZE=large`, device `DECD82B7-69B6-4343-B201-01797C544C6A`, and `scripts/ui-screenshot-catalog-lobby-motion-preview.txt`. Inspected `attachments/testLobbyTabletopMotionPreview/5A5D9C07-FCAD-4242-82F9-67B7950B8782.png`. Native assertions prove the shared Tutorial/Settings row, separate hittable controls at least 44 points tall, centered title and bottom proximity. Source/layout scan and whitespace checks passed. No new motion recording was needed; prior ocean video remains the unchanged animation evidence. Harness restored accessibility-medium text size; simulator shutdown and absence of Simulator GUI were verified. `make doc-freshness` passed.

User asked to move on to the next logical screen group after this bounded adjustment. Production integration remains outside the current critique task. Next discussion uses the existing iPhone PDF screens 6–9: Settings, Rules (top and scrolled), and standalone Strategy. These are existing catalog screenshots, not freshly rebuilt screens. Initial critique: Settings uses more vertical space than its content warrants; Rules is dense prose with oversized navigation chrome; Strategy is easier to scan but its paper surface differs from the other two. Candidate direction for discussion only: compact Settings, shorter Rules sections, consistent reference-sheet styling. That note did not authorize changes. The subsequent user request to capture current Settings and improve all three surfaces is now tracked in [Utility reference preview](utility-reference-preview.md).

### Retained ocean correction evidence
Ocean-restoration correction passed the first canonical harness attempt under `output/lobby-blue-ocean-preview` with `UI_SCREENSHOT_RECORD_VIDEO=1`, `UI_SCREENSHOT_CONTENT_SIZE=large`, isolated device `DECD82B7-69B6-4343-B201-01797C544C6A`, and `scripts/ui-screenshot-catalog-lobby-motion-preview.txt`. Title/control/footer assertions passed. Inspected `attachments/testLobbyTabletopMotionPreview/F96C436C-03E0-435B-83AB-42E397374405.png` and decoded `review/export-check/frame-1.png` from the eighteen-second normal-speed `review/lobby-hopping-preview.mp4`.

Ocean sample RGB is now (17, 83, 98), visibly blue and distinct from the surrounding felt (31, 47, 37). Sampled name/+ faces and native sheep/wheat artwork exactly match the prior capture; the correction does not alter the animation implementation. Source/layout scan, whitespace checks and `make doc-freshness` passed. The harness restored accessibility-medium text size; simulator shutdown and absence of Simulator GUI were verified.

 Previous `output/lobby-quiet-board-preview` passed mechanical capture but was rejected by the user because the ocean had become felt. Do not treat that visual direction as approved. Its matching face colors and slower-hop implementation are retained.

This plan owns the correction, execution evidence and next critique grouping. QA now documents the paired footer assertion; its eighteen-second recording hold is unchanged. Production DESIGN, product specs, architecture, decisions and README intentionally remain unchanged at the DEBUG checkpoint. No historical owner-doc cleanup is needed. Doc freshness and simulator/app cleanup passed; QA and this active plan are the only affected documentation owners. No productionization, fresh review or completion gate runs before owner acceptance.
