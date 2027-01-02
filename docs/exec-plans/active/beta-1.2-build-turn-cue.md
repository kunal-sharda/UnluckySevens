# Beta 1.2 Build and End Turn
## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: owner requested a scoped UI and copy adjustment using existing components and Core queries. No new game behavior or release distribution.
- Scope: owner requested compact predictable Build and a local End Turn reminder. Avoid altering rules, turn submission, network or reminder delivery.
## Locked proof
GameScreenModelBuilderTests for raw capability and cue policy. One production Messages XCUITest route using end-turn-action on SE3 and 16 Pro at Large. Assert stable row and button targets, capture chooser and timed cue, exercise cancellation and confirmation. Inspect enabled and unavailable choices. Initial plus two diagnosed retries per journey. Independent product, behavior and constraint review, diff, doc freshness and standard gate. Use previous phone proof for unchanged screens only.
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| CUE-001 | observable | owner | Build stays compact with hand visible at default text | Native frames and captures | report:b12-ten-phones | pass | Predictable geometry |
| CUE-002 | mechanical | owner | No other action or prolonged local turn, respect motion and confirmation | Unit tests and UI | report:hotfix11-2-and-native | pass | No automatic action |
| CUE-003 | judgment | owner | Clear and readable | Independent screenshot review | report:results_review | pass | Legibility |
| CUE-004 | mechanical | owner | Message summary orders receipt then next prompt, bubble subcaption remains receipt | Copy and transport suites | report:wins-cue1 | pass | Public preview |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:results_review |
| behavioral | yes | pass | report:results_review |
| product-ux | yes | pass | report:results_review |
<!-- fresh-review:end -->

Owner supplied a conversation-list screenshot matching the previous receipt. Add the next public prompt first in MSMessage.summaryText, preserving in-bubble subcaption and prior receipt, neutral outcomes and context-only lobby messages. Include TranscriptBubbleCopyTests and TranscriptTransportSupportTests with constructed message fields. No send or platform-wide preview guarantee.

Owner revised order before implementation. Keep the action first, then the next player and prompt in summaryText. The example matches the existing receipt, but the OS conversation list source is not guaranteed by Apple's summaryText documentation.

All 53 scoped tests passed in output/wins-cue1.xcresult. The 19 model tests include all 64 capability masks. The 26 copy and eight transport tests include constructed MSMessage and layout assertions. No real conversation-list delivery claim.

The SE3 and 16 Pro Large native catalog passed in output/cue-se-1 and output/cue-pro-1 on the first attempt. Verified matching installed binaries in both runs and eight attachments. Before spending, reopening and after upgrading a city, Road, Settlement and City stayed aligned, the board stayed put, and the unavailable City read “Need 1 Ore”. The timed cue preserved button geometry and confirmation, and Keep Playing preserved state. The immediate trigger is policy-tested. Reduced motion is verified in source. Independent results_review passed all four constraints. Simulator cleanup verified.

