# Beta 1.2 Build tray and live piece supply
## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: Production UI and a read-only Core query require standard validation. Owner approved the shadowless round 5 toolbar and chooser (preview branch 0d67d4a) and requested production integration and live supply. Supersedes the earlier available-only display. Preserve action legality, board mount and separate reference.

## Locked proof
Core query and reducer tests (CoreGameViewQueriesV1Tests, TurnBuildRulesV1Tests, CoreBuildCostConsistencyV1Tests), GameScreenModelBuilderTests including committed builds, actor changes, exhausted stock and city return. iPhone 17 Large mixed purchases and city upgrade/reopen through the Messages catalog. Inspect the toolbar, reference, mixed and updated chooser. Source check the unshaded toolbar art and count projection. Initial attempt plus two diagnosed retries per route. Fresh architecture, behavioral, product UX and constraint reviews, diff, doc freshness and standard completion gate. No protocol, validation, rule or forced flow changes.
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| BT-001 | judgment | owner | Approved player-colored tray, ship and scroll without shadows | Compare Messages captures and source with round 5 | report:art | pass | Approved visual direction |
| BT-002 | mechanical | owner | Derive supply from current state and actor including upgrades and limits | Core and presentation tests | report:counts | pass | No independent UI counters |
| BT-003 | observable | owner | Readable stock including blocked builds and fresh counts after a committed build | Mixed and upgrade journeys, reference and cancellation assertions | report:messages | pass | Keep authorization in Core |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:tray-audit |
| architecture | yes | pass | report:core-boundary |
| behavioral | yes | pass | report:stock-journey |
| product-ux | yes | pass | report:chooser-review |
<!-- fresh-review:end -->

## Progress
Proof locked on beta-1.2 base 26e3a87. Use an isolated worktree to avoid unrelated in-flight edits.

Implemented production artwork and chooser without preview switches. Build shelf and diagnostic text consume the same read-only Core stock query. VoiceOver includes the count and cost or blocker. Added mixed supply and city reopen assertions plus reducer-driven projection tests. Updated DESIGN, decisions, UI flows and QA. Focused Swift package run passed all 22 tests (CoreGameViewQueriesV1Tests, TurnBuildRulesV1Tests, CoreBuildCostConsistencyV1Tests).
Fresh architecture review passed. Inspected owner docs, diff, shell, Core queries, reducer, validation and package log. Supply follows committed ownership with no wire, validation or secrecy changes.

iPhone 17 Large catalog 20261231T062303Z-iphone, matching built and installed f2f41cf2… hashes. Mixed purchase route passed. Reviewed 01, 02, 03. The 1050×466 footer crop from (78,2156) matches the approved no-shadow crop byte for byte. All costs and VP, Road and City buttons, noninteractive Settlement with four left and Need 1 Sheep, board stability and cancel assertions passed. The chooser reads only the live presentation model.

Both routes in scripts/ui-screenshot-catalog-build-supply-live.txt passed first attempt on the same binary. Reviewed Before and After city upgrade attachments. Reopening after the two-tap commit advanced revision 9 to 10 and changed 12/4/3 to 12/5/2. City became read-only with Need 1 Ore. No live message was sent. The workspace GameScreenModelBuilderTests passed 18/18 without skips (build-for-testing and test-without-building). Sequential road, settlement and upgrade projections: 12/4/3 → 11/4/3 → 11/3/3 → 11/4/2. Also covered switching actor, original state and the five-settlement limit. Temporary simulator removed, Simulator absent.

Fresh product UX review passed after inspecting the approved crop, all five production captures, source diff, design, flows and XCUITest assertions. Count, cost, blocker and button semantics were checked, with no claim of a spoken VoiceOver or accessibility-size run. No historical cleanup required. Architecture and setup docs remain current because boundaries and setup did not change.
Fresh behavioral review passed BT-002 and BT-003 after checking Core, model and UI diffs, owner docs, test logs, manifest, mixed and upgrade images. No blockers.
Fresh constraint audit passed BT-001 through BT-003 after inspecting the plan, owners, diff, catalog, all three logs, manifest, approved crop and five screenshots. No blockers.
The first gate invocation stopped at contract parsing because the rationale lacked the required label. Labeled the existing rationale and reran the same gate.
The isolated harness audit stopped on absent October evidence for an unrelated active plan. Automatic review rejected linking the historical artifacts. Run the final gate in the original beta-1.2 workspace with its existing evidence. No historical files changed.

Beta 1.2 delivery: the selected contract passed in the main workspace. The repository-wide completion gate stopped at harness-audit on four pre-existing unowned iPad design files (stamp-originals.zip, tree-and-road.png, tree-and-road.pdf and stamps-and-drawing-ideas.zip). Left those files untouched. Standalone make build passed including canonical generation, doc freshness and MessagesExtension build. Scoped tests and reviews passed, global gate remains blocked. The staged patch excludes unrelated active UI repairs.
