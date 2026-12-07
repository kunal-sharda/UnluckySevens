# Final results layout repair

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: owner-approved corrections to three observed result-screen layout defects, preserving gameplay and final score semantics.

## Scope and Locked Proof
Fix recap truncation, wrapped New game, and final score/ocean overlap. Keep the board viewport/island dimensions unchanged by reducing only terminal extra ocean tail. Preserve current result data and actions. Existing native end-screen capture journey must pass its 6pt gap assertion; inspect screenshot for full recap and single-line action. Initial plus one diagnosed retry. Fresh constraint/UX review, doc/diff checks, completion gate, scoped commit/push, simulator cleanup. No connected-device or broad Dynamic Type acceptance claimed. #50 remains broader result acceptance owner, no closure from this capture.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| END-001 | mechanical | owner | Existing model/actions and island dimensions preserved | Source diff and native build | report:results-polish-source-and-build | pass | Model/actions and canonical viewport fit unchanged; width-limited island scale preserved |
| END-002 | observable | observed failed test | Result rail clears ocean by at least 6pt | Existing native end-screen journey | report:results-polish-final | pass | Native journey passes and image inspected |
| END-003 | judgment | owner | Full recap and single-line New game with readable scores | Native screenshot and fresh review | report:results-polish-final | pass | Native journey passes and image inspected |
| END-004 | observable | owner follow-up | Smaller quieter New game retains action and 44pt target across three terminal captures | Source diff, three native routes and image review | report:other-results-review-three-routes | pass | All three journeys and 44pt/gap/state assertions passed; images inspected |
| END-005 | observable | owner follow-up | Own final total/breakdown matches own hidden+public VP; opponents remain public; heading readable | Focused model suite, three native routes and visual review | report:score-model-and-neutral-native-evidence | blocked | Model15 pass and both neutral journeys pass; opponent native route blocked by expansion timeout after bounded retry |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | blocked | report:score-heading-partial-review |
| product-ux | yes | blocked | report:score-heading-partial-review |
| behavioral | yes | blocked | report:score-heading-partial-review |
<!-- fresh-review:end -->

## Living Record
DESIGN owns result composition. Product rules, protocol, architecture and flow semantics unaffected. No historical cleanup. Unrelated build-guide changes preserved. Existing harness audit blockers remain out of scope.

Initial build stopped before simulator capture: screenModel is a body-local binding, unavailable to the computed extension property. Correct reference to existing shellProjection.gameScreenModel. One bounded corrected run follows; no product scope expansion.

Final native journey passed in output/results-polish-final. PNG 0145027B-37DB-4831-A847-1BF0C6EDE583 inspected: full winning recap, one-line New game, score panel visibly separated from ocean; existing >=6pt gap assertion passes. Standard island scale remains width-limited with both tail heights; scene height/vertical center change but island dimensions do not. Source model/actions unchanged. No broad accessibility/device or publication acceptance asserted. Simulator shutdown verified and Simulator process absent.

Fresh independent constraint-auditor and product-UX review passed after inspecting scoped diff, renderer geometry, raw xcresult and PNG. No blocking findings. DESIGN updated; product-flow semantics, architecture, rules, protocol and QA owners intentionally unaffected. No historical cleanup.
Selected standard completion contract passes. Overall completion gate blocked by the same unrelated harness-audit errors: three active-plan profile/rationale/reviewer declarations and four unowned iPad workbench artifacts. Downstream broad checks not reached. Doc freshness/diff checks pass. Deliver as scoped-verified fix, not repo-wide completion.

## Smaller New game and remaining outcomes
Owner approves a smaller quieter New game and requests the other end states. Standard/direct button decoration; separate checkpointed capture-only review of opponent victory, agreed draw, host end. Preserve 44pt target and existing action. Lock three new native capture routes (one each), canonical state unchanged during viewing, >=6pt footer/ocean gap and intact result controls. DEBUG neutral fixtures use Core lifecycle reducer, no fabricated production rules. Initial plus one diagnosed retry. Fresh constraint/UX review of button only, docs/gate/commit/push/cleanup as above. Do not redesign newly observed outcome issues before critique.

