# Beta 1.2 layout repairs (#3, #22)

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: restore clipped content in established controls. No new gameplay or board visual direction.

## Scope and proof
Keep unrelated beginner and build guide edits intact. Run the Messages screenshot harness on iPhone 17 with testPreRollMapInspectionExpandsCompactRollOnly at Large, testScoreHelpPreviewLargeText at XXXL and testPlayedCardsAccessibilityLayout at Accessibility Medium. Check geometry, inspect native captures, preserve actions and state. One diagnosed retry per failed route. Run diff/doc checks, independent constraint and UX review and completion gate. Wider board ownership gets a separate checkpoint under the color audit. #3 and #22 remain open until wider coverage is proven.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| LAY-001 | observable | #3 | Roll dice and label visible above Inspect, full End turn | Compact and XXXL harness and inspection | report:compact-and-header | pass | Native layouts |
| LAY-002 | observable | #22 | Readable Monopoly with intact counts | AX Medium fixture and inspection | report:cards3 | pass | Player details |
| LAY-003 | observable | #3 | Distinct rendered families and visible board pieces across three sizes, readable public rail | Renderer tests and map inspection | report:rail-and-render | pass | Production render paths |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:layout-audit-2026-12-30 |
| product-ux | yes | pass | report:layout-audit-2026-12-30 |
<!-- fresh-review:end -->

## Living record
#17 and #55 closed after reviewing passing continuation and gameplay tips contracts and verifying field handoff to #63. Both read back closed in Beta 1.2. No new human or delivery results.

### #3 coverage amendment
The source ticket explicitly requires representative production board, bubble and device compositions plus the AX Medium public rail. Existing snapshot tests accepted dimensions alone. Freeze the additional proof to GameBoardSnapshotRendererTests and TranscriptBubbleImageRendererTests (production output differences across five families and placed vs empty pieces at compact, standard phone and tablet sizes), and testPreRollMapInspectionAtAccessibilitySize for the current rail. Use the same harness and one diagnosed correction. No redesign.

Compact and header passed on the isolated iPhone 17. Both dice, Roll Dice and Inspect Board appear separately. The map return preserves canonical evidence. The XXXL Starting deck help control capture shows full End turn and retained Bank and Dev captions. Build and install identities match in the respective manifests. Local harness default scoped to target-only after noticing another simultaneous simulator run. No harness default change for delivery.

Cards attempt 1: xcresult and exported failure diagnostics show an invalid geometry assumption. SwiftUI reports the ignored-children accessibility element around its content (87.33 pt), not the full grid track. The simulator still shows both names on one line at AX Medium. Check distinct peers in one row with equal heights and intact counts, then inspect the attachment. No product change.

Cards attempt 2 passed at accessibility-medium. The two adjacent labels are equal height with intact counts. The accessibility map fixture shows Bank and Dev Cards in full. Three board and seven transcript renderer tests passed including the placed versus empty board comparison and pairwise five-family differences. Evidence is local under the isolated checkout output folders compact, header, cards2, rail and render.xcresult. Product logic, tutorial and reference edits outside this slice are excluded.

### 2026-12-30 containment amendment
The passed cards2 native image shows Plenty, Roads and VP rendering past the lower edge of the sheet. This is a separate production defect exposed by the additional rows. Explicitly clip to the scroll viewport and sheet, then check the same AX Medium fixture before and after scrolling to VP. Retain one scoped run for this added requirement and one diagnosed harness correction if needed. No expansion of ownership work.

Cards3 supersedes cards2. The two inspected AX Medium captures keep cards within the scroll viewport and show the VP card and win rate after scrolling. Closing preserved canonical evidence. The fresh layout auditor passed LAY-001 through LAY-003 and product UX after reviewing all four passing manifests, attachments and 10 renderer results. No field-validation claim.

Scoped contract, diff and doc freshness passed. The global completion gate stopped before its build at pre-existing plan metadata errors and four unowned iPad workbench files. No unrelated cleanup attempted. Harness builds above remain scoped evidence. QA and TD-002 updated, no new gameplay rules, protocol, product flow or visual language.
