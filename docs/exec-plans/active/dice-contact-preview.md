# Dice contact preview

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: The owner allows contact and rules out clipping. Compare a brief bump with the separated roll before changing the approved look.

## Approval Gate
Owner judges the DEBUG-only contact preview. Two rounds maximum. Pause before production, fresh review and completion gate. Round one uses the real expanded iPhone 17 Large roll recording and a sampled geometry test. Two diagnosed retries maximum per failed route. After approval update DESIGN and QA, run extension tests, expanded and compact catalog, independent reviews, doc freshness and completion gate.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| C-001 | mechanical | owner | No solid overlap even at contact | Sample oriented corner bounds | report:Preview below | pass | Protect all rotations |
| C-002 | observable | owner | One visible bump and rebound with correct result | Inspect recording and journey | report:Preview below | pass | Preserve continuation |
| C-003 | judgment | owner | Owner accepts motion | Owner decision | report:Preview below | pass | Approval before production |
<!-- verification-contract:end -->

<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:Preview below |
| behavioral | yes | pass | report:Preview below |
| product-ux | yes | pass | report:Preview below |
<!-- fresh-review:end -->

## Preview
Round one on iPhone 17 Large passed expanded playback with 3 and 2 and one advance from revision 8 to 9. Inspected real-time frames and the quarter-speed crop. The DEBUG path touches at 480 ms then rebounds. Four dice tests passed including both transformed boxes at 1 ms intervals over 2.12 s. Owner approved round one and requested the default on 2026-12-30. This supersedes the continuous gap in the earlier dice separation plan. Promote the shared clock path on top of cleanup 4ab8a15 and remove the former motion. Keep compact routing unchanged.

## Production verification
The initial extension suite stalled in UIKit screen initialization during GameBoardSceneTests on the cold second simulator. A process sample showed _UIScreenInitialDisplayConfigurationLoader waiting on initialization. Retry once serially on the warm playback simulator without source changes.

- C-001. Warm retry passed all 529 extension tests, including transformed corner and bowl clearance on both dice at 1 ms intervals. The single shared 2.12 s action aligns the faces at 480 ms. Near contact, rotation is confined to the contact normal. Outside that window the cube radius clears center.
- C-002. Both iPhone 17 Large journeys passed first attempt with matching built and installed hashes. Inspected both recordings including close sampling around the bump. Compact entry expands before the bowl appears. Both show a single approach, rebound and separate resting dice. The journey checks 3 and 2 and a single revision advance from 8 to 9 after explicit continuation.
- C-003. Owner accepted the recorded preview before promotion. Fresh constraint, behavioral and product-UX review passed all three constraints after inspecting diff, plan, owner docs, playback assertions, manifest, all four recording sheets and warm test log. Both simulators shut down. No device or release claim.
- First isolated gate lacked the earlier approved-integration result bundle. Restored the original local evidence from the primary checkout for the harness audit.
- The same plan also needs the historical screenshots and test bundles. Linked its remaining original local evidence for validation only.
- Standard completion gate passed in the isolated checkout at 4ab8a15 with the scoped dice diff, including contract, harness audit, documentation checks and generic simulator build.
