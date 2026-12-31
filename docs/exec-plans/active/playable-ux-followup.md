# Dice and game copy follow-up

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: Owner selected the remaining findings in [the playable audit](playable-ux-audit.md) and specified tap behavior and purchase copy. No rules or wire changes.

## Locked proof
Run focused Messages tests for dice phase and completion, Dev and discard presentation, trade, player details, results and related new copy tests. On iPhone 17 via the isolated screenshot runner at Large, check normal and skipped roll playback, testDevPurchasePromptAndEndTurn, testSevenHelpPreview, incoming trade, opponent victory and standings. Check larger text for standings. Compare native captures, hierarchy, identifiers, local count summaries, actual revisions and accessible labels. Verify setup/turn settings identifiers at source and via available harness controls. Keep accessibility instructions, remove visible dice prompts. Motion disabled starts settled. No hardware or spoken VoiceOver claim. One initial attempt and at most two diagnosed retries per journey. Inspect log, result and available hierarchy and still before retry. Standard gate, independent constraint, UX and behavioral reviews and simulator cleanup.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| FU-001 | observable | owner | Tap rolling dice to settle, tap settled dice to dismiss without visible instructions | Dice tests and playback journeys | report:dice | pass | One authoritative roll |
| FU-002 | observable | owner | Tap again to buy, End Turn and explicit discard goal | Purchase and seven controls and state | report:labels | pass | Preserve rules |
| FU-003 | mechanical | audit | Trade hand reports local counts, Settings identifiers stable, grammar correct | Tests and control source | report:access | pass | No private opponent data |
| FU-004 | judgment | audit | Results describe played or revealed cards, labels fit | Results, standings and trade captures plus tests | report:readability | pass | No ownership inference |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:review |
| behavioral | yes | pass | report:review |
| product-ux | yes | pass | report:review |
<!-- fresh-review:end -->

## Living record
Continue from e0f87bb. Split dice, purchase and discard wording, and accessibility and results across three agents. Parent owns checks and integration.

All three changes integrated. Split the seven Large routes into the two playback tests and the remaining five to run the roll checks while the other agents added assertions. Validation uses a clean checkout plus the scoped diff because the main workspace contains unrelated design scratch. The setup identifier is source-checked, with the turn counterpart exercised in standings. Captures and test manifests live under ignored output/playable-ux-followup.

Animated roll passed. Skipped attempt 1 failed the immediate host style assertion before Roll, with the expected fixture and skip preference and an expanded 402×748 canvas in the saved hierarchy and still. Wait for the existing presentation-style signal before testing. Retry skipped route only.

Dice evidence in roll and skip shows 3 + 2 = 5 without instructions and one revision 8 → 9 in both journeys. Retry passed. Large1 purchase passed prompt, expiry without mutation, End Turn and one accepted draw. Discard passed the exact target plus 0/4 and 1/4 progress before and after help.

Incoming trade passed five exact counts and counter review. Opponent result attempt 1 stopped on the Messages expansion wait (line 8509) ahead of history assertions. Saved hierarchy shows the full expanded canvas and correct Knight history and the simulator still shows the complete result. Isolate this route on fresh app launch to avoid retained presentation state. Keep the same assertion.

Win attempt 2 passed with the same expanded assertion, one Knight played, final score matching the seat, preserved canonical state and New game sizing. Fresh behavioral review passed FU-001 to FU-003 including revision checks, unchanged purchase guards, exact selection and local-only trade hand.

All 56 focused tests across the seven locked suites passed, including natural completion and Reduce Motion phase checks, player count grammar, empty history with held cards, and hand summaries. Large standings passed the Settings identifier and exact held counts. Visually checked all Large captures including “1 Dev Card held” with zero public plays. Design and UI flows own the wording and interaction updates. No rules, architecture, decision, QA or historical changes needed.

Accessibility-medium standings passed and shows the singular wording wrapping cleanly in the scrollable panel. Gallery of 19 captures inspected. The original accessibility-medium setting was restored, iPhone 17 verified shut down and Simulator absent. Spoken VoiceOver, hardware and other devices were outside the proof set.

Independent product UX review passed all 19 images and diff. Residual ambiguity on the opponent result: the spread is local, and the accessible label explicitly says “you”, but the short visual heading next to the winner leaves the player implicit. No fit or behavior blocker.

Fresh constraint audit passed FU-001 through FU-004 against the 56 tests, eight journeys and native captures. Setup Settings was source-verified only.

Standard completion gate passed in the isolated checkout, including harness audit, generation and build. Doc freshness and diff checks passed.
