# Owned Dev Cards and purchase inspection
## Purpose and Outcome
Preview [#14](https://github.com/kunal-sharda/UnluckySevens/issues/14) following [the sprint](beta-1.2-verification-sprint.md) and [Build Costs](beta-1.2-costs-help-closure.md). The [earlier guidance experiment](beta-1.2-dev-timing.md) was about purchase teaching. This comparison concerns the manual chooser and purchase layout.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: The owner wants to see the UI before wiring. Stop at the visual decision. No actions, production routes, rules, preferences or release UI changes.

## Locked proof
- Round one, up to three DEBUG-only iPhone 17 Accessibility Medium Messages captures via bash ./scripts/run-ui-screenshot-catalog.sh iphone scripts/ui-screenshot-catalog-dev-inspection.txt. Use the real board, Core costs, existing card faces and private panel models. Show a blocked buy, two mixed purchases with passive VP and a spent action. Inspect native captures and verify stable board, dismissal and no gameplay action. Standard QA circuit breaker. Maximum two visual rounds.
- Approval gate: user judgment of the three proposed layouts. Hold production wiring, fresh review and completion gate until approval. Before integration, verify remaining pre-roll appearance with owner. Lock the next proof set for actual activation, disabled reasons, empty deck, forced/off-turn inspection, private eligibility, accessible announcement, purchase and dismissal regression tests at both sizes.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| DC-001 | observable | #14 | Three real preview states preserve the table | Native captures and dismissal assertions | report:preview | pass | Visual checkpoint |
| DC-002 | judgment | owner | Approve design before integration | Owner visual decision | report:approval | pending | Approval required |
| DC-003 | mechanical | #14 | Production respects private legal actions and safe inspection | Subsequent integration tests | report:integration | pending | Future phase |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | report:pending |
| architecture | no | not-applicable | Existing projection only |
| behavioral | yes | pending | report:pending |
| product-ux | yes | pending | report:pending |
<!-- fresh-review:end -->

## Living Record
- 2026-12-29. Locked preview scope before edits. Replace only the lower hand and actions during inspection. Keep the board, supply and seats in place. Do not enable any real purchase or play callbacks.
- Round 1 diagnostic d14-a1, ready. Inspected xcresult summary and actions, hierarchy, screenshot, runner log and simulator still. Geometry assertion caught the footer beginning at y701.25 across a board ending at 704. Adjacent mixed labels also run together. Preview fit failure. Keep the same assertion. In round 2 give the owned row the existing header's right-hand action, use separate counts at accessibility sizes only, and leave the blocked purchase with its own Cancel button. Run all three original cases.
- Round 2, output/d14-a2. The built and installed extension hashes match (e7acb7b0a8a3). All three iPhone 17 Accessibility Medium journeys passed. Inspected native images: two mixed action types have separate timing lines, 2 hidden VP has no action label, the missing sheep accompanies the cost and disabled Buy Dev Card, and the spent state has no gold action outline. The footer stayed below the ocean, Done or Cancel restored the hand, and board frame, mount and gameplay evidence were unchanged. The mixed case clears the local player by only a few points. Check for breathing room on smaller phones after approval.
- These are distinct fixtures. Ready has 2 hidden VP and spent has 1. They are not a purchase or play sequence. The preview limits text growth in tight slots. No claim about fully scaled Dynamic Type, VoiceOver, empty deck or forced-step activation. Buy and play have no live callbacks. The header and lower-slot alternatives activate only for DEBUG fixture IDs. No production change or owner spec rewrite.
- User decision pending. Simulator shut down, GUI absent, diff and doc freshness checked. Pause at visual review without production routing, fresh review or final gate.

## Owner-requested default text comparison
Standard checkpoint, visual review still pending. Repeat the same three existing DEBUG routes at iPhone 17 Large (default), no layout changes. Use the dev-inspection catalog and inspect its in-panel XCTest attachments before dismissal. Verify size, hashes, board stability and dismissal, isolated simulator cleanup, scoped diff and doc freshness. Initial plus at most two diagnosed retries. No integration, fresh reviews or completion gate before approval.

- Default iPhone 17 Large passed all three Messages routes on attempt one with matching extension hashes (a9509ba43b36). Inspected the open-panel XCTest attachments. Catalog stills show the hand after dismissal. The mixed Knight and Monopoly counts fit closely on one line each. Board placement, mount, gameplay and hand restoration checks passed. Verified Large, simulator shutdown and GUI closed. Visual approval remains pending.

## Owner-requested double-tap study
Standard, checkpointed. Preview only on a separate DEBUG fixture with an affordable hand. First deck tap shows the cost and double-tap cue, second sends a face-down card to the hand. No drag, confirmation sheet, live purchase or change to tutorial settings. Lock one iPhone 17 default-size Messages catalog journey with video, inspect cue, motion and settled hand, assert unchanged board frame, mount and canonical action evidence. Check scoped diff, doc freshness and simulator cleanup. At most two diagnosed retries. Hold production, reviews and completion gate for owner approval.
- Initial test build stopped before launch. The flight overlay referenced a flag outside its local scope. Move the overlay next to the existing board anchor reader inside that scope and repeat the single route.
- Run 2 preserved the board but the recording and final hand showed only a single hint, despite two separate coordinate events in XCTest. Center the hint, use the deck button directly for discovery and native doubleTap after expiry, and require changed ownership and payment in addition to stable canonical state. Final focused rerun.
- Run 3 passed on iPhone 17 Large with matching extension hashes c766d90424b4. Inspected the recording. One tap showed the centered cost and hint, then expired without a draw. A native double-tap flew the card into the owned stack (6 to 7), with sheep, wheat and ore each moving from 5 to 4. Board frame, mount identity and gameplay evidence stayed stable. Simulator restored to Large and shut down, GUI closed. The two-second second-tap window is a design assumption. One simulated draw per fixture, no real transactions or tutorial changes. Owner review pending.

## Hand highlights and standard headline
Standard checkpoint, owner requested. Keep the flight, replace duplicate cost symbols with highlighting on the three actual hand cards, distinguish shortages, reuse the turn headline and preserve side controls. DEBUG only. Lock the matched affordable and missing-sheep iPhone 17 Large Messages journeys, recording first-tap cues and double taps. Verify displayed cost, blocked hand, paid hand, board frame, host and action evidence, simulator cleanup, scoped diff and doc freshness. Initial run plus two diagnosed retries maximum. Approval pending before integration, fresh reviews or final gate.
- Owner added the shared focus treatment during capture. Use the existing amber prompt for both draw states, plus a separate two-state owned-card checkpoint using the same top bar. Standard/checkpointed, verify Ready and Spent at default iPhone 17 size, conditional End Turn, Back below the cards, footer clearance and restored hand, stable board/mount/action evidence. Two catalog pairs with at most two diagnosed retries per failed journey. No change to required or active card drafts. Record the invariant in DESIGN.md.
- Both original cost routes passed. With the shared prompt, all four iPhone 17 Large Messages journeys passed on the first run (matching extension hash b9a983233289). Inspected recordings and open-panel attachments. Amber instructions replace dice, eligible End Turn remains, Back clears the board and restores the hand. Ready mixed counts remain tight. Available costs lift with gold outlines, missing sheep stays low with red outline and named warning. Double tap spends one of each and lands the simulated seventh card, or spends nothing when short. Board, mount and canonical evidence unchanged. Large restored, simulator shut down and GUI closed. Default size only for this revision. Visual approval pending.

## Compact owned-card controls
Owner requested a lighter Back control and legible mixed counts. Standard checkpoint, DEBUG only. Keep the amber prompts, End Turn and card faces. Verify two iPhone 17 Large Messages inspection routes with open-panel attachments, per-column counts, Back below tiles with at least 44 pt hit height, clearance from board, stable mount and action evidence and restored hand. Initial run plus at most two diagnosed retries. Check diff, doc freshness and simulator cleanup. No purchase or production changes, reviews or completion gate before visual approval.
- Both default-size iPhone 17 journeys passed on the first run (matching extension hash 2ad31516cd5f). Inspected the open attachments. Ready and new are stacked within their own columns and the quiet chevron Back stays aligned in both states. At least 44 pt hit height, footer clearance, eligible End Turn, prompt, hand restoration and stable board, mount and action evidence passed. Large restored, simulator shut down and GUI closed. This revision awaits visual review. Product and design contracts unchanged.

## Card-face counts
Owner accepted returning to larger cards with the quantity on the face, a small new-copy marker, and only names below. Keep existing symbols until the separate artwork decision. Standard checkpoint, DEBUG-only. Lock Ready and Spent at iPhone 17 Large in Messages. Inspect open-panel attachments for quantity, new subset, playable outline, name legibility and spacing. Verify count descriptions, regular prompt, eligible End Turn, Back target and dismissal, clearance, mount and gameplay invariance. Initial run and at most two diagnosed retries. Scoped diff, doc freshness, simulator cleanup. No production, fresh reviews or completion gate pending visual approval.
- Ready and Spent passed on the first iPhone 17 Large run (matching extension hash 053c39fa26f6). Open-panel attachments show 42 × 52 pt faces, totals and 1 new badges on mixed stacks, names below and playable outlines only in Ready. Existing symbols are faint behind totals. Verified mixed and held counts and hidden VP accessibility values, prompts, eligible End Turn, Back size and dismissal, footer clearance, board frame, mount and unchanged gameplay. Large restored, device shut down, GUI closed. Owner visual review pending. No production artwork or behavior change.

## Lower owned row and clearer Back
Standard, checkpointed, owner requested. Move the owned-card row slightly lower and use a compact visible Back affordance with a 44 pt target. Retain the face size, counts and header. No tutorial, player details, purchase or production changes. Lock iPhone 17 Large Ready and Spent Messages journeys and compare open-panel attachments to the preceding review. Verify clearance, Back target and dismissal, counts, stable mount, board and gameplay evidence. Initial run plus at most two diagnosed retries. Scoped diff, doc freshness and simulator cleanup. Visual decision pending before production, fresh review and final gate.
- Both iPhone 17 Large routes passed on first run, matching hashes 0e99aaefa0ce. Inspected open captures against previous round. Row moved down 8 pt, compact 78 × 30 outlined Back retained a 44 pt target. Counts, board clearance, mount, hand restoration, prompt and action evidence passed. Restored Large, device shut down and GUI closed. Visual review pending. Player details already show public totals under Cards played. No specific discovery tip found or added.
