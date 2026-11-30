# Lobby tabletop visual checkpoint

## Purpose and Outcome
Show a native preview of the proposed lobby using production board/robber rendering and theme assets. User wants less wood/gold, centered Unlucky Sevens on the expanded lobby, clearly visible top Settings, Tutorial below Start Game, and the existing compact Open Lobby entrance. No shipping redesign is approved yet.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Exact proof for the newly requested A/B round: one isolated iPhone XCUITest route `testLobbyTabletopVariantsPreview`, seeded directly into `lobby-ready`, capturing identical layouts without/with the real robber perched on the upper-right table rim. Verify centered title, control visibility/order and variant change; inspect both images; `make doc-freshness`. Canonical screenshot harness generation. One attempt plus at most one diagnosed retry, then stop/report. This does not repeat or claim the stalled fresh-entrance journey.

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
| LOB-001 | mechanical | user; repo boundary | Native components; opt-in DEBUG layout; production unchanged by default | Source inspection; harness build | file:MessagesExtension/Sources/Developer/LobbyTabletopPreviewView.swift; artifact:output/lobby-variants-preview | pass | DEBUG-only layout compiled through canonical harness |
| LOB-002 | observable | user | Centered lobby title; visible Settings; Tutorial below Start Game; plain plus; clean and robber alternatives | testLobbyTabletopVariantsPreview; inspect two captures | artifact:output/lobby-variants-preview | pass | Direct-ready A/B route passed; both native images inspected. Earlier compact evidence remains separate and does not establish new entrance behavior |
| LOB-003 | judgment | user | Owner accepts less ornamental native composition | User screenshot feedback | report:pending | pending | Approval gate |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | Deferred until approval and productionization |
| product-ux | yes | pending | Deferred until approval and productionization |
<!-- fresh-review:end -->

## Living Record
2026-11-29 renewed request: “robber sitting somewhere … revise give me two versions.” New locked proof uses the existing direct-ready UX Lab fixture to isolate the requested lobby comparison from the earlier Open Lobby navigation stall. A is the revised plain-plus/minor-button layout; B adds the native robber mark on the upper-right rim without moving other elements. No entrance fix or broader harness changes are authorized. The title's DEBUG-only long press switches variants for capture.
2026-11-29 feedback during round 1: user wants a plain plus for the vacant seat and a dedicated minor Tutorial button beneath the wood Start Game button, with other-app inspiration. Reviewed Root digital menu references (https://store.steampowered.com/app/1605810/Root_Soundtrack/ and https://www.boardgamequest.com/root-digital-board-game-review/): dedicated material-matched menu buttons informed the felt secondary button; no imported art. Tighten title-to-table spacing rather than add filler copy or ornaments. This is native feedback round 2; same proof set. Round 1 attempt 3 passed with two captures and verified centered title/control ordering; prior failures are exploratory only. Round 2 adds one capture for the explicit user revision; no further retries are authorized in this slice after the two diagnosed retries already used.
2026-11-29: Generated image direction was closer but overly textured; user requested actual app assets, lighter ornament, centered title only on second screen, top Settings and Tutorial beneath Start Game. Existing related plans do not own this new lobby comparison. Simulator access requires sandbox escalation, granted for simctl inventory. No simulators were booted at initial inspection.

## Validation and Outcome
Round 1 attempt 3 passed: canonical build, two retained native captures, centered title and Start/Tutorial order/hittability assertions. Earlier attempts failed before app entry with inherited accessibility-medium, then on propagated preview-root identifiers; both diagnoses were corrected. Evidence: `output/lobby-tabletop-preview-round1-attempt3`.

Round 2 contained the user-requested plain plus, felt secondary Tutorial button, and tighter heading/table spacing. Build succeeded, but the harness failed at line 20 waiting for Open Lobby to disappear after tapping it; only compact entrance was captured. Evidence: `output/lobby-tabletop-preview-round2`. No layout failure was inferred. That slice stopped at its retry budget and remained uncommitted pending observable proof.

The explicitly requested A/B follow-up passed on its first attempt: canonical build and `testLobbyTabletopVariantsPreview`, with centered-title, control ordering/hittability and variant-state assertions. Both images were visually inspected: A `output/lobby-variants-preview/attachments/testLobbyTabletopVariantsPreview/F47F7A90-C13F-4D04-9961-92CAF376C4C9.png`; B `output/lobby-variants-preview/attachments/testLobbyTabletopVariantsPreview/2606FF38-7D95-4DB7-824F-A2C989CAAD86.png`. The native robber stands at the upper-right rim; it is not new seated character artwork. This direct-ready route supplies the missing lobby composition proof, not a fix or retest of the entrance stall. No productionization, fresh reviewer or completion gate was run while owner approval remains pending.

`make doc-freshness` and whitespace checks passed before final capture and are rerun for the final record. QA owns the new preview catalog instructions; this plan owns execution findings. DESIGN, product specs, architecture, decisions and README intentionally unchanged until a production direction is approved. No historical cleanup needed. Original simulator text size restored by harness; task simulator shutdown verified before handoff.
