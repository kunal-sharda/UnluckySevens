# Setup info boxes

## Purpose and Outcome
December 13. The owner liked the latest conversational draft and requested a visual review. Show a real setup heading with its adjacent info control, the longer settlement help with Setup expanded, and the shorter road box. Related #55 and contextual-tutorial-tips-review.md.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: A default-off DEBUG preview lets the owner assess two lengths and the heading before choosing the production treatment.

## Plan of Work and Locked Proof
One iPhone catalog journey via scripts/run-ui-screenshot-catalog.sh and scripts/ui-screenshot-catalog-setup-help.txt, canonical generation only. Use clean settlement and road fixtures, local preview state, actual game pieces, native controls and the reviewed copy. Inspect three attachments. Check 44pt entry and dismissal, manual opening, detail expansion, dismissal, stable board frame and unchanged gameplay diagnostics per fixture. Initial attempt plus at most two diagnosed retries. Verify simulator cleanup, diff and doc freshness. No changes to preference history, release behavior, or the unrelated build-guide work.

## Approval Gate
Pause for owner visual review before wider production wiring, persistence, final review and completion gate. The cue illustrates an unseen topic locally. Cross-launch cadence and automatic teaching are outside this visual proof.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| HELP-001 | mechanical | owner | Isolated preview | Review DEBUG gating and seed | report:debug-only-setup-help | pass | No release changes |
| HELP-002 | observable | owner | Show each illustration above its takeaway, expand and dismiss without moving board or publishing | Native route and three captures | report:snake-wording-1 | pass | Representative setup fixtures |
| HELP-003 | judgment | owner | Heading and modal treatment | Owner visual review | current chat | pending | Before integration |
| HELP-004 | observable | owner | Second settlement and dice help in context | Open and dismiss both in the Messages harness, verify board and action stability | report:resource-help-3 | pass | Next group for #55 |
| HELP-005 | observable | owner | Balanced collection text, clearer robber exception and second settlement strategy | Check both revised captions and layout, verify setup fixture scores | report:resource-copy-1 | pass | Preview only |
| HELP-006 | observable | owner | Distinct Quick strategy note, Bank and Development Cards discovery and actual supply | Messages preview, dismiss, tap Bank, reopen and check Dev purchase entry without buying | report:bank-help-1 | pass | #55 visual checkpoint |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | Deferred until visual approval |
<!-- fresh-review:end -->

## Living Record and Validation
Bank preview passed testBankHelpPreview on the first iPhone 17 Large run in output/bank-help-1. Inspected all three attachments. The left-aligned lightbulb note sits between the setup rule and disclosure. The two illustrations, supply legend, Build Costs copy and Done fit on one screen. Bank reveals both supply levels, and the dice info control reopens the Bank explanation while levels are visible. Hiding levels restores collecting help. Tapping the deck opens confirmation with no duplicate lesson. Closing it preserved the board and gameplay diagnostics. Simulator and app cleanup verified. This is a local preview only, with no proof of once-per-learner persistence or smaller device layouts. Await owner review.

Bank preview. The owner liked the resource text and requested a distinct strategy treatment. Retain standard checkpointed, default-off DEBUG scope. Lock one iPhone 17 Large catalog journey with three captures covering the second settlement note, first eligible Bank and Development Cards explanation, and actual supply after tapping Bank. Verify separate rule and note, the two pile indicators, safe dismissal and reopening, normal purchase confirmation without repeated teaching or a purchase, stable board and action evidence. Use canonical generation, initial attempt plus two diagnosed reruns maximum, diff, doc freshness, cleanup and owner review. No release changes, persisted cadence or edits to the ongoing build-guide work.

Resource copy review passed testResourceHelpPreview on the first run in output/resource-copy-1. The three captures show balanced two-line collection copy, a single-line robber exception, and Quick strategy above the collapsed setup disclosure. Confirmed note spacing, setup scores of 1/2/2, stable board frame and unchanged action evidence on dismissal. Simulator cleanup verified. The narrower-width fallback to natural wrapping was source-reviewed only. No other size tested. Await visual approval.

