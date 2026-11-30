# Lobby tabletop visual checkpoint

## Purpose and Outcome
Show a native preview of the proposed lobby using production board/robber rendering and theme assets. User wants less wood/gold, centered Unlucky Sevens on the expanded lobby, clearly visible top Settings, Tutorial below Start Game, and the existing compact Open Lobby entrance. No shipping redesign is approved yet.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Exact proof for the requested motion/full-height round: one isolated iPhone XCUITest route `testLobbyTabletopMotionPreview`, seeded directly into `lobby-ready`, with a retained screenshot and H.264 video. Assert centered title, visible ordered controls and Tutorial near the bottom; inspect a normal-speed clean video excerpt and screenshot. Source-check Reduce Motion and inactive-scene pausing; `make doc-freshness`. Canonical generation; one attempt plus at most one diagnosed retry, then stop/report. Entrance behavior remains outside this proof.

## Context and Boundaries
[Design](../../../DESIGN.md) owns current production visual language; [QA](../../quality/qa.md) owns harness execution. Reuse native table, board, robber, SF Symbols and theme colors. Keep all candidate layout behind DEBUG and an explicit opt-in. Other dirty files belong to concurrent work and must not be staged or reverted. Animation replay/tap-to-settle is a requested follow-up, not implemented by this composition preview; Open Lobby retains its real action.

## Plan of Work
1. Add a DEBUG-only lobby composition and opt-in harness route.
2. Capture the two expanded ready-lobby alternatives with real components; retain earlier compact entrance proof separately.
3. Present images and wait for owner feedback.

## Approval Gate
User judges the two lobby alternatives. The explicit 2026-11-29 follow-up authorizes one additional A/B round after the previous capture stop. Stop before productionization, fresh review or completion gate while approval is pending.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| LOB-001 | mechanical | user; repo boundary | Native components; opt-in DEBUG layout; production unchanged by default; isolated motion pauses with Reduce Motion, disappearance and inactive scene transitions | Source inspection; harness build | file:MessagesExtension/Sources/Developer/LobbyTabletopPreviewView.swift; artifact:output/lobby-motion-preview-attempt2 | pass | Canonical build and source inspection passed; system-setting/runtime lifecycle proof deferred to production acceptance |
| LOB-002 | observable | user | Centered title; visible Settings; Tutorial below Start near bottom; plain plus; small robber hops along top rim | testLobbyTabletopMotionPreview; inspect screenshot and video frames | artifact:output/lobby-motion-preview-attempt2 | pass | Layout assertions passed; retained frames show resting left/right positions and elevated tilted mid-hop, with controls fixed |
| LOB-003 | judgment | user | Owner accepts less ornamental native composition | User screenshot feedback | report:pending | pending | Approval gate |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | Deferred until approval and productionization |
| product-ux | yes | pending | Deferred until approval and productionization |
<!-- fresh-review:end -->