Follow-up evidence: all three native journeys passed initial attempt in output/other-results-review, with unchanged canonical fingerprints, >=6pt ocean/footer gap and >=44pt New game target. Inspected opponent victory A36C0EEB…, draw EA6B6EBE…, host ended 263D9BD1…; smaller softly outlined button is intact on all three. Outcome review checkpoint findings: Your cards truncates to You… in all three (header priority squeezes narrow card groups); draw/host-end local tab reads7 while final ledger reads5, requiring inspection of private/visible VP presentation. No winner badge in neutral ledger, but active-turn yellow tab outline persists. These are deferred outcome critique, not a claim that these screens are accepted. No gameplay/publication/score semantics changed. Simulator verified Shutdown and app absent.

Fresh independent constraint and UX review passes END-004 button scope after all three raw results/images and source review. Capture-only issues remain for owner critique, with no outcome approval or ticket closure. DESIGN changed, flow semantics/rules/protocol/architecture/QA unaffected; no historical cleanup.
Follow-up selected completion contract passes; overall gate again stops at the same unrelated three plan-schema and four iPad-workbench errors. No downstream broad checks ran. Doc freshness/diff checks pass. Scoped button integration verified, other outcome design remains at critique checkpoint.

## Card heading and viewer-consistent final scores — 2026-12-07
Owner requests fixing heading and investigating score mismatch, with native screenshots before moving on. Standard/direct settled repair; pause after showing same three outcome states. Cause: corner tab adds own hidden VP via secrecy-safe GamePlayerDetailsModel.hiddenPoints; ledger copies public GameInfo victoryPoints only. Use same viewer-gated query for local final score and breakdown, leaving opponents public and canonical state untouched. Give card spread its intrinsic horizontal width so heading cannot be squeezed by recap priority.
Locked proof: one focused GameScreenModelBuilderTests suite covering neutral outcomes/own old+new hidden VP/opponent secrecy/observer and existing winner cases; same three native capture routes with local tab/ledger equality, 44pt/gap/state checks. Initial plus one diagnosed retry max. Fresh constraint/behavior/UX review, docs/gate/scoped commit/push/simulator cleanup. No new all-player reveal policy, core rules or protocol change. DESIGN/ui-flows own visible score presentation. Prior outcome findings remain historical; this slice supersedes truncation and local-score mismatch only.

Score/heading attempt1: model suite15/15 passed. Native opponent journey stopped at new score assertion because corner tabs are AX Other, not Button, in terminal screen. Failure hierarchy proves local alice value2 VP and ledger2; screenshot shows full heading/recap. Correct test lookup to existing type-agnostic turnElement helper. No product change. Use one diagnosed native retry for same3routes; retain failure as diagnostic only.
Native retry opponent route timed out in prepareExpandedScreenshot waiting for host canvas style=expanded (line7846), before new score assertions. Failure screenshot/hierarchy are valid rendered evidence but not a passing journey. Per circuit breaker no further opponent retries. Run the two not-yet-attempted neutral routes once as unaffected independent checks, same product/test binary source. Do not claim all3 final journeys pass. Retain opponent diagnostic screenshot for owner with qualification.

Final neutral evidence: both initial independent journeys pass in output/neutral-score-heading-review. Inspected draw EA5045B2… and host-end8D980E07…: full Your cards/recap, local tab7 equals final ledger7, footer gap and44pt control checks pass, inspection preserves canonical state. Model suite15/15 passes including old+new own hidden VP, opponent/observer privacy and winner breakdown. Opponent screenshot remains diagnostic (full heading,2/2 score); contracted successful opponent journey not achieved, END-005 blocked. No further native retries. Task simulator verified Shutdown and Simulator process absent.

Fresh reviewer inspected all raw model/neutral results and opponent diagnostic. No source/privacy/inspected-layout defect; full constraint/behavior/UX verdicts blocked solely by missing successful opponent native journey. DESIGN and ui-flows updated; architecture, core rules, protocol, QA intentionally unaffected. No historical cleanup. Deliver implemented fix with partial native validation, not complete.
Completion gate correctly stops at END-005 blocked status; no downstream checks reached. Doc-freshness/diff checks pass. Preserve and commit scoped implementation/evidence with this validation limit explicit.
