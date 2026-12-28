# Dev teaching and owned-card integration

## Purpose and Outcome
The newer [gameplay tips integration](gameplay-tips-integration.md) resumed the owner-requested verification. testDevPurchaseTeachingCadence passed in output/tips-live-2, including the third draw. The diagnostic record below remains historical.

Owner approves portrait-card/ready-label direction and first-purchase general guidance followed by one effect explanation per new type. Integrate approved Dev/Bank visuals, make multiple purchases fit, and keep VP free of ready/new labels. Issues #13/#14/#55 remain broader acceptance owners.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: settled owner-approved direction; persisted teaching cadence and canonical count presentation require integration proof.

## Plan of Work and Locked Proof
Promote the accepted Dev purchase/timing/owned/Bank preview. Persist only learned type IDs and a generic-intro-seen flag locally; no inventory/game identifiers. Respect global/category disabling; re-enabling a category replays its types, enable-all resets learning, global pause preserves progress. First shown purchase gets orientation/timing including VP exception, each new type gets its effect once. Repeated same-type purchases do not repeat. Derive ready/new/held counts from existing query models; VP has only hidden total. Freeze proof: AppPreferencesTests + GameDevCardPanelModelBuilderTests (multiple same/different types, new-only, held, VP, legal count-width bounds); one native sequence with first guide, two same-turn purchases/owned labels, later-type tip (max3 captures), existing canonical purchase/inspection and board invariance. At most one diagnosed retry; no broad accessibility matrix. Fresh constraint/behavior/product-UX review, doc/diff checks and one completion gate. Record pre-existing gate blockers rather than expand scope. Commit/push, simulator cleanup. Preserve unrelated build-guide files.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| DEV-I-001 | mechanical | owner #55 | Local first/general and per-type effect cadence respects preferences and persistence | Focused preference tests and accepted-purchase hookup review | file:MessagesExtension/Tests/AppPreferencesTests.swift; report:27-focused-tests-pass | pass | No remote/rules change |
| DEV-I-002 | mechanical | owner #14 | Multiple ready/new/held counts remain accurate; VP never shows ready/new | Model boundary tests and source review | file:MessagesExtension/Tests/GameDevCardPanelModelBuilderTests.swift; report:27-focused-tests-pass | pass | Canonical model owns counts |
| DEV-I-003 | observable | owner | Portrait cards, mixed counts and teaching fit without board change | Three native captures and invariant assertions | report:retry-stale-harness-step | blocked | Two inspected captures; clean journey and later-type capture still required |
| DEV-I-004 | mechanical | AGENTS | Docs, fresh review, cleanup and gate | Scoped checks | report:circuit-breaker | blocked | Gate and review cannot pass missing native proof |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | blocked | report:dev-integration-review-missing-native-proof |
| behavioral | yes | blocked | report:source-unit-pass-native-journey-incomplete |
| product-ux | yes | blocked | report:two-captures-fit-later-type-missing |
<!-- fresh-review:end -->

## Living Record
Prior previews and exact captures live in development-card-screen-review.md. Owner approved direction and asks that count extremes be considered proactively. Cadence worker owns preferences/tests; root owns UI/harness/count presentation. Production owner docs will record accepted behavior. No expansion gameplay or global accessibility acceptance claimed.

## Validation and Outcome
- Canonical generation passed. Focused `AppPreferencesTests` (17) and `GameDevCardPanelModelBuilderTests` (10) passed: 27/27, `output/dev-teaching-integration/model-tests.xcresult`. Count test enumerates every old/new split through the base deck's maximum14 Knights, both ready and held states, and verifies the rendered font width fits66pt at the approved minimum scale.
- Native three-capture sequence pending; fresh constraint/behavior/product-UX reviewer in flight. No broad accessibility or release claim.


### Diagnosed native correction
Attempt1 reached the second purchase; rendered row fits but XCTest failed locating the individual Knight. Raw AX tree shows the parent chooser identifier/label propagating to every card (all called Playable Dev Cards). Scope correction: explicit containment at the chooser and card accessibility applied to each concrete button/passive card rather than a transparent Group. This repairs individual card semantics, a demonstrated existing DEV-I-002/003 defect, without layout changes. Preserve unrelated edits in the spread file. One allowed rerun with unchanged three-state contract; initial bundle is diagnostic only.

The retry build had already planned the UI-test target when a stale Hand-toggle harness step was removed. Object timestamp must be checked against source before accepting the result. If the stale binary executes, treat its result as diagnostic and stop at the two-attempt circuit breaker rather than launch an unbudgeted third run. The corrected source uses the still-available public deck directly from the owned spread, which resets the local route canonically.

