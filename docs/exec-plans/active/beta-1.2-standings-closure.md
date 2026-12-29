# Beta 1.2 player standings
## Purpose and Outcome
Verify [#19](https://github.com/kunal-sharda/UnluckySevens/issues/19) following the [sprint](beta-1.2-verification-sprint.md). Retain the approved wooden tabs and private score breakdown. #42 and #22 own broader identity and non-color ownership work.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: Verify existing approved composition. Only mechanical corrections to demonstrated fit or identity failures, recorded first. Stop before a new design.

## Locked proof
- iPhone 17 Messages, Large and Accessibility Medium. Stress four current seats with two matching prefixes, equal scores, a non-Latin name and a synthetic ten-point local score derived by Core. Verify full accessibility, 44pt nonoverlapping targets, drill-in and safe return, same board and no game actions. Also capture a real compact pre-roll route into expanded three-player inspection and return at Large. Compare native captures and manifests. Reuse prior setup, score help and ordinary mixed-turn proof.
- Run Core query, lifecycle, award, dev and victory tests and Messages details, status, screen, fixture, pre-roll, lifecycle presentation and mode tests. Review scoring, resignation, privacy, goal and game-over source. Inspect each failure before any targeted retry per QA. Build, independent reviews, diff, freshness, cleanup and selected completion gate. Track field proof under #8.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| ST-001 | mechanical | #19 | Core scores, secrecy, lifecycle and handoff preserved | Source and focused tests | report:scores | pass | No new rule logic |
| ST-002 | observable | #19 | Named tappable seats and safe inspection across supported host routes | Native journeys and manifests | report:seats | pass | Preserve board |
| ST-003 | judgment | #19 | Similar names, localized identity and digits readable independent of color | Native image review at both sizes | report:fit | pass | No layout redesign |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:st_audit |
| architecture | no | not-applicable | Existing projection only |
| behavioral | yes | pass | report:st_behavior |
| product-ux | yes | pass | report:st_ux |
<!-- fresh-review:end -->

## Living Record
- 2026-12-29. Locked scope before changes. Test-only synthetic state stresses typography, not a legal progression through a win.
- Command set: swift test --package-path Packages/ULS_CoreGame --filter 'CoreGameViewQueriesV1Tests|GameLifecycleV1Tests|TurnAwardsV1Tests|TurnDevCardsV1Tests|TurnVictoryV1Tests' passed 45/45. VictoryV1.swift owns the settlement, city, revealed card and 2-point award formula. GameScreenModelBuilder.makeGameInfo reads those scores and public counts, adding award labels. GameShellStatusLineResolver handles spectator orientation. The tab and details use the viewer's private VP count only locally. Standard ten-point handoff includes pre-roll awards, two purchases, resignation and off-turn deferral. No target, state or wire changes.
- Run scripts/ui-screenshot-catalog-standings.txt through bash ./scripts/run-ui-screenshot-catalog.sh iphone at Large, first row at Accessibility Medium. Generate with bash ./scripts/gen.sh before xcodebuild test in the workspace scheme, MessagesExtensionTests only for GamePreRollInspectionTests, GamePlayerDetailsTests, GameShellStatusLineResolverTests, GameScreenModelBuilderTests, UXTestingFixturesTests, GameLifecycleActionPresentationTests, GameModeResolverTests. Prior [table integration](approved-table-ui-integration.md) and [help closure](beta-1.2-costs-help-closure.md) cover setup continuity, players, visible help and selection privacy.
- 2026-12-29 amendment, #19 ST-003. Diagnostic s19-a1 (835d9882da63) passed behavior including all four selections, but native review found an ellipsis in place of 10, initials touching the rings and indistinct alexan… / alexa… tabs at Accessibility Medium. Keep the same frames. Fit the score and initial locally and preserve distinguishing characters on similar names. Fit full detail identity without an inserted hyphen. Verify with the same two-size journeys and focused name tests. Non-score details typography (e.g. narrow Monopoly caption) remains separate under #42.
- s19-a2, matching install 185c41961090. Accessibility Medium now shows al…17 and al…27, the Japanese initial, readable 10 and the correct tapped username. All targets, four private/public checks, board and action checks pass. Core allows names up to 24 characters. Preserve wrapping in details if a long name cannot fit at the smaller heading size. Retain the same fit checks at both sizes.
- Final Large s19-l1 matched install 6d223d975e06. Both catalog rows passed. All four names fit, both 2 VP scores and the owner's 10 are readable. Sheet shows alexander_17 and 2 shown VP. XCUITest asserted every seat's access and detail value (including hiding Alice's private card), bounds, height, nonoverlap, no publication, same frame and mount. The real compact prompt offers Inspect Board, then the expanded ocean shows Maya 4, Theo 2, You 5 with a highlighted active tab. Back to Roll returned safely. Compact dice art is partly clipped above Inspect Board, outside score treatment. See #3 for compact visual regression follow-up.
- Final Accessibility Medium s19-a3 matched the same extension SHA-256 6d223d975e0652a819708174480e400dd7efba79d413364e61d2e00daf6fceb5. Inspected all six final native images across the two sizes. Distinct al…17 / al…27 tabs, readable 10, initials inside the rings, full name in details. Same assertions passed at Large and Accessibility Medium. #3 now includes compact dice follow-up. Exact duplicate display names, transcript and identifying pieces by touch or without color are separate #42/#22 scope. DESIGN.md records text fit. No product flow, QA policy, rule or architecture change.
- Focused Messages tests passed 59/59 (/tmp/uls-s19-unit-1.log), including common suffix differentiation and full public projection across viewers. Core passed 45/45 (/tmp/uls-s19-core.log). Fresh st_ux checked all six native images, manifests, navigation and code and passed both ST-002 and ST-003.
- Fresh st_behavior passed ST-001 and ST-002 after reading the score source, private and public model logic, tests and logs, three xcresults and matching manifests, and the before and after compact action evidence with revision 8 and the same state hash. Test phone shut down and Simulator GUI absent. Separate ULS17Words session left to its owner.
- 2026-12-29, audit correction ST-003. st_audit passed ST-001/002 and captured cases, then found that alexander_17 and alexander_117 can both compact to al…17. Stop backing up from the first difference for a one-character remainder. Cover the unequal length and strict-prefix cases in the focused name test. No changes to the rendered inputs for either simulator run. Repeat the same Messages suites, build and audit for the pure string correction.
- st_audit passed ST-001/002 after inspecting the contracts, focused tests, prior proof, manifests, six images and all three xcresults. Reaudit passed ST-003 after removing the collision. /tmp/uls-s19-unit-2.log passed 59/59 including unchanged visual fixture strings, strict prefix and unequal suffix cases. The last pure string adjustment was covered by the focused tests, not a new simulator screenshot. Simulator and GUI cleanup reconfirmed.
- Both make build runs, scoped verification contract, doc freshness and git diff --check passed. make completion-gate stopped in the unrelated global harness audit (three existing preview contract schema failures and four unowned iPad workbench files, as in the preceding sprint). No repo-wide pass claimed. Close only #19 on issue-scoped simulator proof per pre-launch QA, with a linked #8 field row before closure.
