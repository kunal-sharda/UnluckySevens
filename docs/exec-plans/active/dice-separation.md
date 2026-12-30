# Beta 1.2 dice playback correction

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: Correct a visible intersection and make ordinary fixture launches match game entry. Preserve the production expansion guard and the original game result.

## Scope and proof
The old paths swap sides twice. The roll-only fixture inherited a compact exception for Inspect Board. Separate paths by the rotating cube bounds and opt into compact entry only for explicit tests.
Run MessagesExtensionTests, iPhone 17 Large expanded and compact roll catalog recordings, inspect motion and check separation, review diff and run doc freshness and completion gate. Two diagnosed retries maximum per failed route.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| C-001 | mechanical | owner roll | Rotating dice remain separate throughout both paths | Extension geometry tests | report:Verification below | pass | Cover unequal bounce timings |
| C-002 | observable | owner compact | Normal fixture opens expanded and forced compact expands before play | Both simulator journeys and recordings | report:Verification below | pass | Preserve Inspect Board coverage |
| C-003 | observable | owner playback | Visible separation and correct 3 and 2 with a single revision advance | Inspect frames and journey assertions | report:Verification below | pass | Show actual playback |
<!-- verification-contract:end -->

<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:Verification below |
| behavioral | yes | pass | report:Verification below |
| product-ux | yes | pass | report:Verification below |
<!-- fresh-review:end -->

## Verification
- C-001. Generic simulator build passed. All 529 extension tests passed including the corner-clearance regression. The camera preserves X and each path is linear in X between impacts. Subtracting the full cube diagonal from the closest center spacing leaves over 0.41 scene units at any relative timing.
- C-002/C-003. Both catalog journeys passed first try. Inspected native recordings including expansion before bowl presentation, bounce, settle and continuation. Each read Rolled 3 and 2 and advanced 8 to 9 once. For the 1206 px wide captures, counted the blank columns between bright dice pixels across the center within the bowl band (39 to 71 percent of screen height, RGB above 175/155/105). Expanded 64.245–68.975 s gave 98 frames with minimum 80 px. Compact 63.395–67.640 s gave 82 frames with minimum 82 px. This image check complements the independent rotation bound. No device or release claim.
- Fresh constraint, behavioral and product-UX audit passed C-001 through C-003 after independent inspection of the diff, owner docs, manifest, four contact sheets, frame measurements, build and tests. The separate compact Inspect Board route retains its opt-in and was outside this run. Temporary simulator removed.
- Doc freshness, diff and scoped contract checks passed. The repository completion gate stopped in the harness audit on existing unrelated plan metadata errors and four unowned iPad workbench files.