Resource copy review. Retain standard checkpointed DEBUG scope. Use the iPhone 17 Large resource-help catalog once with up to two diagnosed retries. Reuse the three states and existing interaction checks, inspect the revised line breaks and secondary copy, and verify the setup preview now shows 1/2/2 VP after clearing sample awards in the setup seed. Check the width fallback by inspection, diff, documentation freshness and simulator shutdown. No production copy, scoring, cadence or persistence changes. Await visual approval.

Resource attempt 3 passed testResourceHelpPreview on iPhone 17 with Large text. The three inspected attachments show the tile-to-card example, visible dice cue on the unobstructed table and the one-versus-two card comparison with clear city edges and Done. Dismissal preserved board frame and gameplay evidence. Simulator shut down and app absent. Setup scores in this fixture include the shared UXTestFixtures.makeState sample awards (host and Alice each get two extra points). Treat as a fixture-only follow-up for the next setup capture. Neither real scoring nor automatic cadence is under test. Await owner review.

Resource attempt 2 passed the interaction assertions, but the screenshots show the legacy purchase lesson under the new dice help, a clipped city and a one-word final line. Use the final refinement round on the same three captures. Hide the DEBUG dice control during the purchase lesson and Build Costs, dismiss the lesson through its real control before evaluating dice info, widen the city canvas and tighten the text. Verify that the purchase panel cannot stack with this tip. No release changes.

Read-only coverage check against the briefs, review discussion and current open and closed issues. #62 covers shuffle behavior. GameRulesReferenceView and GameTutorialStep still explain reversal without the random first round. Reconcile the former under #26 and the latter with the #55 help copy when approved. #42 retains identity and piece accessibility work. PR #57 is a draft, so it supplies no integration proof. The deferred wordmark comparison in DESIGN.md and lobby-tabletop-preview.md has no matching issue. No issues changed in this review.

Resource attempt 1 stopped before entering the extension. The xcresult, hierarchy and simulator still in output/resource-help-1 show the Messages conversation list after the participant tap, with no composer. Retry the same route once with a guarded second tap only while the original conversation-list participant is still hittable and the composer absent. No product change.

Resource preview. Continue the standard checkpointed approach for #55. Pair starting resources with collecting on any roll. Use the existing DEBUG opt-in for previews, a legal second setup placement and a clean post-roll turn. Lock one iPhone catalog journey with three captures (starting cards, dice entry, production), check tappable controls, illustration spacing, unchanged board frame and gameplay evidence on dismissal. Use the same retry, cleanup and documentation limits above. No production triggers or tip history changes. Pause for visual approval.

The first run in output/snake-wording-1 passed testSetupHelpPreview on iPhone 17. The expanded screenshot shows the new heading on one line and the sentence on two lines, clear of the player rows and Done. Board frame, diagnostics and simulator cleanup checks passed. GitHub issue, edit and event history showed no earlier shuffle ticket before #62. The original PRD specified the shuffle, while the Phase 3 implementation reversed the existing roster. #26 covers explaining setup and #55 covers tip delivery.

The owner requested “Snake order setup” and a replacement for the second sentence. In the existing standard checkpointed preview, use one sentence to explain the shuffle and reversal. Check the heading, caption and diagram spacing on the same iPhone catalog route with its existing limits. No further game rule or production help changes.

The #62 preview supersedes the host-first wording below. The Snake order disclosure explains the shuffle and who places twice. The output/random-help-1 native test and expanded screenshot passed. Wider release wiring remains under #55.

The owner requested the missing random start and more natural wording. [Random snake setup](random-snake-setup.md) owns that rule and the narrow disclosure correction. The broader help preview still awaits approval before release wiring.

The snake order wording passed the scoped Core test and testSetupHelpPreview on iPhone 17 at large text size in output/setup-snake-1. Inspected the expanded capture. Both sentences fit on separate lines above the two player rows with Done fully visible. The simulator is shut down and the app is closed. Randomizing the starting order remains a separate rules decision. The roster also determines host identity and the first ordinary turn, and Core validation requires the lobby roster to remain unchanged at game start.

