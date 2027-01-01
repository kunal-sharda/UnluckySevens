# Responsive table fit across iPhone sizes

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: shared table fit repair and regression coverage following the initial lightweight setup diagnosis.

## Original setup proof
Run testOpenMessagesExtensionAndCaptureCleanSetupGameplaySlice through the iPhone catalog on an isolated iPhone 16 Pro with XL text (stress test only, user confirmed default text). Check instruction clearance, the three slots, lower labels and existing board geometry assertions. One diagnosed retry. Run diff check, doc freshness and selected completion gate.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| SETFIT-001 | observable | user screenshot | Instruction and order ring separated, both piece labels fully visible | Setup route frames and captures | report:output/setup16-retry; report:fit-se5-pro2-max1 | pass | Preserve readable setup |
| SETFIT-002 | observable | DESIGN | Keep board size and setup steps | Inspect budget and route assertions | report:output/setup16-retry; report:fit-se5-pro2-max1 | pass | Preserve shared table |
| SETFIT-003 | observable | user follow-up | Distinguish setup clipping from other table states at default text | Inspect default-size captures and shared layout code | report:output/setup16-default2 | pass | Report scope without assuming a font change |
| SETFIT-004 | observable | owner | Table controls and pending review clear board, hand and edges on three phones | Large catalog assertions and captures | report:fit-se5-pro2-max1 | pass | Cover distinct usable sizes |
| SETFIT-005 | observable | decisions and #66 | Board frame stable through trade and local drags, explicit grabber works | Device matrix and local drag journey | report:fit-drag1-and-table-matrix | pass | Preserve settled canvas |
| SETFIT-006 | mechanical | QA | Repeatable fit checks at default sizes and intermediate heights | Metrics sweep and repeatable catalog | report:output/fit-unit.xcresult | pass | Guard regressions |
| SETFIT-007 | judgment | DESIGN and owner | Clear title and help alignment, readable controls | Native capture inspection | report:ux_review | pass | Preserve hierarchy |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:audit |
| product-ux | yes | pass | report:ux_review |
| behavioral | yes | pass | report:behavior |
| architecture | yes | pass | report:architecture-SE |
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

## Multi-iPhone production follow-up
Promote this plan to standard/direct before implementation. The owner requests the established fit and local-drag contract across phones. Preserve the canonical board, local gestures, deliberate grabber behavior, settings and existing actions. Keep the existing help symbol beside its heading with a 44pt target. Fit incoming review beside the active footer actions using space from disabled Build, retaining Trade and Build Costs. No rules, host lifecycle, or protocol changes.

Lock the following proof at default Large on iOS 26.5. Run the screenshot catalog testCaptureDefaultTableSpacing on SE (3rd generation), 16 Pro and 16 Pro Max. Inspect all 11 fixture captures per phone and assert setup separation, live table bounds, offer separation and access, and stable board frame through trade and local pull. Include the existing board pinch smoke within the wait fixture. Exercise the existing lobby and Rules local drags and deliberate top collapse on 16 Pro. Sweep the phone metrics in GameShellLayoutMetricsTests. Use diagnostic-first retry policy in QA, maximum two focused reruns per failing journey. Run scoped diff, doc freshness, fresh reviews and completion gate. Simulator scope only.

SE build attempt 1 stopped before XCTest at the new alignment guide closure. No xcresult or simulator state was produced. Explicitly ignore the required ViewDimensions parameter and rebuild.

