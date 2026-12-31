# Independent pile discovery (#55, #63)

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: User requested independent discovery and matching bar terminology. Keep one existing lesson, topic and manual path. Separate visual checkpoint in discovery-cues.md.

## Locked proof
AppPreferencesTests for both orders, recreation, duplicate actions, legacy reads, reset and opt-out. Native iPhone 17 Large testAutomaticDevBankTeaching for real combined copy, Bank toggle and Dev inspection. Initial run and at most two diagnosed retries. Source-check action routing, accessible example and no game state changes. UI flows and DESIGN, doc freshness, independent constraint/behavioral/product UX review then standard gate. No field or device claim.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| PD-001 | mechanical | owner | Piles discovered independently, one combined read, opt-outs preserved | Preference tests and event source | report:prefs | pass | No game data |
| PD-002 | observable | owner | Supply bars explained accurately | Native combined lesson and accessible copy | report:bank | pass | No purchase changes |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:review |
| behavioral | yes | pass | report:review |
| product-ux | yes | pass | report:review |
<!-- fresh-review:end -->

## Progress
Locked before edits. Old combined reads cannot distinguish viewing the explanation from a Bank tap. Preserve them to avoid replaying a dismissed lesson.

2026-12-31: Initial harness build succeeded, but fresh simulator migration was followed by stalled Messages prelaunch (no tests started). Stopped only the affected simulator. Retry using the migrated target, serialized after the unit lane.

Attempt 2 (052309) exposed a harness issue. The visible modal lesson hid the underlying fixture from accessibility. The drawer fallback tapped the composer behind the modal. Recognize uls.setupHelp.panel as a launch surface and verify fixture evidence immediately after dismissal. Keep all interaction assertions. 22/22 AppPreferencesTests passed including both new tests in /tmp/uls-pile-unit.log.

Attempt 3 passed in output/ui-screenshot-harness/20261231T053348Z-iphone (matching extension hashes, Large). Inspected the full three-segment example and both dismissal controls. The harness verifies the new segment wording, fixture identity after dismissal, supply reveal, opt-out, inspection without action and double-tap purchase. Pile discoveries are local IDs only. A blocked Dev tap does not count. Re-enabling the individual tip or all tips clears both discoveries. No change to purchase eligibility, rules or transport.

Fresh review on the final diff: constraint auditor passed PD-001/002 against the preference log, installed manifest and native evidence. Behavioral passed the 22 tests, source routing and XCResult interaction assertions. Product UX passed native layout and accessibility copy. Both dedicated targets shut down, Simulator absent. DESIGN and UI flows changed. No architecture, decisions, QA procedure or historical changes. The working tree has four unrelated unowned iPad workbench files. Run the standard gate on the matching clean production diff without changing those files.

Standard completion gate passed on the matching clean diff after linking local output for historical plan evidence. Initial isolated audit lacked that evidence. Contract, harness audit, doc freshness, canonical generation and build all passed. No uncoached field verification.
