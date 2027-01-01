# Setup spacing on iPhone 16 Pro

## Execution Settings
- Validation profile: `lightweight`
- Delivery posture: `direct`
- Rationale: localized spacing repair within the approved setup layout.

## Locked proof
Run testOpenMessagesExtensionAndCaptureCleanSetupGameplaySlice through the iPhone catalog on an isolated iPhone 16 Pro with XL text (stress test only, user confirmed default text). Check instruction clearance, the three slots, lower labels and existing board geometry assertions. One diagnosed retry. Run diff check, doc freshness and selected completion gate.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| SETFIT-001 | observable | user screenshot | Instruction and order ring separated, both piece labels fully visible | Setup route frames and captures | report:output/setup16-retry | pass | Preserve readable setup |
| SETFIT-002 | observable | DESIGN | Keep board size and setup steps | Inspect budget and route assertions | report:output/setup16-retry | pass | Preserve shared table |
| SETFIT-003 | observable | user follow-up | Distinguish setup clipping from other table states at default text | Inspect default-size captures and shared layout code | report:output/setup16-default2 | pass | Report scope without assuming a font change |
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

## Default text follow-up
Lightweight direct diagnostic. Lock testCaptureDefaultTableSpacing on the same iPhone 16 Pro at Large. Run the setup journey then capture normal turn, waiting, offer, discard wait, discard, robber movement and victim, and results via UX Lab. Inspect headers, player tabs and lower controls. One diagnosed retry. No production changes in this investigation. Run diff, doc freshness and selected gate.

Default attempt 1 stopped at the new 52pt order height assertion. The result summary reports 50.716pt at Large. The simulator still shows the full ring and names with space on both sides. Reviewed log and exported diagnostics (no matching order frames in text attachments). A fixed accessibility height incorrectly assumes the parent allocation equals the measured content. Check 6pt of separation from both instruction and board instead. Keep bottom and viewport checks. This is the diagnosed retry, test only.

The default-size audit passed on iPhone 16 Pro, iOS 26.5, verified Large and matching installed hash. Reviewed all 11 captures in output/setup16-default2. Both setup steps clear the ring and labels. No comparable text clipping appeared in first turn, post-roll, waiting, discard wait, discard, robber movement, victim selection or results. Incoming offer has a separate overlap. The pending trade strip covers the lower edge of the local score tab and upper edge of the hand (Table spacing - Offer). Counts remain legible. No trade panel or broader app coverage inferred.

Setup and discard center the 18pt semibold info glyph against both lines. On setup its horizontal location also follows the wider of title and instruction. Consider a 16pt symbol aligned to the heading itself while preserving the 44pt hit target. Setup has no End Turn. Normal eligible turns put it at the trailing edge. This audit changes no production UI or design decisions. No Tier 1 or historical updates required.

Default audit diff check, doc freshness and selected contract passed. The same four iPad workbench files blocked harness-audit. Simulator shutdown verified.

## Pre-fix comparison
Lightweight direct diagnostic. Run unmodified fe2ae87 from an isolated source export on the same iPhone 16 Pro at Large via testGameplayActionSetupSettlementAndRoadCommitCanonicalState. Inspect setup node capture against the supplied 588 by 1280 image and fixed default capture, compare normalized header, ring, board and footer positions and review layout sizing. One diagnosed retry. No runtime changes. Check diff, doc freshness and selected gate. This is a simulator rebuild, with no claim of matching the distribution binary.

The original setup action test passed in output/setup16-original with verified Large on iPhone 16 Pro, iOS 26.5. Built and installed hashes matched (f4059b8e). In the unselected node capture, normalized to 588 pixels wide, ocean y318–1029 and Settlement border bottom y1257 match the reported y319–1029 and y1258 within about a pixel. Instruction ink ends at y230 and ring starts at y232 versus y233 and y231 in the report. These are vertical extents, not proof of obscured glyphs. Both footer labels are readable. Title width is about 312px on simulator vs 345px reported, close to the separate XL reference. The image does not establish a device setting. Default fixed capture puts the ring top near y251, with the ocean height preserved. Messages measures usable size and safe insets, but the old shared 28pt subtraction ignored setup content. No runtime or design change in this diagnostic.

Original run cleanup verified. Scoped diff, doc freshness and selected contract passed. The same four unrelated workbench files blocked the repository audit.
