# Beta 1.2 conversation bubbles (#17, #52)

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: owner delegated the full repair and asked to return with the fixes. Preserve the established board, felt, scores, player identity and fixed artwork size. No protocol, game rules, delivery, in-game controls or distribution changes.

## Locked proof
Run TranscriptBubbleCopyTests, TranscriptTradeSnapshotRendererTests, TranscriptBubbleImageRendererTests, TranscriptTransportSupportTests and StatePublicationHandoffTests on the 16 Pro simulator. Export all production renderer fixtures and inspect at bubble scale. Verify geometry, large quantities, recipients, long names, score ordering, neutral draw, public-only counter and continuation wording. Build a current-only gallery. Use an isolated temporary DEBUG catalog driver with the same production components to inspect unsent Messages drafts at Large for setup, trade and victory on a dedicated iPhone 16 Pro. Allow two visual rounds, initial plus two diagnosed retries per failing journey. Fresh behavioral, UX and independent audit, diff, doc freshness and standard gate. Do not send messages.
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| POL-001 | mechanical | owner | Public next actors and specific prior actions, correct counter terms, neutral endings | Focused tests and diff | report:pol-5-and-pol_behavior-and-results_review | pass | Clarity |
| POL-002 | observable | owner | One card size, legible responses, full public scores on fixed canvas | Gallery tests and inspection | report:art-5-and-results_review | pass | Fit |
| POL-003 | judgment | owner | Consistent results and trade hierarchy with no stale previews | Fresh UX inspection | report:pol_ux-and-results_review | pass | Readability |
| POL-004 | observable | QA | Native caption and art compose correctly in local drafts | Catalog screenshots | report:pol-drafts-final-and-type-and-results_review | pass | Host fit |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:pol_audit-and-results_review |
| product-ux | yes | pass | report:pol_ux-and-results_review |
| behavioral | yes | pass | report:pol_behavior-and-results_review |
<!-- fresh-review:end -->

## Findings
The previous local comparison mixed old production and proposed results from the archived beta12-bubbles-final manifest with trade studies. The cream banner predates fe09dd2. The current renderer still has 46×58 and 34×43 cards, and original offers can appear beside a counter receipt. Replace only the shared bubble components. Sources of actions and trade terms remain Core publicContinuation and the existing panel projection.

Round 1 passed 46 tests in output/pol-1.xcresult. Exported 17 attachments. At 360×260 the four-player winner group touches the left edge. Tighten icon spacing and inset names. The transcript-only lobby shows “Waiting” under each open seat and hardcodes “Standard board” even for edition invitations. Under the original clarity and waiting-label request remove those lines and verify both existing roster images. Round 2 uses the same proof and is the final planned visual pass.

Round 2 passed all 46 focused tests in output/pol-2.xcresult. Exported attachments to output/art-2, inspected 17 at 360×260. The lobby renderer uses 2x, other images 3x, all have the same layout size. Gallery includes 13 distinct renderer examples from this run, omits duplicates, and labels the synthetic five-type case. Independent UX review passed POL-002/003 including winner inset, neutral draw, long names and quantity badges. Long raster names may shorten. Independent behavioral review passed POL-001 and data path for POL-002, including single vs multiple counters, pending replies, public-only data and unchanged rules and payload.

Owner revision after round 2, 2027-01-01. The score strip still shrank the map and the lobby should use the live table and seats. Replace those two treatments in this delegated slice. Use the real clipped table shape, cream nameplates and an unnumbered, unoccupied island without a robber. Keep the full-size gameplay map behind corner standings with clearance for Messages overlays. Add matching board-center pixel and four-seat checks to the same suites. Two revision rounds maximum. Supersede prior result and lobby visuals, retain the setup and trade draft evidence as those paths are unchanged. Capture replacement victory and populated lobby drafts via the isolated catalog, then refresh reviews and run the gate. No change to live lobby, trade controls, rules or sending.

First owner revision passed all 47 tests in output/pol-3.xcresult. Board center matches. Renderer inspection showed the first-place score against the upper edge near the Messages app icon. In the last revision round, reserve the lower-left corner for first place, keep the upper scores inward and lower their names below the native badges. Remove the lobby shadow on text by compositing the whole seat before drawing its shadow. No extra journey.

Final revision passed all 47 tests in output/pol-4.xcresult including center-pixel comparisons against the actual gameplay snapshot and a four-player lobby. All 18 output/art-4 attachments were inspected at 360×260. The final renderer gallery has 14 distinct examples, all 3x. Refreshed independent behavioral and UX reviews passed POL-001 to 003. Empty seats use plus marks, the unoccupied sample island is independent of the game seed, and all public scores remain readable with the winner in the lower-left corner. Earlier directories describe superseded rounds. The setup and trade drafts in output/pol-drafts passed with verified Large and matching installation hash. This draft run used the previous result layout, whose victory screenshot is excluded.

POL-004 passed. Inspected all four selected unsent native iPhone 16 Pro drafts. Setup headline and road receipt fit. Pending counter identifies original offer and remaining player. Revised victory score tabs and lobby seat plates clear native chrome in output/pol-final-drafts. Verified Large, matching installed hash and all changed production files identical to the isolated driver source. Only a temporary DEBUG fixture insert using placeholder payload and UI route were added outside the branch. No send, physical device or VoiceOver claim. All simulators shut down and Simulator closed. DESIGN, UI flows and QA guidance updated. Architecture, protocol, decisions and history unchanged.

Independent constraint audit passed POL-001 through 004, verifying 47 tests, all renderer captures and the 14 distinct gallery images plus four native drafts against attachments. No blockers.