SE attempt 2 (first installed run) failed existing containment at y687 vs y667. Summary, log, hierarchy and still in output/fit-se2 show y80 with height 607 in 627pt bounds and the help overlay on top of the title. This is a demonstrated host defect. Amend proof before fixing to use testPreviewHostLayoutProbe on SE with the existing minimal SwiftUI marker and independent UIKit debug frame, then confirm in the production journey. Replace its historical 100pt top assumption with direct coordinate evidence. Add host store tests to metrics run and include architecture review. Consulted [UIView.safeAreaInsets](https://developer.apple.com/documentation/uikit/uiview/safeareainsets), [GeometryProxy.safeAreaInsets](https://developer.apple.com/documentation/swiftui/geometryproxy/safeareainsets), [UIHostingController.safeAreaRegions](https://developer.apple.com/documentation/swiftui/uihostingcontroller/safearearegions) and [View.offset](https://developer.apple.com/documentation/swiftui/view/offset(x:y:)). Hosting includes container insets by default. Investigate app offsets without disabling keyboard regions. Resolve help positioning using adjacent layout rather than a trailing guide.

Minimal SE marker repro output/fit-probe1 failed at y687 in y667. XCTest, hierarchy, UIKit attachment, log and screenshot confirm identical controller and child bounds (375×627) at y40, each with 20pt top safe inset, SwiftUI marker at y80. Bottom label was off-screen. Apply only residual inset beyond the hosting view in every route and correct the Settings centering formula, retaining keyboard and transition policy. Pin the independent UIKit marker to the safe top and require both SwiftUI edges inside the window. Replace the ineffective setup guide with an explicit lateral displacement by the reserved target plus gap and assert horizontal separation for both headings. Retry probe then run SE production journey.

Marker retry passed output/fit-probe2. Independent safe top now matches SwiftUI, y60 through 667. Both labels visible. Proceed with corrected SE production retry and unchanged Large phone matrix.

Fresh architecture review inspected SETFIT-005, root/controller, layout store, table and metrics diff, locked decisions, both SE manifests, failure summary and UIKit markers. Passed with no blockers. Only presentation offsets change. Drag and trade state do not feed the viewport fit.

SE3 (second installed journey) passed both setup steps, first turn, ordinary turn, wait and local pull/pinch. Failure summary, log, exported hierarchy and still show the system States menu cuts off after End Action. Offer cannot be located. This is a harness failure. For this journey only, use the existing DEBUG fixture loader through an identifier-specific next button after setup handoff in the dev-chooser slot. Verify navigation on 16 Pro first. Preserve all assertions. SE has one remaining installed journey retry, accounting for the separate compile failure in runner numbering.

2026-12-31 discard clearance amendment. The first 16 Pro journey passed and the reviewed setup, trade, waiting and robber captures are clear. Its Discard Now capture shows the card tops intruding into the score tab. The existing testWoodCornerTabsSevenReview requires at least 4pt below the local seat. Amend SETFIT-004 to assert this on all three phones and include the discard controls in the shared viewport cap, maintaining the same frame when gameplay changes. The clean 16 Pro run and in-progress SE run are diagnostic baselines for this defect. Run the same matrix on corrected sources, keeping the QA ceiling and original harness retry history. No adjacent gameplay scope.
SE4 passed, including local gestures and offer review. Inspected all fixtures. The SE has additional bottom padding, so its baseline discard cards clear the score tab. Use identical corrected sources for final three-phone proof, with the reported 16 Pro discard defect covered by the added assertion.

Architecture reviewer refreshed SETFIT-004/005/006 against final shared discard measurements, state-independent budget, DEBUG controls and test changes. Pass. No interactions or actions change the viewport inputs. SE final journey output/fit-se5 passed with verified Large. Reviewed all 11 states and post-pull still, including disclosure, discard gap, SE results and prompt wrapping.

Final Large matrix passed testCaptureDefaultTableSpacing on SE (3rd generation), 16 Pro and 16 Pro Max in output/fit-se5, output/fit-pro2, output/fit-max1. Each installed hash matched its own build. Inspected 11 states on each and post-pull stills. Verified the gallery against 33 source PNGs. Both setup help targets and title gaps pass. The score tabs clear the hand and discard cards. Offer review replaces the disabled Build slot while leaving Trade and Build Costs active. The same mounted board survives review and local pulls, and all regular turn fixture frames match. End and setup retain their separate approved presentation. No accessibility sweep or physical device claim.

Fresh product UX review inspected all 36 captures including pulls plus the scoped diff and passed SETFIT-001, 004 and 007. Help alignment, label fit, offer wrapping, hand separation and controls were clear on all three phones. Motion and interaction require behavioral evidence.

Fresh behavioral review passed SETFIT-004 and 005. Verified four saved results, installed hashes, offer opening with Accept and return to the same board mount, and settled frame stability after pull and pinch. Inspected the seven output/fit-drag1 captures on 16 Pro. Lobby and Rules local pulls preserved height. The grabber collapsed by over 150pt and compact scrolling preserved height. No frame-by-frame motion claim.

All 27 selected GameShellLayoutMetricsTests and MessagesHostLayoutStoreTests passed in output/fit-unit.xcresult, including the intermediate size sweep. Verified all three simulators shut down and Simulator closed.

Independent constraint audit passed SETFIT-001 through 007 against 77b0ad0, the owner docs, historical and final manifests, selected captures, SE host probe, gesture evidence and 27 unit results including 1,190 geometry combinations. The shared board can be smaller when controls need clearance. Diff and doc freshness passed. Use a clean detached worktree for the standard gate to preserve the four unrelated local iPad workbench files.

Standard completion gate passed for 118a063 in the clean detached worktree with existing evidence linked. Contract, harness audit, doc freshness and MessagesExtension build passed. Updated architecture, design, UI flows, QA and Messages host guidance. Decisions, rules, protocol and historical records remain unchanged.