Snake order wording checkpoint. The owner preferred the illustrated tips and asked to name random snake order. LobbyDriverViewModel.startGame passes the unchanged lobby roster to initializeSetupState. makeSetupOrder appends its reverse and SetupStateMachineV1Tests.testSnakeOrderForThreePlayers confirms that sequence. The PRD's randomized start is absent. Keep the opening tips unchanged and name snake order in the expanded explanation without claiming a shuffle. Keep the standard checkpointed scope, iPhone journey and retry ceiling above. Verify the expanded copy, diagram clearance, original controls and board invariants. Check the Core order test and inspect the expanded screenshot. No gameplay or protocol edits in this copy pass.

The first visual-first run passed testSetupHelpPreview in output/setup-visuals-1 on iPhone 17 at large text size. The three native captures show separate odds labels above a two-line tip, one solid road and a dashed extension above a one-line tip, and the three-player setup sequence reversing in round two. No clipping. Expanded order covers most of the board, so keep it closed initially. Verified topic-specific accessibility labels, vertical gaps, disclosure, tap targets, dismissal, unchanged board frame and gameplay evidence. Simulator shutdown and app absence verified. No other size or roster tested. The preview remains behind the existing DEBUG flag pending owner review.

Visual-first iteration requested after the shorter copy still felt like a paragraph. Retain the standard checkpointed DEBUG scope and the single iPhone journey above. Show odds above a short settlement takeaway and one solid road leading toward a possible future settlement. Keep Done. Only show the player's actual setup sequence on demand. Inspect the two tips and expanded order for spacing, legibility, faithful piece geometry and clipping. Check illustration accessibility, separation from the caption and Done, order disclosure, and the existing interaction and board assertions. One refinement round if needed within the existing two-rerun ceiling. Await visual approval before production work.

The owner requested less text, liked Done and endorsed a small visual example. For the next standard, checkpointed DEBUG iteration keep Done, shorten the three setup explanations, and illustrate 6 and 3 with the board's pip counts and odds out of 36. Use the same iPhone route and retry limits above. Replace the heading capture with the initially collapsed settlement box, inspect expanded Setup and road as well, and verify the comparison is accessible only for settlement. Maintain existing opening, dismissal, frame and diagnostics checks. No change to automatic overlays or production screens before visual approval.

Production UI flow, design and QA owners remain unchanged for this preview. No historical cleanup planned.

Shorter copy and odds preview passed testSetupHelpPreview on the first run in output/setup-odds-1 on iPhone 17 at the standard large text size. Inspected all three screenshots. Both token examples fit on one line. Setup starts closed and expands without clipping Done, though the panel covers the island. The odds label exposes both counts to accessibility and is absent for the road. Entry, dismissal, board frame and game diagnostics checks passed. Simulator shutdown and app absence verified. Other sizes remain untested. Awaiting owner review before production integration.

Round 1 passed the native checks in output/setup-help-dec13-1. Inspection found an owner-copy mismatch. The saved draft predated the last accepted chat wording for Setup and Your first road. Round 2 will use the same three states and checks with the approved text from chat. No new scope. The first-settlement explanation comes from the separately reviewed automatic copy.

Round 2 passed testSetupHelpPreview on iPhone 17 at the standard large content size in output/setup-help-dec13-2. Inspected all three native screenshots. The adjacent amber info control fits the heading. The expanded order section and Done fit without truncation. The long panel covers most of the board, so Setup starts collapsed. The shorter road panel fits comfortably. The host inset strips remain lighter than the dimmed game area. Both cases pass the tap size, dismissal, board frame and game evidence comparisons. Source review confirms the default-off DEBUG flag is seeded for this route only. The preview uses local cue state and the current player's piece color. The two fixtures have different example scores. No claims for other sizes, production delivery or persisted learning. Simulator shut down and app absence verified. Pending owner visual feedback.
