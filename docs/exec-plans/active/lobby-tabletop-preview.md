# Lobby tabletop visual checkpoint

## Purpose and Outcome
Show a native preview of the proposed lobby using production board/robber rendering and theme assets. User wants less wood/gold, centered Unlucky Sevens on the expanded lobby, clearly visible top Settings, Tutorial below Start Game, and the existing compact Open Lobby entrance. No shipping redesign is approved yet.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Exact proof for the corrected small-hop/tag-contrast revision: one isolated iPhone `testLobbyTabletopMotionPreview` route, directly seeded `lobby-ready`, retaining one screenshot and a normal-speed fourteen-second video excerpt. Assert centered title, visible ordered controls and low Tutorial; inspect repeated low hops with pauses across the top rim, clear inset name tag, readable player/+ tags, and restored footer colors. Calculate tag contrast; source/layout scan and `make doc-freshness`. Canonical generation; one attempt plus at most one diagnosed correction, then stop/report. Entrance behavior remains outside this proof.

## Context and Boundaries
[Design](../../../DESIGN.md) owns current production visual language; [QA](../../quality/qa.md) owns harness execution. Reuse native table, board, robber, SF Symbols and theme colors. Keep all candidate layout behind DEBUG and an explicit opt-in. Other dirty files belong to concurrent work and must not be staged or reverted. Animation replay/tap-to-settle is a requested follow-up, not implemented by this composition preview; Open Lobby retains its real action.

## Plan of Work
1. Add a DEBUG-only lobby composition and opt-in harness route.
2. Capture the current expanded ready-lobby revision with real components; retain earlier comparisons and compact entrance proof separately.
3. Present the native image/video and wait for owner feedback.

## Approval Gate
User judges the latest native revision. The explicit small-hop/name-tag correction authorizes the bounded round in Execution Settings. Stop before productionization, fresh review or completion gate while final acceptance is pending.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| LOB-001 | mechanical | user; repo boundary | DEBUG-only native preview; restored wood Start/subtle Tutorial; contrasting player/+ tags; low segmented hop path | Source/contrast inspection; harness build | file:MessagesExtension/Sources/Developer/LobbyTabletopPreviewView.swift; artifact:output/lobby-small-hops-preview | pass | Canonical build and source/contrast checks passed; name text 10.66:1, plus 14.09:1, tag/water boundary 3.84:1 |
| LOB-002 | observable | user | Repeated little hops left/right; readable inset Maya and other name/+ tags; restored footer colors; centered framed title | testLobbyTabletopMotionPreview; inspect screenshot/video frames | artifact:output/lobby-small-hops-preview | pass | Native assertions passed; sampled cycle confirms short hops across rim and legible tags, with wood Start restored |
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
The user's latest correction is authoritative: little hops across the top, stronger contrast on player names and the join/+ spot, and the original wood Start Game. Restore the subtle felt Tutorial too. The top nameplate sits just inside the rim to keep a continuous path above it. Six short hops cross each way: each 0.6-second step has 0.42 seconds of flight and 0.18 seconds of rest; lift is eight points, with end pauses in a twelve-second cycle. The recorder holds fourteen seconds to retain the full cycle.

The user responded positively to the warm New York serif lettering and requested the thin framed title. Preserve the square table, centered title, visible top utilities and smaller Tutorial beneath Start. The earlier stretched table, single large leap and cream Start were rejected. Serif branding remains an explicitly requested DEBUG experiment; production DESIGN still owns the SF-only contract until acceptance/integration.

### Boundaries and retained findings
Start Game and name editing are visual-only in this checkpoint. The requested fresh-entrance replay/tap-to-skip policy is still deferred; Open Lobby must retain its actual open action. No rules, transport, publication or production host behavior changes are included.

An initial animation attempt stayed still behind a scene-phase gate. After consulting exact Apple [scenePhase](https://developer.apple.com/documentation/swiftui/environmentvalues/scenephase), [onAppear](https://developer.apple.com/documentation/swiftui/view/onappear(perform:)) and [onDisappear](https://developer.apple.com/documentation/swiftui/view/ondisappear(perform:)) contracts, this local ornament starts on appearance and pauses on disappearance, subsequent inactive scene transitions or Reduce Motion. No undocumented-platform claim or repo-wide workaround was made. Runtime system-setting/lifecycle acceptance remains deferred.

Earlier native A/B, serif-title and framed-title captures passed their scoped build/layout checks. The original compact capture passed in `output/lobby-tabletop-preview-round1-attempt3`; a subsequent entrance journey stalled in `output/lobby-tabletop-preview-round2` and stopped at its retry budget. Later user-authorized rounds seed the ready lobby directly and do not claim to fix that journey. Early inherited accessibility-size and propagated root-identifier failures were exploratory, not final evidence.

The prior large-leap capture `output/lobby-cross-table-preview` passed mechanical/observable proof but was rejected in user judgment. Its button contrast targeted the wrong controls. Do not treat that appearance as approved. Prior frame/lettering evidence remains in `output/lobby-framed-title-preview` and `output/lobby-proportions-preview`.

## Validation and Outcome
Current corrected capture passed on its first attempt: canonical build and `testLobbyTabletopMotionPreview` under `output/lobby-small-hops-preview`. Inspected screenshot `attachments/testLobbyTabletopMotionPreview/DE6C2DA9-14C8-43AA-8712-5E550C8174D3.png` and the fourteen-second `review/lobby-hopping-preview.mp4` excerpt. Frame samples show left/right rests, intermediate landings and low lifts; the exported fifth-second frame verifies a small hop above the inset Maya tag. The decoded samples have approximately seven points of visible vertical variation, consistent with the eight-point animation rather than the rejected 54-point leap. Start is visibly wood; the names and + have light faces. Native title/control/order/footer assertions passed.

Source/layout scan and whitespace checks passed. Theme-relative luminance calculations: name text 10.66:1, plus glyph 14.09:1, warm nameplate fill against the water surface 3.84:1. These values concern the newly changed name/+ tags, not the restored footer colors.

QA owns the updated fourteen-second recording hold; this plan owns current execution/feedback. Production DESIGN, product specs, architecture, decisions and README intentionally remain unchanged at the visual checkpoint. Superseded execution prose was compacted here; no historical owner-doc cleanup is needed. Native capture/export inspection passed; harness text-size restoration, simulator shutdown/app cleanup and doc-freshness are checked at handoff. No productionization, fresh review or completion gate runs before owner acceptance.
