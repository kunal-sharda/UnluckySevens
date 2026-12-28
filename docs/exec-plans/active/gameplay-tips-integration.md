# Contextual help integration

## Purpose and Outcome
Wire the reviewed topics from [setup and gameplay review](contextual-help-setup-preview.md) for #55 and the accepted draw flow for #14. Owner requested all remaining wiring and verification. The numbered PDF uses the 20 reference entries in contextual-tutorial-tips-review.md, sharing 9/10 and the award references, with related states after the set.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: Approved illustrated surfaces and selected first-use coaching, including persistence. No standalone tutorial, Core, payload or transport changes.

## Plan of Work and Locked Proof
1. Use one production route for illustrated help including topic-specific ⓘ, local score, supplies, card effects and draft preservation. Keep Build Costs read-only.
2. Implement once-per-local-learner cue and automatic cadence, topic controls and accepted draw handling. Check per-topic reset, relaunch and suppression using AppPreferencesTests plus GameDevPurchaseTeachingTests if present. Update DESIGN and UI flows.
3. Use canonical gen.sh, build, Messages catalog on iPhone at Large for setup, resources, Bank, seven, build, trade, score, draw and opt-in teaching interactions, one large-text context and one compact-width context where available. Check settings/reset, manual reopening with tips off, unchanged action evidence, private draw sequence and a representative visual comparison. Inspect failures and log before retry, at most three focused reruns per failure. Verify Simulator shutdown. Fresh constraint, behavioral and UX reviews, diff, doc freshness and completion gate. No device or release claims. Keep unrelated build-guide work untouched.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| TIP-001 | mechanical | owner | Shared production help without debug preference gates or rule changes | Diff, contract and owner doc audit | report:source, ui-flows, DESIGN, generation and diff | pass | See #55 |
| TIP-002 | observable | owner | Opt-in only, persistent topic cadence, one cue, re-enable, private first draw then new effects | Preferences tests and Messages journeys | report:uls-tips-unit-final, tips-live-2 through tips-live-4 | pass | #55 and #14 |
| TIP-003 | observable | UI flows | Help opens with tips off, preserves draft and returns to action | Messages catalog and accessibility assertions | report:tips-live-2, tips-xxxl-1 | pass | Local actions |
| TIP-004 | judgment | owner | Approved illustrated panels and strategy treatment | Compare selected captures with approved set | report:tips-live-2 through tips-live-4, tips-xxxl-1 and tips-live-mini2 | pass | Device layout |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:tips_contract checked TIP-001 through TIP-004, staged and unstaged sources, all 25 tests and 11 simulator passes including retries, counter and copy. |
| behavioral | yes | pass | report:tips_behavior_review reviewed source, 25 tests and nine simulator journeys. Isolation, cue and trade findings resolved. |
| product-ux | yes | pass | report:tips_product inspected native Large, XXXL and mini images. Verified counter, footers, icon contrast and strategy treatment. |
| architecture | no | not-applicable | No module or protocol changes |
<!-- fresh-review:end -->

## Living Record
Locked proof before implementation. Existing simulator images assembled and inspected in the 20-topic review PDF. Local review artifacts remain untracked.

## Validation and Outcome
All scoped simulator checks passed. See the detailed proof below.

Attempt 1, output/tips-live-1. Harness failure before setup. The test summary, XCTest activity, hierarchy, simulator still and runner log show the extension at compact Open Lobby after the tap. The button remained at x36.8 y700.5 during heavy host load. No game fixture opened. For attempt 2 use the existing launch-time fixture injection to request expansion and load setup-placement directly. Combine the adjacent manual setup states, post-roll help checks and successive automatic introductions into journeys with the same assertions. Keep cold launches per catalog route. Native tests of the launch gate itself are outside this slice. Use one active simulator at a time. A compact 13 mini test device was created for this slice because only full-sized iPhones were installed.

Preference and accepted-handoff tests passed 25/25 on the first build. Retired the unused Building costs switch and stale checkbox/timing views because the approved reference is always read-only. Updated old control checks to use Settings and test actual reference actions. Recheck the same tests after cleanup. Update QA owner guidance for ordinary tips-off fixtures and explicit opt-in teaching routes.

The behavioral review found a production isolation gap before final checks. The read-only walkthrough also mounts GameShellView and only some steps give it a tutorial header. Explicitly exclude the walkthrough from manual controls, lesson and draw triggers and cue recording. Verify all three call sites and guard paths in fresh source review. Do not change the walkthrough content. Guard cue delivery while another panel is active.

Compact Large test passed (output/tips-compact-1). Both panels fit the 13 mini, including Quick strategy, both rounds and Done. Inspected the undimmed simulator still and found a production defect in the adjacent setup order rail. Its fixed columns need 378 points before shell insets, clipping the placement counter. Owner notified before expanding proof. Extend TIP-004 narrowly to include the counter, keeping the three seats. Allow the columns to contract. Reuse the compact test with a trailing and leading text bounds assertion and inspect the new still. The original temporary device was removed after the first pass, so use a fresh compact target for this check.

