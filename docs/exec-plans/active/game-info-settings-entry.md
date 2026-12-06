# Game Information through Settings

## Purpose
Owner approves removing the redundant players icon beside Settings and moving its existing Game Information destination into Settings. Player tabs keep opening individual details; existing lifecycle availability and confirmations remain unchanged.
## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: settled small UI navigation change with cross-view routing; preserve canonical state and board geometry.

## Locked Scope and Proof
Remove turn/setup header player entry, preserve centered header geometry. Show Game Information under Current game in Settings only for an active gameplay context (not lobby/game over). Dismiss Settings and open the existing shell panel through a local presentation request, without resetting the mounted shell. Preserve roster/details and draw/resign/end-game/record routes. Update reusable native navigation helpers for the relocated entry. Exact proof: two native journeys (turn and setup), at most three screenshots total, no publication during navigation, invariant board frame, direct player-tab details and lifecycle buttons reachable. Initial plus one diagnosed retry maximum; no unrelated cadence retry, broad phase/accessibility matrix or lifecycle mutations. Fresh constraint/behavior/UX review, doc freshness, selected completion gate, scoped commit/push and simulator cleanup.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| INFO-001 | mechanical | owner | No header players icon; active-game Settings opens existing panel, lobby/game-over excludes entry | Source review and native navigation | file:MessagesExtension/Sources/App/MessagesRootView.swift; report:settings-navigation-source-review | pass | Presentation only |
| INFO-002 | observable | owner | Details and lifecycle actions remain reachable with no game mutation or board shift in turn/setup | Two native journeys | report:game-info-settings-final-two-native-journeys | pass | Existing rules/confirmations reused |
| INFO-003 | judgment | owner and DESIGN | Clean header and readable Settings entry | Inspect bounded captures and fresh UX review | report:three-inspected-captures-and-fresh-ux-review | pass | No new visual system |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:dev-integration-review-settings-entry |
| behavioral | yes | pass | report:dev-integration-review-settings-entry |
| product-ux | yes | pass | report:dev-integration-review-settings-entry |
<!-- fresh-review:end -->

## Living Record
Preserve unrelated BuildCostsRoadPrint deletion, portrait-reference and spread changes, and build-guide plan. Existing Dev teaching plan remains blocked independently. DESIGN/ui-flows own relocated navigation; no rules/protocol changes.

## Diagnosed retry
Attempt1 reached Settings, Game Information and all three host lifecycle buttons with unchanged board/state, then the new test queried the corner-seat identifier as a Button. Raw hierarchy exposes that identifier on its existing Other wrapper containing the button. Match via established `turnElement` helper (as current player-detail tests do); no product correction. Initial captures show readable Settings entry and cleaned header. Freeze retry to the same two journeys; all edits settled before rebuilding.

Turn retry passes in `output/game-info-settings-final/results/testSettingsGameInformationFromTurn.xcresult`. Three inspected captures: `985F529E-2F04-4FDC-9344-4637FD90C167.png` header, `6EE62209-E430-4EDF-B001-AF5194817EA0.png` Settings, `D4E5F9C1-8E71-472D-B1C8-BE603F6839E4.png` existing actions, under that output's attachments/testSettingsGameInformationFromTurn. Settings row is legible, header stays centered, game actions and direct player details remain reachable. Setup proof pending. Relevant queue owner: [#15](https://github.com/kunal-sharda/UnluckySevens/issues/15); retain its connected-device acceptance after recording this navigation change.

## Final scoped evidence
Both native turn/setup journeys pass in `output/game-info-settings-final`; setup bundle `results/testSettingsGameInformationFromSetup.xcresult`. Fresh dev_integration_review returns pass for constraint, behavioral and product-UX with no findings; inspected scoped source, both raw passes and all three final captures. No lifecycle action was submitted. No extra unit or broad accessibility/device matrix run for this presentation-only route change. Task simulator DECD82B7 verified Shutdown; Simulator process absent. Doc freshness and diff checks pass. DESIGN and ui-flows updated; architecture, protocol, decisions, PRODUCT and QA intentionally unaffected. Historical docs retained; no cleanup deferred for this slice. Overall gate/delivery recorded below.

Completion gate: selected standard contract passes after correcting this plan's section heading. Repository harness audit remains blocked by pre-existing unrelated active-plan profile/rationale/reviewer-schema failures and four unowned iPad workbench files (`stamp-originals.zip`, `tree-and-road.png`, `tree-and-road.pdf`, `stamps-and-drawing-ideas.zip`). No unrelated edits or cleanup attempted. Standard downstream build gate was not reached; native canonical build and both scoped journeys passed. Issue15 updated with new route and explicit remaining device acceptance. Deliver as implemented and scoped-verified, not full repository completion.

## Owner-requested vestige audit — 2026-12-06
User asks to verify wiring and remove vestiges before Dev play review. Source search confirms headers/callbacks/old native header lookups were removed. Found one unreachable footer Players/old End branch: sole caller always passes `hasFloatingRoster=true` because `usesSharedTableLayout` is constant true. Two DEBUG roster preview types have no callers anywhere. Remove these dead paths/files and obsolete arguments while preserving the live three-action footer exactly (width316, each316/3, Build/Trade/Costs). Standard/direct posture retained. Frozen proof: whole-source reference search, canonical generic-simulator build, fresh source/behavior/UX-equivalence review; reuse preceding two native routes because live rendering/navigation is unchanged. No new screenshot or simulator run, no Dev action gameplay claim from retrieval. Doc/diff check and selected gate, scoped commit/push. Dev next groups: resource selection (Monopoly/Year of Plenty), map selection (Knight/Road Building).

Audit broadened within the requested retired roster surface: `GameBottomRosterPreview` (file GamePlayerSeatTabPreview.swift) and `GamePlayerTablePreview` also have no callers; remove both, giving four unused roster experiments removed. Remove the topbar's now-always-false selected-icon decoration. Remaining person.2 icons belong to Trade recipient selection and are intentional. First cleanup build passed; final settled cleanup receives a second serial canonical build, not a new UI retry. Owner docs unchanged because the rendered/live paths remain identical.

Final cleanup generic-simulator build passes (`/tmp/game-info-cleanup-final-build.log`, BUILD SUCCEEDED); no simulator boot/run occurred. Whole production/developer source search finds no old Players-and-game-information labels, onGameInfoTap/onPlayers callbacks, footer Players ID, hasFloatingRoster switch or deleted type references. Retained sixPlayerRoster preference deletion only cleans stale test data. Four Dev selections are traced from GameShellView.handleDevCardSelection into local drafts and LobbyDriverViewModel.publishDevCardDraft, canonical resolvers and applyAndPublishTurnIntent; existing native play tests cover each handler but were not rerun in this cleanup. Knight selects tile and victim as needed; Monopoly selects a resource; Year of Plenty selects two; Road Building drafts/reviews two edges. Next visual review remains those two logical groups, not a fresh gameplay-verification claim.

Fresh dev_integration_review passes constraint, behavior and UX-equivalence after final diff/reference/build inspection, no findings. Reuses prior two passing native navigation journeys because live paths are identical. Doc freshness/diff pass; active plan is updated, owner design/product/architecture/QA docs intentionally unchanged for dead-code-only removal. No historical cleanup required.

Cleanup completion-gate selected contract passes; overall harness audit stops on the same unrelated three plan-schema failures and four iPad workbench files listed above. No additional validation scope. Issue15 records the dead-code cleanup and unchanged device acceptance.
