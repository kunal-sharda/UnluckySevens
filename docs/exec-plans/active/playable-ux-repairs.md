# Playable UX repairs

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: The owner selected the blocker and items 1, 3, 9 and 11 in the [playable UX audit](playable-ux-audit.md). Restore existing interaction contracts without changing rules, protocol, dice acknowledgment, Dev purchase taps or unrelated audit findings.

## Locked proof
- Run GameSetupPlacementModelTests, SetupInteractionResolverTests, GameBoardCommitCoordinatorTests, GameModeResolverTests, GameDevCardPanelModelBuilderTests, GamePhysicalTurnHeaderPromptResolverTests and LobbyScreenModelBuilderTests through the generated workspace.
- Use the iPhone screenshot harness with scripts/ui-screenshot-catalog-playable-ux-repairs.txt at Large. Inspect both pre-roll resource card picks, Cancel, canonical play and return, setup selection/commit, lobby warnings, build and seven help. Verify second-pair copy and target replacement in focused model tests. Check End turn during blocked purchase and owned inspection through scripts/ui-screenshot-catalog-mixed-purchases.txt at accessibility-medium. Source-check compact adaptation, eligibility, unchanged post-roll controls and discard exclusion. No real-device or delivery claim.
- Inspect failure summary, log, hierarchy and still before up to two focused retries per route. Stop for product failures or exhausted budget. Record diagnostics before retries. Run doc freshness, fresh reviews, simulator cleanup and standard gate.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| UR-001 | observable | UI flows and audit blocker | Both pre-roll resource choices can cancel and play, then roll | Canonical state evidence and XCUITest controls | report:resource | pass | Preserve post-roll path |
| UR-002 | observable | UI flows and audit 1 | Guidance before first-pair selections, confirmation for either pair | Setup model, commit tests and setup journey | report:setup | pass | No extra publication |
| UR-003 | judgment | DESIGN and audit 3, 11 | Shared amber prompt with help and stable End turn | Build, seven and accessibility mixed captures and assertions | report:header | pass | Exclude setup and active discard |
| UR-004 | judgment | Audit 9 | Warning precedes action, controls still reachable | Lobby lifecycle and source | report:lobby | pass | Preserve action availability |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:review |
| behavioral | yes | pass | report:review |
| product-ux | yes | pass | report:review |
<!-- fresh-review:end -->

## Living record
The [audit](playable-ux-audit.md) reproduced both pre-roll failures at revision 8. Preserve the original UI-test fixture, use only canonical actions and check gameplay evidence after each transition. Separate unrelated discovery edits from this work.

## Validation
Isolated checkout at 13b5f1b excludes concurrent player tab work. After canonical generation all 52 focused tests in the seven suites passed. Includes setup retargeting and first and second placement guidance. No change to dice continuation or Dev purchase gestures. UI flows now locates warnings above the affected action. Existing design, architecture and decision contracts are unchanged.

Large1 stopped in the Monopoly test. The failure summary, log, hierarchy and still show the selected resource and enabled Play, then Roll at revision 9. The new assertion omitted the revision suffix on “Published monopoly play rev9”. Correct the test for both resources and repeat the interrupted catalog, with no app change.

Large2 on iPhone 17 at Large, matching da8091eb, passed both resource cards and setup. Inspected picker and Roll captures. Each Cancel preserved revision 8 and each Play advanced to 9 consuming one chosen card while remaining at needsRoll. Inspected both pairs of before/selected setup captures. Guidance changed to the confirmation cue with no publication, then second taps advanced revision 3 to 4 to 5. The lobby test passed ordering, but both warning captures clipped the bottom of Settings. Within UR-004, reclaim 24 pt of the pre-table gap on warning states only and check Settings containment and hittability in a focused rerun. No action or island size change.

Build help assertions passed, but the selected-road image put the text roughly 49 pt left of center due to a redundant trailing reserve beside Help. Within UR-003, keep the leading reserve and remove the extra trailing allowance only with Help and End turn. Repeat selected road and help with a center assertion. The no-End forced header uses neither reserve and the no-help header retains both.

Large2 also passed the seven journey. Discard retained its unlined title and selected count. Robber and victim help opened and closed, with the victim prompt wrapping above the amber line and clear of the info target. All six journeys passed. The polish run supersedes the lobby and Build images in large2.

Polish and ax match built/installed 942d503f at Large and accessibility-medium respectively. Inspected the three lobby, four construction and five larger-text captures. Full warnings, Join/Start and Settings fit together. The selected road has its amber line and help, the prompt center passed the 12 pt tolerance, and all three Build help pages returned without changing action evidence or board geometry. At larger text, End turn matched its idle frame during blocked purchase and owned inspection. The local gallery contains 23 captures. Original accessibility-medium restored, iPhone 17 shut down and Simulator absent. No physical-device or multiplayer proof.

Behavioral review passed after inspecting the diff, 52 tests, six Large journeys and canonical evidence. Runtime proof is from the repair-only checkout at 13b5f1b. The independent player chevrons and live Build tray landed during validation. Their changes to supply diagnostics, separate tests and build controls are outside the reviewed slice. Use the combined branch for the final gate.

Fresh UX and constraint reviews passed UR-001 through UR-004 against the scoped diff, tests, state evidence and 23 captures. Compact layout was source-reviewed. The tests check return to an enabled Roll button without rolling. Doc freshness and diff checks passed. Shared-checkout harness preflight flagged four existing unowned iPad design files in the ignored workbench. Preserve them and run the standard gate on a clean worktree at aa76ef8 with this diff and the existing evidence directory.

The combined standard gate passed on aa76ef8 with this patch, including harness audit, doc freshness, canonical generation and extension build. No historical cleanup deferred.
