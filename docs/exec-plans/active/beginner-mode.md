# Beginner Mode for [#55](https://github.com/kunal-sharda/UnluckySevens/issues/55)

## Purpose and Outcome
Teach the objective before the first decision and help beginners find controls before they have to use them. Extends [integrated help](gameplay-tips-integration.md) and [lobby choice](tutorial-opt-in-integration.md). Keep uncoached TestFlight observations in #8.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: The owner approved the curriculum. Combining scoring, placement and a new reference entry on one small screen still requires a visual decision.

## Context and Boundaries
Reuse [current help](../../product-specs/ui-flows.md#contextual-tutorial-pop-ups-and-tabletop-discoverability), local preferences, Core outputs and read-only costs. No rules, new message state or changes to the independent Build Costs artwork trial. Preserve prior opt-outs and manual help. Tips never block receipt of a new turn.

## Milestones / Plan of Work
1. DEBUG lobby choice, one combined first settlement and scoring lesson, optional direct Build Costs inspection. Use existing first-settlement cadence and help control.
2. After approval implement the approved sequence below. Each lesson once per local learner, no consecutive automatic panels. Merge related topics, defer others to the next relevant action, drop obsolete prompts. Keep per-topic controls, reset, global disable and manual replay.
3. Verify persistence, interruption, privacy and actionable timing before production acceptance. Update UI flows and design then.

| Moment | Teaching |
| --- | --- |
| First expanded lobby | Explicit teach or skip choice, point to ⓘ. |
| First placement | 10 VP on your turn, scoring pieces, awards and cards, resource and trade loop, check costs, odds and location. |
| First road and second settlement | Expand toward another spot, explain shuffled then reversed order, coverage and starting resources. |
| First resources and first production | Point to hand. Explain matching numbers on anyone’s roll and city yield. |
| First turn, post-roll, first end | Roll, trade, build, expand, end. Point to player names, Bank supply and Dev purchase. Hint that cards carry over. |
| First affordable build, first shortage | Point to Build or suggest trading when available. On opening Build explain costs and supply. |
| First regular road, settlement, city | Connections and blocking, spacing and VP, productive upgrades and returned piece. |
| First outgoing, incoming and Bank trades, first port | Offer, recipients, accept or decline, 4 for 1 and port discounts. |
| First seven, discard, move, victim | No production. Combine with immediate task. Keep useful cards, block production, steal randomly. |
| First draw and each new type | Merge timing and stack location with first effect. Knight, Road Building, Year of Plenty, Monopoly, hidden VP. |
| Four continuous roads, two played Knights | Quiet award hints with thresholds, transfers and ties. |
| Own details and eight private points | Public versus private score and a private reminder of the win condition. |

## Approval Gate
Owner reviews up to three native states per round, two rounds maximum. Stop before production, fresh review and completion gate pending approval.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| BEG-001 | mechanical | #55 | Debug isolation, no rule or protocol changes | Source, Swift parse, shell syntax, diff and doc freshness | report:DEBUG flag and source checks below | pass | Preview |
| BEG-002 | observable | owner | Explicit opt-in, combined lesson, costs and return without sending | iPhone Large catalog beginner routes, canonical generation and matching installed build | report:20261230T063604Z-iphone, two fixture journeys below | pass | Preview |
| BEG-003 | judgment | owner | Understandable goal, compact lesson and discoverable reference | Owner reviews three captures | pending | pending | Approval gate |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | After approval |
| behavioral | yes | pending | After approval |
| product-ux | yes | pending | After approval |
| architecture | no | not-applicable | Local UI only |
<!-- fresh-review:end -->

## Living Record
- Progress. Curriculum approved. First comparison in progress.
- Decisions. Lock iPhone Large lobby-ready and setup-placement via scripts/ui-screenshot-catalog-beginner.txt. One initial run and at most two diagnosed retries per failure. No expansion. Lock production evidence before that phase.
- Discoveries. Setup uses a piece rail without the normal Build Costs action. Offer the real reference in the combined lesson, also reachable from setup ⓘ.

## Validation and Outcome
Swift frontend parsing for the four changed Swift files, bash syntax for the runner, git whitespace and make doc-freshness passed. The new catalog exercises independent lobby and setup fixtures, not cross-process preference persistence. The scoring disclosure shares panel state across scroll fallback. Native validation results follow. No production behavior, durable validation policy or release change. Leave UI flows, DESIGN, QA, README and history as-is for this preview.

Owner authorized preview. First native build matched the installation. Lobby test timed out at prepareExpandedScreenshot (line 8480) despite 402 × 748 usable canvas. Retry with existing DEBUG opt-in fixture and clean chrome, checking visual choice and dismissal only. Leave production expansion eligibility outside preview proof. No changes to host behavior.

Attempt 2 (20261230T062511Z) ended with signal TERM and a shutdown iPhone during a concurrent simulator catalog. Rebooted the target to finish diagnostic export and verified accessibility-medium restoration. Serialize final retry after the competing catalog, explicitly scoped to the same iPhone. Stop if the lobby fails again.

Round 1 passed both native preview routes on iPhone 17 at Large, 20261230T063604Z-iphone. Built and installed extension hashes match. Inspected the three attachments. Both choices and the full collapsed opening fit. The reference has spare space below Awards. Verified opt-in labels and dismissal, scoring disclosure, opening and closing costs, no immediate repeat, manual reopening and unchanged action evidence. DEBUG fixture only, no automatic lobby eligibility or cross-game persistence claim. Restored accessibility-medium and verified the selected phone shut down and Simulator absent. Owner visual decision pending. No fresh reviews or completion gate at this checkpoint.
