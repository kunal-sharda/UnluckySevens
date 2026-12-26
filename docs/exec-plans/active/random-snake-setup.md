# Random snake setup

## Purpose and Outcome
Resolve [#62](https://github.com/kunal-sharda/UnluckySevens/issues/62) for new games and make the related #55 setup disclosure conversational. The owner requested both after reviewing the illustrated tips. See [setup preview](contextual-help-setup-preview.md) for the separate wider help approval boundary.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: The owner explicitly requested the missing rule and wording correction. Only the game rule ships here. The copy stays in the existing DEBUG preview.

## Context and Boundaries
The PRD calls for a random snake draft. Keep the locked roster, host, color indices, canonical fields, validation, unrelated RNG streams, saved games and normal turn rotation intact. Use Core to shuffle round one once from the master seed, persist the existing order with its reverse and hand the first roll to the first remaining placer. The next ordinary turn follows the existing circular roster. Never reconstruct an ongoing setup from the seed. Existing unseeded fixture and tutorial entry points keep their scripted order.

## Plan of Work and Locked Proof
1. Core and real Start wiring, including setup resignation and first roll. Run Core package tests including evals, Transport suite, and the MessagesExtensionTests LobbyReconciliationHandoffTests and GameSetupPlacementModelTests on iPhone 17. Cover three and four seats, deterministic diversity, host and guest, unchanged roster, saved sequence, legal placements, resignation, compact message and recipient projection. No live sends.
2. Revise only the disclosure and its assertion. Run the existing iPhone setup-help catalog and inspect expanded copy, sequence and Done. Initial attempt and at most two diagnosed retries per command. Use canonical generation only and verify simulator cleanup.
3. Update ui-flows and the preview record. Review the contracted diff and raw evidence, run doc freshness, diff check and the standard completion gate. Keep #55 open and link deferred field checks to #8.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| SNAKE-001 | mechanical | #62 | Seeded full shuffle and reverse, stable roster, first roll and resignations | Core tests and evals | report:uls-random-core1; report:uls-random-setup | pass | All 184 tests including match simulations and legacy order |
| SNAKE-002 | observable | #62 | Real Start, unchanged host, persisted order and correct viewer across receipt | Transport suite and focused simulator tests | report:uls-random-app1; report:uls-random-transport | pass | Local handoff only |
| SNAKE-003 | judgment | owner | Clear, brief snake order preview with unclipped diagram | Native setup-help route and inspection | report:random-help-2 | pass | Preview only |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:setup_final_auditor reviewed SNAKE-001 through SNAKE-003, scoped sources, ui-flows, five logs and expanded capture |
| behavioral | yes | pass | report:snake_behavior_check reviewed SNAKE-001 and SNAKE-002 across Core, transport, Start, recipient projection and raw logs |
| product-ux | yes | pass | report:snake_copy_review inspected the copy diff, ui-flows, catalog log, manifest and expanded screenshot |
<!-- fresh-review:end -->

## Living Record and Validation
Final status. The scoped contract passed again. The repository gate remains blocked by three unrelated plan metadata errors and four unowned iPad files listed in the audit log `/tmp/uls-random-gate2.log`. The token typography finding is resolved. Scoped tests, reviews, build, doc freshness and diff checks passed. No repository-wide signoff or device claim.

The shared token font correction passed the standard MessagesExtension simulator build and output/random-help-2. Both setup_final_auditor and snake_copy_review renewed their passing verdicts on the final source and screenshot. Both token values and pips remain legible above the two-line explanation and unobstructed player rows. The simulator was shut down again and the GUI was absent.

2026-12-25 amendment after the standard gate passed the selected contract but stopped during harness audit. DESIGN.md reserves the printed serif token for board numbers. The preview had redeclared that font outside the board helper. Share GameBoardScene.numberTokenFont at the existing 30pt size. Rerun only the same help capture, inspect the updated numbers and text, renew SNAKE-003 and constraint review, and verify the standard build separately. Recheck the gate after this source correction. The pre-existing grouped supply, player strip and setup chooser plan errors and four unowned iPad workbench files are unrelated and remain outside this slice.

The prior start path copied the host-first roster. The compact codec already stores every setup index. The UI reads the saved sequence. No architectural or protocol change planned.

The 16 focused setup tests pass, including all 6 and 24 possible opening sequences across 512 seeds per table size. Seven Transport tests passed. The iPhone 17 setup-help catalog passed in output/random-help-1. The three-player fixture illustrates the copy. Its two lines, both rounds and Done fit at the standard large size. The live start order is tested separately through the host and recipient models.

All 11 simulator tests passed in LobbyReconciliationHandoffTests and GameSetupPlacementModelTests. The host published locally with a test callback for both roster sizes. Each simulated recipient opened the corresponding compact message and saw the same state hash, player colors and correct active seat. No external game message was sent. Verified simulator shutdown and Simulator app absence.

The full Core suite passed 184 tests including the scripted match evaluations. The deferred two-device scenario is recorded in [#8](https://github.com/kunal-sharda/UnluckySevens/issues/8) for a future candidate. Updated ui-flows and the preview plan. Architecture, locked decisions, visual language, QA policy and historical docs retain their existing contracts. No historical cleanup deferred.
