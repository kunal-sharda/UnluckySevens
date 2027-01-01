# Setup spacing on iPhone 16 Pro

## Execution Settings
- Validation profile: `lightweight`
- Delivery posture: `direct`
- Rationale: localized spacing repair within the approved setup layout.

## Locked proof
Run testOpenMessagesExtensionAndCaptureCleanSetupGameplaySlice through the iPhone catalog on an isolated iPhone 16 Pro with XL text (matching the reported header). Check instruction clearance, the three slots, lower labels and existing board geometry assertions. One diagnosed retry. Run diff check, doc freshness and selected completion gate.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| SETFIT-001 | observable | user screenshot | Instruction and order ring separated, both piece labels fully visible | Setup route frames and captures | report:output/setup16-retry | pass | Preserve readable setup |
| SETFIT-002 | observable | DESIGN | Keep board size and setup steps | Inspect budget and route assertions | report:output/setup16-retry | pass | Preserve shared table |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | no | not-applicable | Narrow spacing fix |
<!-- fresh-review:end -->

## Living record
The compact bank removes 28 points even during setup. Return that height to the order row within the existing budget and use the vacant action area for bottom clearance.

Attempt 1 in output/setup16 passed spacing then failed the board ratio before road. The xcresult summary, runner log, exported hierarchy and settlement still were inspected. The 0.7452 outer ratio matches the prior playable-ux-audit finding. GameShellView adds 48pt of corner water after fitting the 430 by 520 viewport. Correct the setup assertion to exclude exactly that extension for aspect only, preserving full containment and lower clearance. No new journey or production board change. Use the diagnosed retry.

Retry passed on iPhone 16 Pro, iOS 26.5, Extra Large, with identical built and installed extension hashes across both attempts. The settlement and road captures show clear instruction gaps, highlighted rings, and fully visible lower labels. The test checks at least 6pt above the order row and 20pt below the piece row, full board containment, fitted aspect, and handoff. The 28pt restored above the board does not change its size. Lower pieces move up by one third of the unused action area. DESIGN and product specs already describe this layout. No architecture, rules, QA policy or historical changes.

Doc freshness, diff check and selected contract passed. The completion gate stopped in harness-audit on four pre-existing unowned files in docs/design/workbench/ipad (stamp-originals.zip, tree-and-road.png, tree-and-road.pdf, stamps-and-drawing-ideas.zip). Left those unrelated files untouched. Test phone shut down and Simulator absent.
