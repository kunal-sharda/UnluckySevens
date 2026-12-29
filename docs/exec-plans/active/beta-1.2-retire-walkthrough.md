# Retire the standalone walkthrough

## Purpose and Outcome
Owner request after [#26](https://github.com/kunal-sharda/UnluckySevens/issues/26): remove the entire old numbered walkthrough. Keep the approved contextual tips, opt-in, Settings, Rules, manual info, player record, live game and unrelated uncommitted build-guide preview. Historical evidence remains historical. This supersedes the standalone route in [the preceding copy check](beta-1.2-reference-copy.md).

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: explicit deletion of a settled UI route and its implementation, with regression risk to shared components and test setup. No replacement experience or protocol changes.

## Locked proof
Delete the route, button, overlays, anchors, state composer, lesson content, samples, tests only for the retired flow and obsolete catalog/tool entry points. Remove fixture injection from production and preserve isolated model setup for existing tests. Remove outdated current owner instructions. Search source, projects, current docs, catalog and scripts. Retain the corrected Rules wording. Run focused Messages suites covering the migrated test callers, preferences, trade, screen and mode resolution. Build the extension, including Release to check isolation. Use the QA Messages runner on iPhone 17 for the ready lobby, centered Settings and both Rules topics at Large and Accessibility Medium, plus the contextual help opt-in decline and manual table help journeys at Large (trade draft, return and board continuity). Check native captures and matching installation, clean up used simulators, review diff, freshness, fresh constraint, architecture, behavioral and UX audits and completion gate. Initial run plus at most two diagnosed harness retries per failure. No device, release or curriculum acceptance.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| RW-001 | mechanical | Owner | No standalone walkthrough route, content, hooks, fixtures or runnable tools | Scoped diff, orphan scan and builds | report:removal | pass | Leave historical records intact |
| RW-002 | mechanical | QA | Preserve independent tests and game behavior | Focused suites, debug isolation and source review | report:tests | pass | Do not change engine or transport |
| RW-003 | observable | #26 and #55 | Settings, Rules, opt-in and manual help still work | Messages catalog through real controls | report:journeys | pass | No new teaching feature |
| RW-004 | judgment | Owner | Lobby and Rules read correctly at both sizes | Inspect native screenshots | report:layout | pass | Keep existing design |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:retire_contract |
| architecture | yes | pass | report:retire_arch |
| behavioral | yes | pass | report:retire_behavior |
| product-ux | yes | pass | report:retire_ux |
<!-- fresh-review:end -->

## Living Record
Proof locked before implementation. Respect the existing unrelated build guide changes, including its separate hunk in the shared action spread.

- 2026-12-28 source review amendment. The removed trade task preselected recipients for a walkthrough fixture but also reset the recipient flag on each real mount. Losing the reset can reopen a stale recipient picker instead of the counter composer. Preserve the original mount reset without a lesson target. Add the existing testApprovedTableIncomingCounter journey to the focused tips lane for this specific regression risk. No expansion to submission or recipient-device behavior.
- Removed the complete lesson module, shell hooks, overlay targets, lobby entry and fixture, standalone-only tests, shortcuts and catalogs. Updated the surviving lobby and Settings assertions. A selector cross-check found no remaining catalog references to the removed tests. Source and current owner-doc searches found no live standalone flow. The shared action spread keeps an unrelated local hit-target edit out of this patch.
- Fresh architecture review inspected DEBUG fixture seeding, state and diagnostics, production trade state and the source/doc scan. After the correction it passed. A separate Release simulator build from tracked source plus only this patch passed. A strings scan of the packaged extension and support framework found Settings, Rules and manual help identifiers and none of the old route, overlay or lesson markers.
- The Large lobby route passed (output/retire-large-1). All three images show centered Settings, Setup and Development cards. The return to the lobby passed. The first Accessibility Medium run failed before opening the extension. Inspected summary, runner log, activities, hierarchy and still. A drawer coordinate tap missed the game during scrolling and the still shows the Apple Cash sheet instead. Use XCTest's identified, hittable app cell for a focused retry instead of a cached screen coordinate. No product change. Cold launches are unusually slow on the shared simulator host. Keep the normal-size product assertions unchanged.
- Both the workspace Debug build (`make build`) and isolated simulator Release build passed. The isolated test log records 85 passes, zero failures across AppPreferences, GameModeResolver, GamePreRollInspection, GamePurchaseTutorial, GameRoadBuildingProduction, GameScreenModelBuilder, GameStealPresentation, GameTradePanelModelBuilder, LobbyDriverViewModelDebugLaunch, LobbyReconciliationHandoff, ReliabilityActionIntegration and StatePublicationHandoff. The independent test fixture initializer is DEBUG-only. No CoreGame, transport, or stored preference changes.
- The real first-open opt-out passed in output/preserve-large-1. The behavioral review spotted one old opt-in sentence in UI flows. Corrected the list of available reference surfaces to Rules, manual ⓘ help and required game guidance. Fixed the previous plan’s link to the renamed section.
- Accessibility Medium attempt 2 reached the game, verified the lobby and Setup text. The failure still and accessibility hierarchy show Setup expanded above the viewport and Development cards collapsed, despite a recorded tap after scrolling. The test did not wait for Setup to collapse or the next row to stop moving. For the last focused attempt, wait for the Setup paragraph to disappear and a stationary, hittable heading before tapping. Same product, text and navigation assertions. Manual help passed at Large including trade drafts, awards and deck reference.
- All three Large regression journeys in output/preserve-large-1 passed with matching installed and built extension hashes (7e893fb0…). The incoming trade opened Counter, allowed edits, preserved the visible hand, verified the recipient and returned without sending. The Large lobby and Rules proof (d4f22a53…) predates the separate trade mount correction and exercises no trade code. The Large test phone is shut down.
- Accessibility Medium passed in output/retire-accessibility-medium-3 (baf38b84… installed and built). Inspected all six native captures. The centered Settings button sits beneath Start Game. Both Rules answers are readable in full, including at the larger size after scrolling. Both used test phones are shut down and the Simulator app is closed. Fresh behavioral review passed the final patch, exact Rules copy, opt-out persistence, manual help, counter, cancellations and retained board/drafts against raw test results and launch preferences.
- Fresh product-UX review opened all six lobby and Rules images, manifests, XCUITest assertions and design/flow guidance. The upper-left record control remains available, the lobby has only Settings below the primary action and Rules keeps its Back control visible at both text sizes.
- Fresh constraint audit passed RW-001 through RW-004 after reviewing the scoped patch, owner docs and supersession notes, remaining symbol and catalog searches, build logs, all five XCResult summaries with no skips, matching per-run install hashes and native screenshots.
- The scoped verification contract, doc freshness and diff checks passed. The repository completion gate accepted this contract and stopped at harness-audit on unrelated validation profile and reviewer declarations and unowned files in the bubbles17 and ipad workbenches. The Debug build passed independently. Left other plans and workbench files intact. No device testing or repository-wide signoff.
