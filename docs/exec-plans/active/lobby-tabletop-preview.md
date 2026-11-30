# Lobby tabletop visual checkpoint

## Purpose and Outcome
Show a native preview of the proposed lobby using production board/robber rendering and theme assets. User wants less wood/gold, centered Unlucky Sevens on the expanded lobby, clearly visible top Settings, Tutorial below Start Game, and the existing compact Open Lobby entrance. No shipping redesign is approved yet.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Exact proof for the ocean-restoration correction: one isolated iPhone `testLobbyTabletopMotionPreview` route seeded `lobby-ready`, one screenshot and eighteen-second normal-speed video excerpt. Inspect visibly blue ocean (slightly deeper and less saturated), intact native tile artwork, and retained off-white tags/borderless title/small slow hops. Existing native title/control/footer assertions remain. Source/layout scan, `git diff --check`, and `make doc-freshness`. Canonical generation; one attempt plus at most one diagnosed correction, then stop/report. No entrance or production acceptance claims.

## Context and Boundaries
[Design](../../../DESIGN.md) owns current production visual language; [QA](../../quality/qa.md) owns harness execution. Reuse native table, board, robber, SF Symbols and theme colors. Keep all candidate layout behind DEBUG and an explicit opt-in. Other dirty files belong to concurrent work and must not be staged or reverted. Animation replay/tap-to-settle is a requested follow-up, not implemented by this composition preview; Open Lobby retains its real action.

## Plan of Work
1. Add a DEBUG-only lobby composition and opt-in harness route.
2. Capture the current expanded ready-lobby revision with real components; retain earlier comparisons and compact entrance proof separately.
3. Present the native image/video and wait for owner feedback.

## Approval Gate
User judges the latest native revision. The explicit ocean-restoration correction authorizes the bounded round in Execution Settings. Stop before productionization, fresh review or completion gate while final acceptance is pending.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| LOB-001 | mechanical | user; repo boundary | DEBUG-only blue ocean correction; retain native tiles, off-white faces, unboxed title, wood Start and slower low hops | Source inspection; harness build | file:MessagesExtension/Sources/Developer/LobbyTabletopPreviewView.swift; artifact:output/lobby-blue-ocean-preview | pass | Canonical build and source scan passed; source diff changes only ocean tint and helper naming |
| LOB-002 | observable | user | Clearly blue ocean with restrained darkening; intact tiles and retained composition/motion | testLobbyTabletopMotionPreview; inspect screenshot/video | artifact:output/lobby-blue-ocean-preview | pass | Native assertions, screenshot and exported video frame passed; blue ocean distinct from felt, native tile/tag color samples unchanged |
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
User clarified that all player and join/+ backgrounds should share a slightly off-white face, not white lettering. Remove the title wrapper. “Pop” means visual emphasis, not a raised or extruded board. The user rejected replacing the ocean with felt. Restore the native blue ocean, applying only a translucent dark blue tint to deepen and slightly desaturate it; keep the hex artwork flat and unchanged. Keep the original wood Start and subtle Tutorial.

Slow the six little hops per direction to 0.9 seconds each in a sixteen-second cycle; use eased horizontal travel and smooth low lift, retaining eight-point height. The isolated ornament may update at 60 Hz without invalidating the board. The recording hold becomes eighteen seconds.

Preserve the square table, centered warm New York serif title, visible top utilities and smaller Tutorial beneath Start. The earlier stretched table, single large leap, cream Start and title wrapper were rejected. Serif branding remains a DEBUG experiment; production DESIGN owns the SF-only contract until acceptance/integration.

### Boundaries and retained findings
Start Game and name editing are visual-only in this checkpoint. The requested fresh-entrance replay/tap-to-skip policy is still deferred; Open Lobby must retain its actual open action. No rules, transport, publication or production host behavior changes are included.

An initial animation attempt stayed still behind a scene-phase gate. After consulting exact Apple [scenePhase](https://developer.apple.com/documentation/swiftui/environmentvalues/scenephase), [onAppear](https://developer.apple.com/documentation/swiftui/view/onappear(perform:)) and [onDisappear](https://developer.apple.com/documentation/swiftui/view/ondisappear(perform:)) contracts, this local ornament starts on appearance and pauses on disappearance, subsequent inactive scene transitions or Reduce Motion. No undocumented-platform claim or repo-wide workaround was made. Runtime system-setting/lifecycle acceptance remains deferred.

Earlier native A/B, serif-title and framed-title captures passed their scoped build/layout checks. The original compact capture passed in `output/lobby-tabletop-preview-round1-attempt3`; a subsequent entrance journey stalled in `output/lobby-tabletop-preview-round2` and stopped at its retry budget. Later user-authorized rounds seed the ready lobby directly and do not claim to fix that journey. Early inherited accessibility-size and propagated root-identifier failures were exploratory, not final evidence.

The prior large-leap capture `output/lobby-cross-table-preview` passed mechanical/observable proof but was rejected in user judgment. Its button contrast targeted the wrong controls. Do not treat that appearance as approved. Prior frame/lettering evidence remains in `output/lobby-framed-title-preview` and `output/lobby-proportions-preview`.

## Validation and Outcome
Ocean-restoration correction passed the first canonical harness attempt under `output/lobby-blue-ocean-preview` with `UI_SCREENSHOT_RECORD_VIDEO=1`, `UI_SCREENSHOT_CONTENT_SIZE=large`, isolated device `DECD82B7-69B6-4343-B201-01797C544C6A`, and `scripts/ui-screenshot-catalog-lobby-motion-preview.txt`. Title/control/footer assertions passed. Inspected `attachments/testLobbyTabletopMotionPreview/F96C436C-03E0-435B-83AB-42E397374405.png` and decoded `review/export-check/frame-1.png` from the eighteen-second normal-speed `review/lobby-hopping-preview.mp4`.

Ocean sample RGB is now (17, 83, 98), visibly blue and distinct from the surrounding felt (31, 47, 37). Sampled name/+ faces and native sheep/wheat artwork exactly match the prior capture; the correction does not alter the animation implementation. Source/layout scan, whitespace checks and `make doc-freshness` passed. The harness restored accessibility-medium text size; simulator shutdown and absence of Simulator GUI were verified.

 Previous `output/lobby-quiet-board-preview` passed mechanical capture but was rejected by the user because the ocean had become felt. Do not treat that visual direction as approved. Its matching face colors and slower-hop implementation are retained.

This plan owns the correction and execution evidence. QA's existing eighteen-second recording hold is unchanged. Production DESIGN, product specs, architecture, decisions and README intentionally remain unchanged at the DEBUG checkpoint. No historical owner-doc cleanup is needed. Doc freshness and simulator/app cleanup passed; no owner documentation changes beyond this active plan were needed. No productionization, fresh review or completion gate runs before owner acceptance.
