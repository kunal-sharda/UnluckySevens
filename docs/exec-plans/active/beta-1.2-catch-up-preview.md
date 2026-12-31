# Catch-up comparison [#59](https://github.com/kunal-sharda/UnluckySevens/issues/59)

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: owner wants to compare how much a returning player can look up after missing play.

## Approved delivery
Owner approved the board replay and gains-only lookup, lower ocean landing and Replay until first action. Checkpoint cleared. Integrate [#18](https://github.com/kunal-sharda/UnluckySevens/issues/18) and #59 together. Standard profile. Exact additional proof locked before integration: focused ProductionReceipt and CatchUpHistory tests for allocator cases, canonical gaps, viewer isolation, seven, retention and replay eligibility across duplicates, stale, restart and sibling replacement. Same six Messages routes, replacing A with no production and adding manual restart to Skip. Inspect native playback, zero and static gains. Inspect transcript and protocol diff. Fresh behavioral, architecture, product and constraint review, doc freshness and plan completion gate. Field checks on #63.

## Original scope and approval gate
DEBUG only on beta-1.2. Use the same deterministic Core sequence from local end turn to next local turn. A shows the previous turn and personal gains. B automatically plays the intervening public actions once with immediate Skip and a reopenable personal gains slip only. No persistent action ledger, transport, production history, preferences or rules changes. #18 owns production attribution. Stop at first visual review before integration, fresh reviews and completion gate. No product contract change until approved.

## Locked proof
Canonical screenshot runner with generation, iPhone Messages journeys for A, uninterrupted B with gains lookup, skip, missing history, Reduce Motion and Skip Animations. Inspect three representative artifacts (A, B clip including gains, missing). Use real motion policy with fixture overrides. Check viewer gating, ordered reducer events, board restoration, absence of opponent details on slip and no second playback on dismissal via source and scoped journeys. Initial plus up to ten diagnosed retries under QA. Diff/doc checks and simulator cleanup. Live deduplication across reopen, older bubbles, reconciliation, suspension and device delivery remain outside fixture proof.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| RECAP-001 | mechanical | #18 and #59 | Local roll receipts only, no rules or protocol changes | Source and fixture inspection | report:catch-up-fixture-source | pass | Original fixture used host-only revealedHand. Live query verification below |
| RECAP-002 | observable | owner | A and B, Skip, gains lookup and static fallbacks | Focused native journeys | report:catch-up-visual-journeys | pass | Six scoped journeys across attempts 2, 4 and 6 |
| RECAP-003 | judgment | owner | Choose what remains available after replay | Visual approval | report:owner-approval | pass | Owner chose board replay and gains |
| LIVE-001 | mechanical | #18 | Verified viewer production including suppression, zero and seven | Core tests and transcript inspection | report:production-receipts | pass | Two methods in ProductionReceiptTests, public TranscriptBubbleCopy roll branch and private ledger |
| LIVE-002 | mechanical | #59 | Bounded canonical history, deduplication, missing and expiry | History tests | report:ledger-recovery | pass | Three methods including upgrade in CatchUpHistoryTests |
| LIVE-003 | observable | owner | Ocean dice, skip, replay, private lookup and motion policies | Messages catalog | report:live-catch-up | pass | Static journeys and zero in live59-1, corrected replay and skip in live59-4 |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:constraint-audit |
| product-ux | yes | pass | report:product-review |
| behavioral | yes | pass | report:behavioral-review |
| architecture | yes | pass | report:architecture-review |
<!-- fresh-review:end -->

## Progress
Proof locked before implementation. Existing unrelated Build Guide edits excluded from commits.

Attempt 1 stopped at compilation before any journey. The dice and piece helpers took the round instead of its nested Turn. Correct both signatures and repeat the same catalog. No runtime artifacts generated.

Attempt 2 built and installed matching hashes. A passed and inspected (2 Wood, 2 Brick, Theo rolled 3 and built a city). The temporary clipped frame during expansion settled correctly. B failed at line 4607: the exported hierarchy contains catch.skip during playback and catch.lookup after, recording confirms the AX query followed expansion and playback too late. Runner log, result summary and still show the final pre-roll table. Move evidence read before expansion, use continuous video and lookup for natural playback, hold a separate skip fixture at step 2 for a deterministic tap. Improve replay legibility by moving the You label off the artwork and bounding preview type. Repeat only B and remaining routes. No change to A.

Attempt 3 uninterrupted B passed the lookup, return and unchanged action checks. Video inspection showed the first roll ticking away in compact presentation while Messages expanded. Within existing playback proof, bind the animation clock to the existing expandedLayoutRevision with the same 500 ms settling window used by dice. Repeat only timed playback and Skip after the serial fallback routes finish. No production host changes.

Attempt 3 Skip stopped at the shared eight-second expansion expectation (8116). The failure hierarchy and simulator still show a fully expanded board and 58×44 Skip button on the road step. The tap was never reached. Keep the same expanded-style predicate and use a 25-second timeout only for these recorded journeys. Run corrected B, Skip and remaining fallback routes in sequence.

Attempt 4 B passed. Inspected native clip shows both rolls, builds and later gains. Skip again stopped at style wait despite a 402×748 usable canvas in exported AX hierarchy and full board in the failure still. Runner and xcresult show no Skip action reached. Restore shared helper unchanged. For remaining static and Skip fixtures verify actual tall viewport and hidden UX controls after the same expansion tap, without claiming host style or lifecycle acceptance.

Attempt 5 stopped at 4605 because Expand was absent. Exported hierarchy and still show restoreChrome, 748 pt viewport and the held Skip step already visible on launch. Use that clean full-height entry directly when present, otherwise use the original shared expansion helper. Keep viewport and hidden-chrome checks.

## Visual checkpoint evidence
A from output/catch59-2/attachments/testCatchSummary (attachment A23B00B1) compares the immediately previous turn with all local gains. B from output/catch59-4/replay-and-gains.mp4 is trimmed at native speed. Maya rolled 6 then built a road, Theo rolled 3 then upgraded to a city. Core-generated before and after board models feed the mounted board. The final player tabs and bank behind it are the current table throughout. Tapping Your gains after playback shows 2 Wood and 2 Brick only. All results are scoped to this deterministic sequence. The separately held Skip fixture allows an AX tap without racing the animation.

Attempt 6 passed Skip, missing (F121D96B) and Reduce Motion in output/catch59-6. The inspected Reduce Motion recording goes directly to the same gains card visible near the end of B. Motion flags are injected through GameMotionPolicy, not device-wide settings. Attempts 4 and 6 share the exact extension binary, with matching install hashes. A is from the earlier build before replay-specific corrections. All three visual references are local ignored evidence. Existing production Game Information still has its previous-turn text. Whether to retire that text if B wins requires approval.

Skip Animations also passed in attempt 6. Task iPhone verified shut down and Simulator closed. This plan owns preview evidence. Product, design, architecture, QA, decisions and historical docs are unaffected by this DEBUG comparison. Awaiting visual approval, no fresh review or completion gate.

## Second visual round — default type and tabletop presentation
Owner flagged Accessibility Medium inherited from the device and bland presentation. Standard/checkpointed posture unchanged. Pin the catch-up catalog to Large unless explicitly overridden. Keep other catalogs unaffected. Emphasize the current actor, physical dice, new builds and dealt cards, with no extra history. Lock proof before edits: native iPhone summary, timed replay including later gains, missing history, held Skip and reduced-motion gains via the existing runner, explicit default size and matching hashes. Inspect up to three representative outputs. Prior policy proof for Skip Animations remains applicable. Diff/doc checks, isolated target cleanup, scoped commit/push. Preserve unrelated edits and other active simulator. Stop for judgment, no production, review or completion gate.

Default-size round attempt 1. Confirmed large in manifest and simulator preferences, matching hashes. Summary passed (19EA0BDA). Replay failed waiting for lookup at 4629. Runner, video, final simulator still and hierarchy show a 748-point canvas with Skip, still at Maya's roll after 20 seconds. The DEBUG clock depends on the optional style revision even where UX Lab has a full viewport. Use actual available height for the checkpoint clock, matching the existing iPhone fixture assertion, and retain the settling delay. No host or production behavior change. Resume at replay.

Default-size evidence: output/recap-large-1 summary 19EA0BDA, output/recap-large-2/catch-up.mp4 (native speed, 13.4 s including personal lookup), and output/recap-large-2 missing 7813A971 inspected. Both manifests show large and matching built/installed extension hashes. Simulator UIKit preference independently showed category L. Replay and held Skip passed, along with missing history. Read-only highlights follow public tile numbers or changed public roads and structures. The UX Lab preview uses an iPhone-specific height check, not a shipping host contract. No opponent receipt or persistent action log. No Core or transport changes.

Reduced and instant policy routes passed at Large. Verified restoration to Accessibility Medium, task device shutdown and Simulator closed. The QA guide owns the catalog default and override. Production flow, design, architecture, decisions and historical docs intentionally unchanged by #59. Await owner visual approval before integration, fresh review and completion gate. Separate concurrent work outside this slice is excluded.

## Owner-requested three-second board comparison
Keep standard/checkpointed and the approved Your gains treatment. Compare the prior illustrated clip with one new DEBUG-only board replay. At Large, use the same two opponents, rolls, receipt and builds. Remove between-turn waits and duplicate illustrations. Each 1.5 s turn overlaps short dice motion with local card travel toward the You tab, then lands the actual piece in place. Maintain uninterrupted captions, progress and Skip. Aim for 3 s of play after viewport settlement. Animate only confirmed local gains with an unambiguous source. Retain prior static fallback and summary paths.

Locked proof before edits: focused iPhone playback video at native speed, held Skip and Reduce Motion journeys with clean return, no game mutation and matching extension hashes. Inspect timing, tile/card alignment, placements, minimal captions and readable Skip. Reuse earlier unchanged missing-history/instant evidence. Initial plus diagnosed retries under QA. Diff/doc checks, target-only simulator cleanup and scoped commit/push. No production work, fresh review or completion gate pending visual approval.

Quick preview attempt 1 at verified Large: timed journey passed return, gains and unchanged evidence. Native 180 ms frame sampling showed Maya's roll label during compact startup and its card motion already gone on the full board. Theo's throw, two cards, and both placements visible. The DEBUG task can restart at index zero without replacing the previous roll view. Clear the previous event on size changes, settle at full canvas, then start the 3 s clock. Recapture timed route and held Skip. This fixes presentation only, not host lifecycle.

Quick attempt 1 held Skip passed. Reduced journey stalled before launching on the simulator home screen. After 326 seconds the runner was interrupted, xcresult shows cancellation with no AX attachments. No product conclusion. Retry on the cold isolated target with the same three journeys after the size-reset fix.

Attempt 2 timed replay passed. Inspected output/quick59-2/three-second-replay.mp4 at native speed and sampled every 0.2 s. In this 3.96 s export Maya rolls and builds a road, Theo rolls and upgrades to a city, and the local wood and brick fly toward You. Your Turn appears at approximately 3 s. The extra tail shows the handoff. Prior illustrated direction remains in output/recap-large-2/catch-up.mp4. The new mode trades a separate player transition and repeated prop row for overlapping dice and local cards plus actual landings. No decision for longer rounds is implied.

Attempt 2 all three journeys passed on the same matching build/install hash at verified Large. Skip uses the deterministic hold during the first build. Reduced motion skips the board sequence. Original simulator size restored, iPhone shut down and Simulator closed. This plan owns the new evidence. No changes to QA commands, product, design, rules, transport or historical docs in this motion preview. Awaiting visual approval, no production wiring, fresh review or completion gate.

## Owner feedback — smoother dice and collection
The 3 s trial was too fast. The retimed comparison was a video study, not a build. Keep standard/checkpointed, preserve the gains-only lookup and skippable board story. Author one DEBUG-only refinement on the existing two-opponent sequence. Budget by visible event: a short actual 3D throw, extra time only for confirmed gains with staggered pickup and deceleration into the local seat, and a readable placement. Preserve the board mount. No new ledger or rule, privacy, transport, or live-history changes. Do not infer longer-round acceptance or device performance.

Proof locked before editing: iPhone native-speed video for the two builds and two rolls at verified Large, inspect both throws, settled faces, receipt paths and placement readability, held Skip and injected Reduce Motion journeys, clean return with unchanged game evidence. Prior static summary, missing-history and instant paths unchanged. Same diagnostic retry ceiling, target-only isolation, diff and doc checks, cleanup and scoped commit/push. Stop for judgment before production integration, fresh review and completion gate.

Smooth attempt 1: matching hashes, verified Large. Replay and held Skip passed. Inspected output/smooth59-1/board-replay.mp4 and both throws at 160 ms intervals. The board uses one prewarmed SceneKit view with the existing contact poses and face mapping. The caption and tile rings reveal after the throw. Real portrait cards are rendered once per flight and follow staggered Core Animation paths to You. The 6.99 s unretimed export includes 5.82 s of authored motion plus entry and handoff. The two opponents each produce a receipt and build. No measured performance claim for a physical device or three-opponent round.

Reduced attempt 1 stopped on lookup after the coordinate-based Close tap (4738 in built test). Runner and xcresult reported one failed assertion. AX hierarchy and final still show catch.close and the correct 2 Wood, 2 Brick static gains. The recording shows the table expanding and the card moving while the coordinate tap was attempted. Use XCTest's live hittable button tap for dismissal and retry only the reduced journey. No product change.

Smooth attempt 2 reduced journey passed at verified Large with matching installed hash and live button dismissal. Each run matched its own install, with different builds across attempts. Task device restored to its prior text setting and shut down, Simulator confirmed closed. Active plan updated only. No change to production behavior, design, QA commands, decisions, Core, protocol or historical documentation. Await owner visual approval.

Approved integration. ProductionReceiptTests passed both methods, including exact multi-structure output, suppression, no gain, seven, outsider, non-roll and a recovered path. No wire changes.

Live attempt 1: installed/built hashes match at Large. Zero and uninterrupted replay passed. Inspected no-production slip and lookup. Native recording caught a partial throw during compact expansion before the expanded replay (the timing task used viewport height). The accepted once-only constraint requires using host expansion state, settling once and falling back to text on declined expansion. Attempt 2 repeats only the affected motion routes on the separate Beta12 Integration target. Scoped history tests passed both methods in /tmp/history59-1.xcresult, including real ledger persistence and an omitted-message path. Existing turn subtitle carries dice and total. Show this in the waiting header and retain the total in the local turn bar.

Behavioral review identified a LIVE-001 upgrade defect. Schema 6 can have a trusted predecessor without catch-up data. Seed from that predecessor, retaining incomplete-round status as appropriate. Repeat CatchUpHistoryTests with this regression and refresh both source reviews.

Motion attempt 2 zero passed. Replay failed at 4738. Runner, failed result, AX tree, still and clip show the gains slip before lookup, because a slow expansion took the compact fallback. Wait for the actual expanded host without a timer. Skip remains accessible throughout. Attempt 3 covers replay and held skip only.

Motion attempt 3 failed at 4749 after replay finished. Inspected runner, result summary, hierarchy, still and video. The table shows Replay and Your gains throughout the end of the recording. The lookup coordinate tap did not open the sheet. Switch to the live hittable lookup button as with close and repeat only Replay and Skip. No product change. All three history tests passed in /tmp/unit59-2.xcresult.

Fresh architecture and behavioral reviews passed after the upgrade correction. Both opened the history, Core queries, ledger and shell sources, tests, /tmp/unit59-2.log and /tmp/receipt1.log. Architecture checked local data ownership, authoritative attribution and unchanged protocol. Behavioral checked duplicate, stale, sibling, upgrade, viewer and expiry handling. Sibling replacement exercises the history boundary. Suspension uses dismissal and the persisted seen flag. Physical delivery and suspend/resume remain candidate checks.
Live attempt 1 passed all six independent iPhone tests with original text size restored after the run. Retain the static routes and zero production. The corrected timing requires independent clean motion results. Reviewed the static gains recording and no-production attachment.

Motion attempt 4 passed both journeys on matching hashes at verified Large. The native output/live59-4/catch-up.mp4 excerpt shows both ocean rolls, placements, Your Turn, Replay and lookup of two wood and two brick. Only the app controls playback. Skip fixture holds the first placement for reliable taps. A compact host can wait indefinitely for expansion with Skip still available. The failed diagnostic runs are excluded. Static evidence is in output/live59-1, including testCatchReduced and testCatchInstant with injected policy. No physical-device claim.

Fresh product-ux and constraint-auditor reviews passed. Both inspected scoped changes since 653c970, the owner docs, receipt and history logs, run manifests, sampled native playback and UI assertions. Product review also inspected the missing and zero attachments and confirmed pre-roll Dev expiry in source. The auditor reconciled original approval with LIVE-001 through LIVE-003. Neither claims physical delivery. Both task simulators restored to their original text size, verified shut down and Simulator closed. Linked candidate checks are pending on #63. Updated architecture, UI flows and this plan. Existing design, QA, locked decisions and historical references remain current.

Shared-tree completion gate passed the contract check, then stopped on four unrelated ignored iPad files under docs/design/workbench/ipad. Preserve the originals and run the same gate on a clean detached worktree of the scoped commit.

Standard completion gate passed on 43e4d74 in a clean detached worktree after linking the existing ignored output directory required by other active contracts. The first isolated audit lacked those historical results. Final gate log /tmp/gate59-clean2.log includes contract, harness audit, diff, doc freshness, generation and successful simulator build. Both implementation commits pushed to beta-1.2. The temporary worktree was removed. Shared-tree iPad workbench files remain untouched.
