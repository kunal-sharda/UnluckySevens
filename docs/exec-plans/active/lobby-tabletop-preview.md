# Lobby tabletop visual checkpoint

## Purpose and Outcome
Show a native preview of the proposed lobby using production board/robber rendering and theme assets. User wants less wood/gold, centered Unlucky Sevens on the expanded lobby, clearly visible top Settings, Tutorial below Start Game, and the existing compact Open Lobby entrance. No shipping redesign is approved yet.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Exact proof for the off-white/board-focus revision: one isolated iPhone `testLobbyTabletopMotionPreview` route, directly seeded `lobby-ready`, retaining one screenshot and a normal-speed eighteen-second video excerpt. Assert centered title, visible ordered controls and low Tutorial; inspect matching off-white player/+ faces, borderless title, native hex artwork against quieter felt, and slower smooth low hops. Calculate tag contrast; source/layout scan and `make doc-freshness`. Canonical generation; one attempt plus at most one diagnosed correction, then stop/report. Entrance behavior remains outside this proof.

## Context and Boundaries
[Design](../../../DESIGN.md) owns current production visual language; [QA](../../quality/qa.md) owns harness execution. Reuse native table, board, robber, SF Symbols and theme colors. Keep all candidate layout behind DEBUG and an explicit opt-in. Other dirty files belong to concurrent work and must not be staged or reverted. Animation replay/tap-to-settle is a requested follow-up, not implemented by this composition preview; Open Lobby retains its real action.

## Plan of Work
1. Add a DEBUG-only lobby composition and opt-in harness route.
2. Capture the current expanded ready-lobby revision with real components; retain earlier comparisons and compact entrance proof separately.
3. Present the native image/video and wait for owner feedback.

## Approval Gate
User judges the latest native revision. The explicit off-white/board-focus correction authorizes the bounded round in Execution Settings. Stop before productionization, fresh review or completion gate while final acceptance is pending.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| LOB-001 | mechanical | user; repo boundary | DEBUG-only native preview; matching off-white player/+ faces; borderless title; slower eased low hops; original wood Start | Source/contrast inspection; harness build | file:MessagesExtension/Sources/Developer/LobbyTabletopPreviewView.swift; artifact:output/lobby-quiet-board-preview | pass | Canonical build; matching face pixels; text contrast 14.97:1; source scan passed |
| LOB-002 | observable | user | Board visually stands out without extrusion; small fluid left/right hops; legible tags; centered unboxed title | testLobbyTabletopMotionPreview; inspect screenshot/video frames | artifact:output/lobby-quiet-board-preview | pass | Native assertions and screenshot passed; normal-speed cycle samples show low eased travel, readable tags and flat native hex artwork on quiet felt |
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
User clarified that all player and join/+ backgrounds should share a slightly off-white face, not white lettering. Remove the title wrapper. “Pop” means visual emphasis, not a raised or extruded board. Keep the native hex artwork flat and replace the dominant blue surround with quiet felt inside the existing table rim. Keep the original wood Start and subtle Tutorial.

Slow the six little hops per direction to 0.9 seconds each in a sixteen-second cycle; use eased horizontal travel and smooth low lift, retaining eight-point height. The isolated ornament may update at 60 Hz without invalidating the board. The recording hold becomes eighteen seconds.

Preserve the square table, centered warm New York serif title, visible top utilities and smaller Tutorial beneath Start. The earlier stretched table, single large leap, cream Start and title wrapper were rejected. Serif branding remains a DEBUG experiment; production DESIGN owns the SF-only contract until acceptance/integration.

### Boundaries and retained findings
Start Game and name editing are visual-only in this checkpoint. The requested fresh-entrance replay/tap-to-skip policy is still deferred; Open Lobby must retain its actual open action. No rules, transport, publication or production host behavior changes are included.

An initial animation attempt stayed still behind a scene-phase gate. After consulting exact Apple [scenePhase](https://developer.apple.com/documentation/swiftui/environmentvalues/scenephase), [onAppear](https://developer.apple.com/documentation/swiftui/view/onappear(perform:)) and [onDisappear](https://developer.apple.com/documentation/swiftui/view/ondisappear(perform:)) contracts, this local ornament starts on appearance and pauses on disappearance, subsequent inactive scene transitions or Reduce Motion. No undocumented-platform claim or repo-wide workaround was made. Runtime system-setting/lifecycle acceptance remains deferred.

Earlier native A/B, serif-title and framed-title captures passed their scoped build/layout checks. The original compact capture passed in `output/lobby-tabletop-preview-round1-attempt3`; a subsequent entrance journey stalled in `output/lobby-tabletop-preview-round2` and stopped at its retry budget. Later user-authorized rounds seed the ready lobby directly and do not claim to fix that journey. Early inherited accessibility-size and propagated root-identifier failures were exploratory, not final evidence.

The prior large-leap capture `output/lobby-cross-table-preview` passed mechanical/observable proof but was rejected in user judgment. Its button contrast targeted the wrong controls. Do not treat that appearance as approved. Prior frame/lettering evidence remains in `output/lobby-framed-title-preview` and `output/lobby-proportions-preview`.

## Validation and Outcome
Current revision passed on the first attempt in `output/lobby-quiet-board-preview` using the locked target-only canonical harness with `UI_SCREENSHOT_RECORD_VIDEO=1`, `UI_SCREENSHOT_CONTENT_SIZE=large`, isolated device `DECD82B7-69B6-4343-B201-01797C544C6A`, and `scripts/ui-screenshot-catalog-lobby-motion-preview.txt`. Native centered-title/control/order/footer assertions passed. Inspected `attachments/testLobbyTabletopMotionPreview/38D6828A-28D6-4090-A1E8-CC3BD64ACA89.png`, eighteen one-second samples and decoded `review/export-check/frame-1.png` from the normal-speed eighteen-second `review/lobby-hopping-preview.mp4`.

The blue field is covered by a DEBUG felt overlay whose cutouts follow the native topology and preserve border ink; the actual native tile art remains flat and unchanged. Captured player/+ face samples all match RGB (241, 240, 229). Source color contrast is 14.97:1 for lettering and 11.68:1 for tag against felt. Video samples show both travel directions, end rests and low lifts; source easing has zero endpoint velocity for horizontal travel and lift, with 0.9-second hops versus the earlier 0.6-second hops. This supports the preview, not full runtime accessibility/lifecycle acceptance.

Retired gameplay layout/source scan and whitespace checks passed. Harness restored the prior accessibility-medium text size. Task simulator shutdown was verified; no simulator remains booted and no Simulator GUI process is running. Previous small-hop evidence remains in `output/lobby-small-hops-preview` and is superseded by current feedback.

QA owns the eighteen-second recording hold; this plan owns current execution/feedback. Production DESIGN, product specs, architecture, decisions and README intentionally remain unchanged at the visual checkpoint. No historical owner-doc cleanup is needed. Harness text-size restoration and simulator/app cleanup passed; `make doc-freshness` passed at handoff. No productionization, fresh review or completion gate runs before owner acceptance.