## Living Record
Motion attempt 1: canonical build and layout assertions passed, but retained video samples showed no travel; simulator ReduceMotionEnabled was false. The preview's initial scene-phase guard was the remaining static gate. Consulted exact Apple [scenePhase](https://developer.apple.com/documentation/swiftui/environmentvalues/scenephase), [onAppear](https://developer.apple.com/documentation/swiftui/view/onappear(perform:)) and [onDisappear](https://developer.apple.com/documentation/swiftui/view/ondisappear(perform:)) contracts. The one bounded retry starts this ornament from view appearance, retaining disappearance and subsequent scene-transition pause handling. This is a local preview correction, not a claim of an undocumented platform bug or a repo-wide host workaround. System lifecycle acceptance remains deferred.
2026-11-29 motion follow-up: user requests small robber hops along the top and a layout reaching the bottom. Keep the same native preview; extend the tabletop vertically and anchor the actions near the safe bottom. Motion thesis: one playful robber, two small 0.55-second hops separated by rests in an eight-second cycle; no movement of controls or board. Isolate animation rendering to the robber; pause when inactive or Reduce Motion is enabled. This authorizes another bounded visual round, not productionization. Current-round layout/motion evidence is pending; prior A/B evidence describes the previous revision.
2026-11-29 renewed request: “robber sitting somewhere … revise give me two versions.” New locked proof uses the existing direct-ready UX Lab fixture to isolate the requested lobby comparison from the earlier Open Lobby navigation stall. A is the revised plain-plus/minor-button layout; B adds the native robber mark on the upper-right rim without moving other elements. No entrance fix or broader harness changes are authorized. The title's DEBUG-only long press switches variants for capture.
2026-11-29 feedback during round 1: user wants a plain plus for the vacant seat and a dedicated minor Tutorial button beneath the wood Start Game button, with other-app inspiration. Reviewed Root digital menu references (https://store.steampowered.com/app/1605810/Root_Soundtrack/ and https://www.boardgamequest.com/root-digital-board-game-review/): dedicated material-matched menu buttons informed the felt secondary button; no imported art. Tighten title-to-table spacing rather than add filler copy or ornaments. This is native feedback round 2; same proof set. Round 1 attempt 3 passed with two captures and verified centered title/control ordering; prior failures are exploratory only. Round 2 adds one capture for the explicit user revision; no further retries are authorized in this slice after the two diagnosed retries already used.
2026-11-29: Generated image direction was closer but overly textured; user requested actual app assets, lighter ornament, centered title only on second screen, top Settings and Tutorial beneath Start Game. Existing related plans do not own this new lobby comparison. Simulator access requires sandbox escalation, granted for simctl inventory. No simulators were booted at initial inspection.

## Validation and Outcome
Current motion/full-height checkpoint: attempt 2 passed canonical build and `testLobbyTabletopMotionPreview`. Inspected screenshot `output/lobby-motion-preview-attempt2/attachments/testLobbyTabletopMotionPreview/B576B901-D414-469D-B8CC-38A3CB289815.png` and five retained video frames. The normal-speed ten-second excerpt is `output/lobby-motion-preview-attempt2/review/lobby-hopping-preview.mp4`; frame at four seconds before source end shows lift/tilt, with left/right rest frames confirming travel. Tutorial is within 90 points of the window bottom; Settings and both actions remain hittable. No broader lifecycle, accessibility-size or release acceptance is claimed. The user approval gate remains pending; fresh review and completion gate remain deferred. Original simulator content size restored, simulator shutdown and app cleanup checked at handoff. No production owner facts changed; QA and this active plan own the new preview route and evidence.

Round 1 attempt 3 passed: canonical build, two retained native captures, centered title and Start/Tutorial order/hittability assertions. Earlier attempts failed before app entry with inherited accessibility-medium, then on propagated preview-root identifiers; both diagnoses were corrected. Evidence: `output/lobby-tabletop-preview-round1-attempt3`.

Round 2 contained the user-requested plain plus, felt secondary Tutorial button, and tighter heading/table spacing. Build succeeded, but the harness failed at line 20 waiting for Open Lobby to disappear after tapping it; only compact entrance was captured. Evidence: `output/lobby-tabletop-preview-round2`. No layout failure was inferred. That slice stopped at its retry budget and remained uncommitted pending observable proof.

The explicitly requested A/B follow-up passed on its first attempt: canonical build and `testLobbyTabletopVariantsPreview`, with centered-title, control ordering/hittability and variant-state assertions. Both images were visually inspected: A `output/lobby-variants-preview/attachments/testLobbyTabletopVariantsPreview/F47F7A90-C13F-4D04-9961-92CAF376C4C9.png`; B `output/lobby-variants-preview/attachments/testLobbyTabletopVariantsPreview/2606FF38-7D95-4DB7-824F-A2C989CAAD86.png`. The native robber stands at the upper-right rim; it is not new seated character artwork. This direct-ready route supplies the missing lobby composition proof, not a fix or retest of the entrance stall. No productionization, fresh reviewer or completion gate was run while owner approval remains pending.

`make doc-freshness` and whitespace checks passed before final capture and are rerun for the final record. QA owns the new preview catalog instructions; this plan owns execution findings. DESIGN, product specs, architecture, decisions and README intentionally unchanged until a production direction is approved. No historical cleanup needed. Original simulator text size restored by harness; task simulator shutdown verified before handoff.
