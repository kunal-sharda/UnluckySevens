# Beta 1.3 local drags

## Purpose and Outcome
[Issue 66](https://github.com/kunal-sharda/UnluckySevens/issues/66) tracks lobby and Rules pulls collapsing expanded Messages. Keep scrolling, controls and intentional resizing available.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: approved behavior repair confined to two surfaces.

## Context and Boundaries
[Apple Messages](https://developer.apple.com/documentation/messages) mediates vertical gesture conflicts. [UIKit failure requirements](https://developer.apple.com/documentation/uikit/uigesturerecognizer/require(tofail:)) concern specific recognizers. The baseline shield began at y=225 outside the 36pt exclusion and still allowed a 802 to 369pt collapse on both surfaces. Removing only the lobby scroll wrapper prevented that in the same simulator. Leave controller, board, transport, engine and eligibility unchanged.

## Milestones and locked proof
Restore fit-first lobby and contain scroll gestures locally. Use the QA catalog on iPhone 17 at Large with video for lobby, Settings to Rules (initial and expanded, top and mid-scroll, return), board pan/pinch and top control. Also exercise overflow with Accessibility Medium Rules and compact lobby. Inspect height during and after pulls, tap behavior and reachability. Use fresh reviews, diff, docs and completion gate. Initial plus ten diagnosed retries per QA. Hardware iPhone and iPad matrix in #66 required for issue closure. No device-wide claim from simulator results.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| LD-001 | mechanical | #66 | Only local gesture and fit logic changes | Build and source inspection | report:local-source-and-installed-build | pass | Preserve host policy |
| LD-002 | observable | #66 | Lobby and Rules pulls stay local while scroll, taps, board gestures and top resize work | Installed catalog and video | report:installed-b-g-h-video | pass | Simulator scope |
| LD-003 | judgment | #66 | Overflow content remains readable and reachable | Inspect native captures | report:fit66 | pass | Retain existing presentation |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:audit66 |
| behavioral | yes | pass | report:behavior66 |
| product-ux | yes | pass | report:fit66 |
| architecture | no | not-applicable | Surface-only change |
<!-- fresh-review:end -->

## Living Record
Branched from beta-1.2 at c5e3f4f. See #66 for baseline and controlled comparison. Paired iPads unavailable.

## Validation and Outcome
The installed extension hashes matched in b (61ca3ebd326e) and g (dc9d267d3fbd). The board fixture in b exercises the unchanged SKView. The final implementation touches only LobbyTabletopView, GameRulesReferenceView and the new MessagesScrollBoundary. Its noninteractive role is to locate the containing UIScrollView and prioritize a local pan at the boundary. No controller-wide changes. The overflow lobby projects release velocity by 150 ms and clamps to its content insets. Rules uses the native pan except for a downward start at its upper limit.

The independent behavioral reviewer inspected the local pan code, tests and b/g evidence. Scroll directions, navigation, deliberate collapse, compact controls, board pan and pinch passed with no blockers. The independent product UX reviewer inspected b and g native lobby, final topic, board, compact actions and video. Both actions fit, text wraps, Back remains pinned, and compact scrolling exposes both actions and returns to the header. No fit blockers. These reviews cover simulator behavior only.

- Attempt 1, output/ld66/a. Product failure. Runner log, xcresult line 1303, hierarchy, still and video show expanded lobby and Rules held height, but six upward swipes left the expanded list fixed. The SwiftUI content drag consumed scrolling. Replace it with a local directional pan that fails unless pulling down at the top. Consulted Apple gestureRecognizerShouldBegin, UIScrollView.panGestureRecognizer and adjustedContentInset. No controller-wide changes.

- Attempt 2, output/ld66/b. Lobby and Rules passed at Large. Video shows panel held during pulls and collapsed only with top control. Add the planned compact overflow check following that control and assert the last row moves down on the return pull.
- Board route b passed pan and pinch smoke. Recording shows local movement. Accessibility attempt 1 (c) stopped at style predicate 8601 before any pulls. Reviewed summary, runner, activity log, hierarchy, video and still. Host canvas was already 748pt tall in 802pt bounds. For this route alone wait on expanded geometry instead of style text.
- Accessibility attempt 2 (d) passed initial pulls. XCResult at 1297, runner activity, hierarchy, video and still show Production remained collapsed when tapped immediately during deceleration. Reuse the existing Rules journey's settled heading check before tapping.
- Accessibility attempt 3 (e) passed the Rules return pull and navigation. XCResult 1321, runner, video, hierarchy and still show a compact lobby upward swipe expanded Messages (302 to 748) instead of revealing actions in place. This is a production defect within the contracted compact and top-only check. For the lobby overflow case allow an upward local pan alongside the native scroll pan. Keep Rules downward-only.
- Accessibility attempt 4 (f). Result 1321, runner, hierarchy, video and still confirm simultaneous native scroll still expands compact Messages. Drop simultaneous handling. For overflow lobby only, use the local pan to move the native scroll offset within its adjusted limits. Check in both directions. Rules retains native scrolling.
- Accessibility attempt 5 (g) passed all checks including compact scrolling in both directions. Repeat Large lobby route for final compact behavior and return-pull assertions. The board smoke is independent, no board or controller changes since b.
- Final Large run h passed on the same installed dc9d267d3fbd extension as g. Both recordings show local lobby and Rules pulls, last topic and return, followed by intentional grabber collapse and scrolling to compact actions and back. Hardware sign-off remains with #66.
- Fresh constraint auditor passed LD-001 through LD-003 after inspecting production diff, assertions, matching hash manifests b/g/h, recording samples and last topic and compact action captures at both sizes. No blockers. Original simulator text size restored, simulator shut down and Simulator app absent.
- Primary checkout completion contract passed. The harness audit stopped on four unrelated ignored files under docs/design/workbench/ipad. Preserve those files. Validate the same commit separately in a clean worktree.
- Standard completion gate passed for 00eae32 in a clean detached worktree with existing Beta 1.2 evidence linked from the main checkout. The first clean audit needed those referenced artifacts. Primary workbench files were untouched. QA and Messages host guidance updated. Product, design, architecture, decisions and historical references unchanged.
