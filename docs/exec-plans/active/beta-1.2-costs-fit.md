# Fit Build Costs to its contents

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: owner requests less space below collapsed awards. Preserve labels, existing expansion and all tutorial triggers. #64 waits on #59 independently.

## Locked proof
Run bash ./scripts/run-ui-screenshot-catalog.sh iphone with scripts/ui-screenshot-catalog-build-costs-awards.txt at Large and scripts/ui-screenshot-catalog-build-costs-awards-large-text.txt at Accessibility Medium on an isolated iPhone 17. Inspect collapsed footer against the former excess and expanded reference, verify disclosure, re-collapse, deck scrolling, unchanged board and action evidence. One diagnosed retry per route. Fresh constraint and product UX review, scoped diff, doc freshness and completion gate. Leave concurrent recap and portrait preview edits alone.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| COSTFIT-001 | observable | owner | Collapsed footer hugs content with existing paper inset | Inspect Large screenshot and sizing source | report:output/costfit-large2 | pass | Eliminate unused space |
| COSTFIT-002 | observable | DESIGN | Preserve disclosure, deck access and board | Both awards journeys | report:output/costfit-ax2 | pass | Bound scrolling |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:fit_audit |
| product-ux | yes | pass | report:fit_ux |
<!-- fresh-review:end -->

## Living record
Locked before edits. Current scroll view fills all proposed height even when content is short.

The new isolated phone stalled in CoreLocation migration for over three minutes before app installation. Shut down and removed that temporary device. The Large retry uses the existing initialized ULS Beta12 Integration test phone with target-only shutdown. No UI action had been attempted.

The reference measures its inner stack and caps the scroll viewport at that height. Existing 14-point paper padding, 44-point disclosure, wording, help behavior and host limits remain. DESIGN owns the sizing rule. No changes to product flows, QA, architecture, decisions or history.

Large passed testBuildCostsAwardsReference with matching installed hash. Inspected Build Costs, Inline awards and Starting deck in output/costfit-large2. Checked the short footer, header and scroll targets against the existing test assertions for disclosure toggles, final deck entry, help, board frame and unchanged gameplay evidence. Production post-roll capture exercises the shared card. The setup preview was not separately recaptured.

Accessibility Medium first attempt reached the scrolled disclosure but the first tap left its value Collapsed (line 454, output/costfit-ax/failures). The screenshot shows the row at the lower boundary. Use the one diagnosed retry with a slow swipe and stable, fully visible frame before tapping. Retain all assertions and one tap. No production change.

Accessibility Medium retry passed testBuildCostsAwardsReferenceLargeText in output/costfit-ax2 with matching hashes. Inspected deck control and manual help. The final entry, one-tap toggles, help and state assertions passed. The Road Building icon appears slightly clipped on the left at this size, outside this vertical spacing change. Integration phone confirmed shut down and Simulator absent.

Fresh reviews passed. fit_audit inspected scoped diffs, Large captures, both manifests and raw XCTest summaries for COSTFIT-001/002. fit_ux inspected the diff, five captures and both manifests for the 14-point footer and retained navigation. No blockers for the scoped change.

Doc freshness, git diff --check and the selected verification contract passed. make completion-gate stopped at harness-audit on four unrelated unowned iPad workbench files (stamp-originals.zip, tree-and-road.png, tree-and-road.pdf, stamps-and-drawing-ideas.zip). Left them untouched. No global build from that gate. Both scoped builds and native journeys passed.