### Retry outcome and remaining work
Retry2 captured first Knight guidance and the owned row after two purchases. Knight exposes `1 ready · 2 new`, VP exposes `2 hidden VP` with empty status, the second Knight does not reopen teaching, revisions advance9→10→11, inspection does not publish and the board frame stays equal. Inspected captures in `output/dev-teaching-integration/native-final/failures/testDevPurchaseTeachingCadence/attachments`: `A2E35B1A-9D75-4BE9-A16B-D2C36484D9AD.png` first guide and `E6D25B76-9F0A-4F21-9833-EC43FC3DD48A.png` owned. Both visually fit without overlap; first guide uses more space for the one-time orientation. These are diagnostic observations, not a clean passing journey.

The compiled harness still requested the retired Hand toggle and stopped at4155/4165 respectively across the two runs. Source now uses the public deck directly, but that harness correction is not yet compiled/verified. Third later-type effect capture is missing. Circuit breaker reached: no further native attempts in this slice. Implementation is not fully verified and no completion claim is allowed. Unit/preference evidence remains27/27 passed; a future explicitly resumed validation slice needs a fresh canonical build and the corrected one-journey proof.

Doc freshness: DESIGN and ui-flows updated; current review and integration plans updated. Architecture, decisions, PRODUCT, README and QA intentionally unchanged (no rules/protocol, setup, or harness command-contract change). Historical previews retained with a supersession note. Simulator cleanup, gate and commit recorded below.

Fresh reviewer `dev_integration_review` inspected source, tests, raw27-pass log, diagnostic AX tree and both retry captures. No production defect found; final auditor/behavior/UX verdicts blocked on missing clean native proof. Simulator DECD82B7 shut down and Simulator process absent.

Final checks: `make doc-freshness` and `git diff --check` pass. `make completion-gate PLAN=docs/exec-plans/active/dev-card-teaching-integration.md` correctly stops at DEV-I-003 blocked; downstream repository gates were not reached. Issues13/14/55 updated with approved integration and the explicit native-proof gap, remain open. Preserve unfinished validation in the work-branch commit; do not call this complete.

## Separate owner-requested capture — 2026-12-06
User asks to see two different purchased types together. This is a new screenshot-only objective, not a resumed cadence-validation attempt. Add DEBUG fixture with one new Knight and one new Monopoly alongside older cards, use production rendering, capture one owned spread and assert both `1 ready · 1 new`, passive VP, no mutation and unchanged board frame. Standard/direct existing plan retained. Frozen proof: one native capture journey with at most one diagnosed retry. No production UI changes or closure of blocked DEV-I-003/004. Record screenshot and clean simulator; doc/diff checks. Existing owner behavior docs unchanged.

Mixed-type capture passed on first attempt: `output/two-different-new-devs/results/testTwoDifferentNewDevCardsCapture.xcresult`. Inspected native attachment `5B433363-C629-431A-BC21-20DD12249CA5.png` in that output's attachments/testTwoDifferentNewDevCardsCapture directory. Both Knight and Monopoly show `1 ready · 1 new`, VP has no timing status, frame and no-mutation assertions pass. No literal overlap, but adjacent full status strings are visually tight; shown to owner without unsolicited layout change. This fixture-based visual evidence does not close the earlier purchase-cadence journey gap. Owner docs intentionally unaffected because no product behavior/layout changed; active plan updated. No historical cleanup. Doc/diff checks and simulator cleanup follow.

## Owner-directed spacing refinement — 2026-12-06
User requests evenly wider card spacing toward board edges and tighter grouping between ready/new counts. Standard/direct settled mechanical refinement: increase equal card gaps4→8pt (five66pt slots span362pt, centered), use thin spaces around the middle dot only in visual text, preserve spoken status, card sizes, names, vertical layout and board geometry. Frozen proof: existing mixed-new-card native capture/assertions, one attempt plus one diagnosed retry maximum, inspect label separation and board edge relationship. Fresh scoped constraint/UX review, doc/diff checks and selected completion gate; existing cadence proof gap remains blocked and is not retried here. Preserve unrelated edits in the same spread file.

Spacing capture passed first attempt in `output/dev-card-wider-spacing/results/testTwoDifferentNewDevCardsCapture.xcresult`; inspected `620167E4-1699-45FF-9B34-49FA29E79E71.png` under attachments/testTwoDifferentNewDevCardsCapture. Five cards align evenly toward board edges; thin-spaced status groups separate clearly with no clipping. Native assertions verify mixed counts, passive VP, no mutation and invariant board frame. Fresh dev_integration_review constraint/UX verdict passes this spacing-only slice (standard-phone scope); prior integration cadence verdict remains blocked. Layout scan returns no findings, doc-freshness/diff checks pass. DESIGN updated for spacing language; product behavior/architecture/QA docs intentionally unchanged; no historical cleanup. Task simulator shut down and Simulator process absent. Selected completion gate remains subject to existing DEV-I-003 blocker.
