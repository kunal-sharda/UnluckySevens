# Retire the superseded Build Costs mockup

## Purpose and Outcome
Close the [old pickup experiment](beta-1.2-build-guide-preview.md). Keep the [accepted #13 reference](beta-1.2-costs-help-closure.md) and current footer unchanged.

## Execution Settings
- Validation profile: `lightweight`
- Delivery posture: `direct`
- Rationale: remove an isolated DEBUG override and its dedicated harness. Preserve the existing non-preview branches verbatim. No new design or gameplay behavior.

## Locked proof
Check for obsolete symbols, review fallback branches, run the mixed-purchases iPhone catalog at Large and inspect its planning screenshot. Use the QA retry budget with diagnosis before any retry. Run doc freshness and completion gate.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| PR-001 | mechanical | #13 | No remaining override, assets or preview-only harness | Diff and repository scan | report:scan | pass | Preserve ordinary reference |
| PR-002 | observable | #13 | Four costs, dismissal, stable board and legal choices | Mixed purchase XCUITest and capture inspection | report:journey | pass | Current footer stays intact |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | no | not-applicable | Isolated obsolete DEBUG cleanup |
| architecture | no | not-applicable | No boundary changes |
| behavioral | no | not-applicable | No production behavior change |
| product-ux | no | not-applicable | No visual change |
<!-- fresh-review:end -->

## Living Record
The November mockup predates the December footer. Its old setup looked for a card inside the Build chooser, where only legal pieces now appear. The obsolete preference could suppress the current sheet in debug builds.

The source scan found the mockup's DEBUG-only award helper had no other callers. Remove it too and regenerate/build after this deletion. The running mixed-purchase check uses the same reference implementation. There is no call site for the helper in that build. Reviewed the preserved Swift branches and the footer and planning reference are untouched. No changes to current design, flows, rules, QA instructions or architecture.

PR-001 passed. No remaining preview symbols, preference, asset or harness references in app, tests or scripts. Final make build passed. PR-002 passed in 20261231T045416Z-iphone on iPhone 17 at Large (one pass, no skips, matching 2845c5a6… install). Inspected 02 Planning costs. Four rows and the awards disclosure fit above the hand. The test confirmed board continuity, no game submission and only Road and City in the fixture's chooser. Simulator shut down and Simulator process absent.

The local completion contract passed. The workspace audit reported four pre-existing unowned iPad design files. Preserve those files and check the committed tree separately.
