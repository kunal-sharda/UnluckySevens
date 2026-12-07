# Persistent hand during board development-card actions

## Purpose
Owner requests the hand visible above the accepted Knight/Road Building footer, then moves the atlas review forward. This plan extracts the settled integration contract frozen in development-card-screen-review.md; lifecycle screenshots remain a separate capture-only checkpoint there.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: small settled UI visibility change preserving the existing card spread and board draft handlers.

## Locked Scope and Proof
Show the existing resource hand above both fixed action panels during Knight/Road Building drafts; keep it noninteractive while selecting board targets. No new hand design, board resizing, game-rule change or publication behavior. Reuse two native board-card journeys with visible-hand/8pt-clearance assertions plus existing cancellation, Undo/Play and board-frame checks; three captures, initial plus one diagnosed correction maximum. Inspect captures, fresh constraint/behavior/UX review, doc freshness and selected completion gate. Capture-only lifecycle navigation in the same runner is independently scoped in the screen-review plan. Preserve unrelated build-guide edits. Commit/push only scoped changes and shut down task simulator.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| HAND-001 | mechanical | owner | Existing hand rendered during both board-card drafts with hand actions blocked; handlers unchanged | Source diff and native build | file:MessagesExtension/Sources/Features/Game/GameShellView.swift | pass | Source review and canonical native build passed |
| HAND-002 | observable | owner | Hand above both panels with clearance, state preserved on cancel, road Undo/Play and geometry preserved | Two native journeys | report:dev-hand-final-two-native-journeys | pass | Both final journeys passed |
| HAND-003 | judgment | owner and DESIGN | Same tabletop composition with readable hand and clear separated footer | Three inspected captures and fresh UX review | report:three-inspected-final-captures | pass | Fresh UX review passed |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:hand-integration-review |
| behavioral | yes | pass | report:hand-integration-review |
| product-ux | yes | pass | report:hand-integration-review |
<!-- fresh-review:end -->

## Living Record
DESIGN and ui-flows own persistent-hand visibility/interaction. Architecture, protocol, rules and QA owner docs remain unaffected. No historical cleanup. Canonical screenshot runner uses scripts/gen.sh before native build; no Xcode GUI, simultaneous builds or manual simulator driving.

Diagnosed retry: initial Knight journey failed clearance (hand maxY793.5, Cancel minY792). Failure screenshot shows lower card edges occluded by panel, confirming a layout defect rather than a lookup issue. Retain original board/panel dimensions; add 24pt to the hand's existing bottom reservation during board-card drafts, giving clearance above the panel. Raw diagnostic xcresult and simulator still are in `output/dev-hand-and-exit-review/failures/testCaptureKnightBoardChoice`; they are not final evidence. Run the same catalog in `output/dev-hand-and-exit-review-final`, the single allowed correction round. Lifecycle journey was not reached and is still its initial attempt.

Final scoped proof: both final native journeys passed in output/dev-hand-and-exit-review-final; all three captures inspected. Hand clears panel, cancellation preserves canonical state, road Undo/Play states and board geometry remain correct. Fresh hand_integration_review independently opened source, both raw result trees/summaries and all three PNGs; constraint, behavioral and product-UX verdicts pass, no findings. Failed initial capture excluded. No broader pre-roll/device/accessibility matrix or publication test was run; these are not release claims. Completion gate and cleanup recorded below.
Selected standard completion contract passed. Overall completion gate stopped at existing unrelated harness-audit failures: three other active-plan profile/rationale/auditor-schema errors and four unowned iPad workbench files (stamp-originals.zip, tree-and-road.png, tree-and-road.pdf, stamps-and-drawing-ideas.zip). No downstream broad build/tests or unrelated cleanup attempted. Deliver as scoped-verified integration, not repository-wide completion. Doc freshness/diff checks pass; task simulator shut down and Simulator process absent before delivery.