Independent UX review found a 1.79:1 cue contrast on cream. Use the strategy symbol's dark amber for the icon on the score and deck surfaces (4.33:1), retaining the existing accent on felt. Verify by palette calculation and the planned large-text run. Keep the second round's screenshots as behavior evidence for unchanged flows and refresh the PDF from integrated captures.

Attempt 2. testManualSetupHelp passed all three entry points and snake order. testDevPurchaseTeachingCadence passed the previously unverified #14 sequence of two Knights then Monopoly with the real accepted successor, inventory, effects, repeated-type suppression, draft evidence and board stability. See output/tips-live-2. The primary and secondary automatic buttons used 18 points apart for Bank and 4 for new cards. Reuse the reviewed Dev spacing and actions for all automatic tips. Confirm first-use dismissal and the manual Done control in the already planned compact recheck.

The same attempt passed testAutomaticSetupTeaching. setup-placement showed the automatic panel once, first road remained manual and returning to setup did not repeat the tip or cue. Second placement then Bank appeared at their intended moments. Manual Bank reveal and help reopening preserved both pile values, an unchanged board and game evidence. Inspected the five attachments. The ordinary build passed before final presentation refinements.

testAutomaticSevenTeaching, testSevenHelpPreview and testManualTableHelp passed. Verified 9 to 4, draft retention, manual robber after disabling tips, real player and Bank trade drafts and quote, all three build choices, private local score, expanded award rules, counts and manual effect lookup. Inspected captures. The next test failed before running. In output/tips-live-2, testDevDrawHelpPreview's result and runner log report a timeout loading Accessibility during test runner initialization. Still shows SpringBoard, no AX hierarchy or test activity exported. Infrastructure interruption during a long gap in host time. Retry only the six-draw and as-yet-unrun Settings routes with a clean target launch, same actions and assertions.

Review of TIP-001 found an approved copy error against the Core edge pair query and the owning Road Building flow. The effect said up to two when both placements are required. Owner notified. Correct this one phrase and verify that the six-draw assertion, manual reference and integrated screenshot agree. Do not change rules. The prior evidence remains proof of cadence only.

tips-live-3 passed the six-draw sequence after the cold launch, including both Knights, Monopoly, VP, Year of Plenty and Road Building. The attached images show all three later card effects and the shared automatic footer. This revision preceded the two-road phrase fix, so retain that as a text check on the compact pass. The large-text test scrolls back to Starting deck when needed and attaches the manual reference.

Settings attempt 1 in tips-live-3 failed before entering Settings. The xcresult activity and runner log show the extension was launched from the drawer and the test tried to refocus an occluded iMessage composer after a long time jump. The failure still and hierarchy show the table was already expanded. Recheck extension presence before retrying the drawer, only tap a hittable composer and use a command-scoped idle assertion for the simulator journey to avoid sleep interruptions. Rerun Settings only.

The focused Settings rerun passed (output/tips-live-4). Checked the individual choice across master toggle changes, Enable all, the fresh Bank lesson, dismissal and stable gameplay evidence. The eight Large journeys have passing results across tips-live-2 through tips-live-4. The ordered sheet uses 24 Messages captures, with the final three pages for the extra states.

output/tips-xxxl-1 passed testScoreHelpPreviewLargeText at XXXL and restored Large. Inspected the manual effect list with scrollable content and pinned Done, and the Starting deck control. Both award rules, two badges, ties, private score and all five totals passed the assertions. The unrelated End turn label behind Build Costs truncates at XXXL. Keep that in the table accessibility follow-up, outside this tips proof set.

Final generated workspace rerun passed 19 AppPreferencesTests and six GamePurchaseTutorialTests (report:uls-tips-unit-final, 25/25). The iPhone 17 test target was shut down before starting the compact recheck.

The focused 13 mini check testCompactSetupHelp passed (output/tips-live-mini2), including Turn off tips, manual reopening, expanded setup diagram, Done, and both rail edges with the exact 1 / 6 counter.

The same 13 mini passed the full six-draw sequence with the corrected two-road wording (testDevDrawHelpPreview). Cleanup verified no booted simulator and no running Simulator app. Removed the temporary 13 mini. No uncoached player study or two-device delivery test was performed.

Final check: refreshed the Bank and corrected Road Building captures in the local PDF and inspected the rendered pages. make build passed (report:uls-tips-build-final). The scoped verification contract, doc freshness and diff checks passed. make completion-gate stopped at the repository harness audit (report:uls-tips-gate). Independent schema checks locate the failures in grouped-build-supply-preview (missing rationale), player-strip-tool-mat-preview (profile) and setup-build-chooser-preview (auditor requirement). The audit also reports four unowned iPad workbench files, stamp-originals.zip, tree-and-road.png, tree-and-road.pdf and stamps-and-drawing-ideas.zip. These are unrelated and unchanged. No repository-wide completion or release claim.
