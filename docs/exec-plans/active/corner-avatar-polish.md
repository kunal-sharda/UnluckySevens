# Corner avatar spacing and fill

## Purpose and Outcome
Owner requests the same subtle inward spacing for corner avatars and a cream placeholder interior so the white player-color edge remains distinguishable.

## Execution Settings
- Validation profile: `lightweight`
- Delivery posture: `direct`
- Rationale: two settled presentation adjustments to existing components; no behavior or rules changes.

## Plan of Work and Locked Proof
Add 4pt leading inset to left-corner avatars, matching the prior right-score nudge. Reuse the cream surface token for initials avatars and preserve player-color rings. Run the existing six-seat score-badge harness once, inspect its capture, then doc/diff checks and completion gate. One diagnosed correction maximum. Shut down the task simulator. Preserve unrelated build-guide edits.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| AV-001 | observable | owner | Small avatar inset and cream interior with intact player-color ring and readable score/name | Six-seat native harness and capture inspection | report:six-seat-corrected-pass | pass | Native check passed; capture inspected with distinct ivory ring and intact text/targets |
| AV-002 | mechanical | AGENTS | Docs, diff, cleanup and gate recorded | Scoped checks | report:doc-diff-clean; report:simulator-cleanup; report:gate-blocked | blocked | Existing unrelated repository harness errors prevent overall completion |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | no | not-applicable | Lightweight spacing/color adjustment |
| product-ux | no | not-applicable | Owner direction settled; direct capture inspection |
<!-- fresh-review:end -->

## Validation and Outcome
Initial six-seat harness passes; inspected capture shows the light cream surface too close to the existing ivory player ring. One diagnosed correction uses the existing deeper cream `surfaceRaised` token; rerun the same route only. Prior integration evidence is unchanged; this follow-up does not claim image-upload support or multiplayer delivery.

Corrected native route passes; inspected `output/corner-avatar-polish-corrected/attachments/testWoodCornerTabsScoreBadgeSix/50F1BEE9-0FA3-4270-B94D-A96D299B83C9.png`. Cream interior and ivory rim are distinct, with inset avatars and intact score circles. DESIGN updated; behavior, architecture and historical docs intentionally unaffected. Task simulator shut down and Simulator closed. No new unit tests or broad integration rerun for these presentation-only changes.

Diff and doc-freshness checks pass. Completion gate accepts this lightweight contract, then fails on the same three pre-existing plan-schema errors and four unowned iPad workbench files documented in approved-table-ui-integration.md. No new blocker; unrelated files preserved. Scoped visual change is verified, repository-wide completion remains blocked.