No dedicated remote Nudge exists on either beta branch. Settings → Help → Game not updating? is manual recovery only. Apple documents [summaryText](https://developer.apple.com/documentation/messages/msmessage/summarytext) for collapsed transcript entries. The owner's chat-list image matches the receipt used for both subcaption and summary, so the OS source remains unconfirmed. No network sends or timer-based handoffs.
The initial gate rejected a missing plan rationale. Added the scoped validation rationale before retry.

The corrected standard completion gate passed the contract, harness audit, diff, doc freshness and Messages extension build.

## Option C and diagnostic build 11
Standard, direct. Owner selected C for both reminders. Lock the existing CUE contract for this follow-up with a brighter red fill, gold stroke and visual scale only. Test the 2.5% timed and 5% immediate peaks, cadence, off and reduced motion plus the existing capability masks. Run the same SE3 and 16 Pro native timed journeys at Large, including stable hit frames and confirmation. Immediate styling uses the same renderer with unit-tested parameters. Run the ten build 10 focused suites, fresh behavioral, UX and constraint audit and standard gate. Reuse earlier unchanged phone, Nudge and transcript evidence. Initial attempt plus two diagnosed retries per journey.

Local diagnostic candidate only. Freeze the validated commit before archiving 1.0 (11) with its revision tag. Preserve build 10. Verify archive and export-only IPA identity, signatures, profiles, privacy manifest, encryption, debug exclusions and policy URL. Retain build 9 as fallback. No upload, tester assignment or notifications. Confirm live availability, metadata and group settings before upload.

Product review identified low contrast at the immediate red crest with the original cream text. Use the approved white reminder text for both cues and retain cream at rest. The first Pro run started before this revision. Use fresh native runs and focused suites for acceptance.

109/109 passed on the final source in hotfix11-2 including reminder policy, both peak settings, motion suppression and static behavior. The earlier pre-contrast Pro setup was stopped before its test to free simulator resources. A sample during simultaneous boots showed the test process waiting for UIKit display initialization. Final native journeys run sequentially. The public policy URL returned 200 with the expected title.

## Proposed TestFlight notes
**Beta 1.2 Hotfix (at the start of new years oops)**

Please update before your next game!

- Fixed clipping on iPhone screens and made the Build menu more compact.
- Refreshed game bubbles, victory screens, and standings.
- Added Nudge so you can send a friend a turn reminder.
- Added the next player’s name to turn previews in Messages.
- Made End Turn easier to spot with a gold pulse.

If anything still looks cut off, please send a screenshot and your iPhone model.

## Diagnostic scope
For First Friends after authorization. Keep the previously recorded build 9 DEBUG fixture failure outside this scoped evidence. Reuse the unchanged build 10 Nudge, other phone, bubble and diagnostics checks. On real phones, start with a group game and verify the reminder, Keep Playing, the confirmed handoff, actual chat preview, Nudge draft, cooldown and continued play before broader notification. Stop distribution on failure and retain the prior build.

Native final journeys passed at Large on SE3 (608ba963) and 16 Pro (28ea49a7) with installed hashes matching the corresponding builds. Test coverage includes one row, target sizes, chooser height at most 225 points, board and End Turn frames, timed cue, cancellation, spending and confirmation. Both screenshots show the existing hidden hand. Build sets isHandOpen false and the persistent hand excludes the Build route. The chooser caps width at 350 points and leaves the area above Cancel Build empty. This is separate from the default-size axis fix and remains unchanged for the pulse revision. Simulators and Simulator app verified closed. DESIGN owns the pulse styling. UI flow, rules, protocol and QA routes unchanged.
Fresh results_review passed CUE-001 through CUE-004 across constraints, behavior and UX after reviewing eight native captures, matching binaries and 109 focused tests. Immediate and reduced motion verified by parameter tests and source review.
Standard gate passed, including doc freshness, harness audit, verification contract and simulator build.

Build 11 frozen at 2a858b1 on clean beta-1.2. Release archive and local automatic cloud-signed export passed. Verified app and extension identifiers, 1.0 (11), beta-1.2-2a858b1, iOS 17 minimum, strict signatures, valid provisioning, beta reporting and disabled debugging in the distribution package. Verified CA92.1, no tracking, encryption declaration and DEBUG marker exclusions. IPA SHA-256 253aca6434cf7df3c1cf182aaa21e89b67388984f19929e221aaa86e9d15dbe8. The proposed copy above is the owner's exact wording. No upload or notification. Live App Store Connect checks and real group smoke remain pending.

## Persistent hand and compact chooser, diagnostic build 12
Standard, direct. Owner approved the hand remaining visible while choosing, removal of the redundant title, less padding and the horizontal chooser. CUE-001 and CUE-003 require default Large native Build evidence on SE3, 13 mini, 14, 15, 16 Pro, 11, Air, 13 Pro Max, 15 Pro Max and 16 Pro Max. Lock one focused journey per phone covering initial Build, cancellation and reopening, city upgrade and unaffordable city, unchanged hand and board frames on open, three aligned targets and height <= 155pt. Use the existing end-turn-action journey with the separately tested 60-second wait omitted for this matrix. Reuse CUE-002/004 evidence for unchanged behavior. Initial plus two diagnosed retries per failed journey. Repeat build 11's ten suites, independent UX, behavior and constraint audit and standard gate. Same local archive and export-only inspection for build 12, preserve prior artifacts and owner copy. No distribution or upload.

Scope correction before final matrix. Review found the newly visible disabled Dev Card stack could still show Play and announce an inspection prompt. Suppress the action badge and use an inventory-only value with an unavailable hint while disabled. Add the fixture stack disabled assertion to the same native proof. Keep the first SE exploratory run separate.

First seven final runs through iPhone Air passed at Large with matching installed and built extension hashes. Captures show updated counts after spending with the same one-row geometry. The new regression route checks the disabled stack and all five resource card frames during each opening.

Final native acceptance passed 10/10 on iOS 26.5 at Large. The b12-<device>-1 manifests record matching hashes per run, including 13 Pro Max, 15 Pro Max and 16 Pro Max. All 30 attachments reviewed across first opening, reopening and spending. The first and second images were byte-identical on every phone. The smaller chooser leaves all five resources visible and the disabled Dev stack has no Play badge. Spending updates the hand and unavailable city reason. No physical device or accessibility-size claim. DESIGN, UI flows and QA own the new behavior and regression route. Protocol and rules remain unchanged.
All 109 tests passed in hotfix12-1. Fresh results_review passed CUE-001 through CUE-004 across behavior, UX and constraints with the 30 native captures, ten matched extension hashes and ten suites. Simulators and Simulator app verified closed.
Build 12 standard gate passed including contract, harness, doc freshness and simulator build.

Local archive 1.0 (12) frozen at 7c4fe9a. Verified app and extension identifiers, versions, iOS 17 minimum, beta-1.2-7c4fe9a tag, strict development signatures, valid development profiles, encryption declaration, privacy manifest CA92.1, absence of DEBUG fixture markers and public privacy URL. Preserved owner copy verbatim. Cloud export with automatic provisioning returned No Accounts on both attempts while the Mac was locked. Distribution signing remains unverified. After unlocking, retry the export-only action on this archive and inspect the distribution package before any upload. Build 11 predates the hand fix. No upload or notifications.

## Build 12 scaling invariant audit
Standard, direct, tests only. DESIGN requires one canonical viewport and the same mounted tabletop under overlays. The ten final Build journeys verify outer frame and hand stability but cannot rule out an internal remount. Use the existing boardHost identifiers to lock mount identity and frame across open, cancel, reopen and spending, plus a local downward pull from the newly visible resource row. Verify canvas and chooser remain fixed. Run the compact catalog on SE3 and 16 Pro at Large with at most two diagnosed retries after the first attempt. Combine existing ten-size evidence with GameShellLayoutMetricsTests, MessagesHostLayoutStoreTests, GameBoardCameraControllerTests, GameBoardSceneTests, MessagesHostResizeGesturePolicyTests and fresh review, doc freshness and standard gate. No production changes, uploads or physical-device guarantees.

The five focused suites passed 62/62 in fit12-1, including the 1,530 settled layout combinations, viewport aspect, resize and world coordinates, pan/zoom constraints, target projection and host gesture policy. Source comparison to 183e023 shows no changes to board fitting, camera, scene, host metrics or recognizers. The hand is rendered in the existing reserved area.

Cloud export retry succeeded from the original build 12 archive. Verified the distribution package’s two strict signatures, exact IDs, valid profiles with beta reporting and no debug entitlement, 1.0 (12), tag beta-1.2-7c4fe9a, privacy, encryption and DEBUG exclusions. SHA-256 5d3a9fd8971c80a21c79adbc5d09dd71d262fa238fd08fe5cd7e52657f2a646a. No upload or notifications.

Both fitb12-pro-1 and fitb12-se-1 passed at Large. The extension hashes matched their build 12 device runs and installations. The live host identity and settled frames survived the pull from the hand, cancellation, reopening and spending within one point. Fresh results_review passed behavior, UX and constraints with 62 tests, two native journeys and six images matching earlier evidence outside the status bar. This checks settled geometry, not continuous animation or physical devices. Simulator shutdown and closure verified. Updated QA only for the new harness checks. DESIGN and product behavior unchanged.
Scaling audit standard gate passed including doc freshness, contract, harness audit and simulator build.

## Build 12 TestFlight delivery
Owner authorized upload with the previously supplied exact What to Test message and notification for the existing beta audience. Standard/direct diagnostic contract above applies to the frozen archive. Use build 12 with automatic version changes disabled, retaining build 9. Verify Apple upload acceptance, processing, live metadata, the previous First Friends group and notification state. No public links, new invitations or production release. The last recorded internal group is manual. Browser session needs reauthentication for the live record.

Apple accepted the 1.0 (12) upload from the verified archive. Xcode reported Uploaded UnluckySevens and EXPORT SUCCEEDED. Same nonblocking Mac, Vision Pro and future SDK warnings as build 9. Do not upload again. Live processing, notes, any required beta review and tester notification remain pending verification.

Apple processing finished for build bc660a59-47a0-4878-91aa-b83e7cbf738a. Saved the owner’s exact What to Test text and verified equality after reload and submission. Submitted for beta review with Automatically notify testers checked for First Friends only. Both the build list and group Builds tab show Testing for 1.0 (12). Group has 32 testers, public link disabled, no individual assignments. No manual Notify Testers step remained. Individual notification receipt and installs remain unverified. Build 9 remains available.

Owner subsequently authorized adding 1.0 (12) to Internal Smoke. Verified its single tester now has both builds 12 and 9 in Testing. First Friends unchanged. No separate notification or invitation was sent. Email delivery unverified.