2027-01-01 gate correction. The standard harness audit caught rounded system font variants at the trade quantities and result scores. Use the required SF Pro with monospaced digits. This is a sourced mechanical typography correction, no new direction. Repeat the same focused unit and artwork set, refresh the two affected native drafts (trade and victory), repeat independent reviews and rerun the gate on corrected sources. Keep the unchanged setup and lobby drafts.

SF Pro correction passed 47 tests in output/pol-5.xcresult. Re-exported all 18 attachments to output/art-5. Independent UX review passed all nine affected designs including double digits and long names. Behavioral review confirmed only the two font styles changed. Identical production files in updated isolated draft build.

Final trade and victory drafts passed in output/pol-type-drafts with matching hash 7ce6d8cc and Large text. Inspected both for SF Pro numerals and Messages clearance. Final local gallery uses 14 distinct output/art-5 images and the unchanged setup from pol-drafts, unchanged lobby from pol-final-drafts and both pol-type-drafts captures. Verified Simulator closed and all devices stopped.

Final audit refresh passed all four constraints against the SF Pro changes, 47 tests and 18 gallery entries.

Corrected standard completion gate passed the contract, harness audit, doc freshness and MessagesExtension build.

## Victory caption follow-up
Standard, direct. Owner requests “(name) wins” with points left on the artwork. Under POL-001 and POL-004 verify singular, plural, bounded names and retained summary via copy and image renderer suites, plus four affected unsent gallery drafts at Large on iPhone 16 Pro. Two diagnosed retries, fresh constraint review, diff, doc freshness and standard gate.

Owner clarified the gallery must use selected Scorebook in actual result bubbles. Replace the superseded corner-tab design for victory and draw, distinguish host-ended results without a winner or draw mark. POL-002/003 now check the selected 6pt clear badge, compact board on the left and public scorebook on the right. Validate final production attachments for three and four players, draw and host end, native capture of those four instead of interim caption-only drafts, current gallery only. Same standard direct posture, review and gate.


The scoped copy and image renderer run passed all 34 tests (output/wins-1.xcresult). Its four production attachments show the approved table, public standings, badge gap and neutral host ending. The earlier caption-only draft run is superseded. Build the four updated gallery entries from these new attachments. The score-1 native catalog passed on iPhone 16 Pro, Large, with matching install hash de6cd3f5. All four results match the expected captions and production artwork. The current 46-entry gallery and nine-page PDF reuse 42 unchanged drafts from native-1. No messages sent. Simulator shut down and cleanup verified. Fresh results_review passed POL-001 through POL-004 including source, behavioral tests, UX and gallery checks.

Standard completion gate passed the verification contract, harness audit, diff, doc freshness and Messages extension build for this follow-up.

## Short winner names and flat scorebook
Standard, direct. Under POL-001 to POL-004 use the scorebook name for the visible winner, retain full accessibility names and points in summaries, remove cast shadows within result artwork. Lock proof to both bubble copy and image renderer suites, four production attachments and unsent Large iPhone 16 Pro drafts, fresh review, diff, doc freshness and standard gate. Two diagnosed retries per journey.

Fresh review identified that identical names use numbered seat prefixes. Preserve the prefix and first name together and verify multiword and single-character duplicates in the locked copy suite before capture.

All 35 tests passed in wins-flat2. The four production renders in wins-art-flat2 match the resources used for flat-1. The native iPhone 16 Pro drafts passed at Large with matching build and install hash ae842af3. Confirmed “Alexandria wins”, “Avery wins”, neutral draw and host endings, and no cast shadows. The fresh results_review audit passed POL-001 through POL-004 including the current 46-entry gallery, copy, UX, duplicate-name and public score checks. No sends. Simulator shutdown verified.

The standard completion gate passed including doc freshness, verification contract, diff, harness audit and Messages extension build.

## Robber caption
Standard, direct. POL-001 and POL-004 cover a copy-only change to “Avery’s turn to steal” after the robber moves, retaining the movement receipt. Lock proof to TranscriptBubbleCopyTests, one native unsent draft on iPhone 16 Pro at Large, independent review, diff, doc freshness and standard gate. Two diagnosed retries per failing journey.

The native catalog reset the same simulator while XCTest bootstrapped. No unit assertions ran. Serialize the focused retry after the catalog exits. Owner also requests an action audit and existing iPhone screen evidence. Compare all setup and turn enum cases plus continuation routes against production copy, tests and gallery. Verify prior HOT-001 captures and hashes for all ten sizes, check layout source drift, and publish local proof without new device coverage claims.
The concurrent native runner also exited at launch (Mach -308). With the isolated copy retry passing 26 tests, retry the native capture on its own after the runner shutdown.

The isolated retry (wins-steal2) passed all 26 copy tests. Audited the 3 SetupIntentV1, 19 TurnIntentV1 and 4 GameLifecycleIntentV1 cases against the builder and fixtures. Lifecycle handlers route to resignation, drawProposed, drawVote and hostEnded in LobbyDriverViewModel. All ten PublicContinuationV1 cases have prompt checks through resulting state. Gallery coverage includes lobby, start, resend, shared trade states and result variants. This checks public messaging, not exhaustive action sequences or delivery.

Reverified HOT-001 from 183e023. All 110 gallery PNGs matched their respective attachments byte for byte. Ten manifests show passing Large runs and matching built/installed hashes. Changes since that run affect transcript rendering, not in-game layout. Compared all ten original setup headers at default text. No collision in the subtitle, help control or order row. An iOS notification obscures part of the iPhone 14 offer heading only. Local 12-page proof includes the header detail and all 11 full-screen comparisons. No new physical device, alternate text size or orientation claim.

The serialized native retry passed at Large on iPhone 16 Pro with matching build and installation hash 7064ad88. Fresh results_review passed POL-001/004 and confirmed both lines in the unsent draft and refreshed gallery. Simulator shutdown verified. No sends.
