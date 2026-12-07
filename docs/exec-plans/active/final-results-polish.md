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
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:hand-integration-review-results-polish |
| product-ux | yes | pass | report:hand-integration-review-results-polish |
<!-- fresh-review:end -->

## Living Record
DESIGN owns result composition. Product rules, protocol, architecture and flow semantics unaffected. No historical cleanup. Unrelated build-guide changes preserved. Existing harness audit blockers remain out of scope.

Initial build stopped before simulator capture: screenModel is a body-local binding, unavailable to the computed extension property. Correct reference to existing shellProjection.gameScreenModel. One bounded corrected run follows; no product scope expansion.

Final native journey passed in output/results-polish-final. PNG 0145027B-37DB-4831-A847-1BF0C6EDE583 inspected: full winning recap, one-line New game, score panel visibly separated from ocean; existing >=6pt gap assertion passes. Standard island scale remains width-limited with both tail heights; scene height/vertical center change but island dimensions do not. Source model/actions unchanged. No broad accessibility/device or publication acceptance asserted. Simulator shutdown verified and Simulator process absent.

Fresh independent constraint-auditor and product-UX review passed after inspecting scoped diff, renderer geometry, raw xcresult and PNG. No blocking findings. DESIGN updated; product-flow semantics, architecture, rules, protocol and QA owners intentionally unaffected. No historical cleanup.
Selected standard completion contract passes. Overall completion gate blocked by the same unrelated harness-audit errors: three active-plan profile/rationale/reviewer declarations and four unowned iPad workbench artifacts. Downstream broad checks not reached. Doc freshness/diff checks pass. Deliver as scoped-verified fix, not repo-wide completion.
