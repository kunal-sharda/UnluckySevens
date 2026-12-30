# Retire skipped beta journeys

## Execution Settings
- Validation profile: `lightweight`
- Delivery posture: `direct`
- Rationale: Only remove unconditional skips and unreachable helpers, repair catalog references and QA guidance following [the reset](beta-reset.md). No runtime changes.

## Proof
Compare test bodies to the baseline, resolve every entry in the three edited catalogs to a distinct enabled method per catalog, check active references, generate via gen.sh and build for testing on generic iOS Simulator. Check diff, freshness and completion gate. No UI changes or new claims about runtime behavior.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| C-001 | mechanical | beta cleanup | Retire only disabled tests and dead helpers, preserve live routes | Source comparison, catalog scan and build for testing | report:Verification below | pass | Harness only |
<!-- verification-contract:end -->

<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | no | pending | report:Verification below |
<!-- fresh-review:end -->

## Verification
Against c683210, removed eight tests beginning with unconditional XCTSkipIf(true) and four unreferenced private helpers. Compared all 183 retained test bodies byte for byte. All 4 recovery, 16 iPhone and 1 launch entries resolve uniquely within each catalog, with no retired references in live guides, active plans, scripts or UI tests. The isolated UnluckySevens scheme passed build-for-testing for generic iOS Simulator after generation. No simulator journeys rerun. Independent review is optional for this test-only change.

Diff, freshness and the scoped contract passed. The global gate stopped on the same unrelated harness issues as beta-reset (grouped-build-supply-preview rationale, player-strip-tool-mat-preview profile, setup-build-chooser-preview required reviewer and four ignored iPad design files). Preserved those files and review decisions.
