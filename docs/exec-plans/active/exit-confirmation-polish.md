# Exit confirmation polish

## Execution Settings
Shorten draw copy and make Resign and End Game Anyway visibly bounded buttons, then capture the existing final-results screen for the next atlas critique.
- Validation profile: `lightweight`
- Delivery posture: `direct`
- Rationale: narrow copy and button decoration only, with unchanged actions, layout routing and game semantics.

## Locked Proof
Run existing testCaptureGameExitChoices (three confirmations, cancel/state invariance) and existing testOpenMessagesExtensionAndCaptureEndScreenCandidate (next-group capture only) through canonical screenshot runner. Inspect native images. Initial plus one diagnosed retry maximum. No publication or new result variants. Run diff/doc-freshness and completion gate, commit/push scoped files, shut down simulator. Preserve unrelated build-guide edits. #15 remains lifecycle acceptance owner; final result review relates to #50, no ticket closure from screenshots.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| EXIT-001 | mechanical | owner | Short draw copy, both destructive actions bounded, handlers unchanged | Source diff and native build | file:MessagesExtension/Sources/Components/GameLifecycleActionsView.swift | pass | Native build and source diff verified |
| EXIT-002 | observable | owner | Cancel preserves state | Two native journeys | report:exit-polish-results-confirmations | pass | Native confirmation journey passed and all three images inspected |
| EXIT-003 | judgment | owner | Clear button surfaces with readable labels | Native image inspection | report:exit-polish-results-confirmations | pass | Native confirmation journey passed and all three images inspected |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | no | not-applicable | Lightweight scoped decoration and copy |
<!-- fresh-review:end -->

## Living Record
DESIGN and ui-flows own confirmation presentation/copy. Architecture, rules, protocol and QA unaffected. No historical cleanup.

## Validation and Outcome
Confirmation journey passed on initial run. All three native PNGs inspected: shortened draw copy, bounded red Resign/End Game Anyway, intact labels and unchanged cancellation fingerprint. Changes are presentation only, including matching DEBUG preview. No publication or connected-device test.

Separate next-group check: existing final-results journey reached the real screen but failed its 6pt board/footer gap assertion (measured -7.08pt). Retained native still at output/exit-polish-results/failures/testOpenMessagesExtensionAndCaptureEndScreenCandidate/simulator.png. Image also shows truncated victory explanation and wrapped New game label. These are existing result-layout critique findings, not caused by confirmation changes. No retry or result redesign authorized in this slice. Show this honest failed-check capture for the next discussion; do not claim result-screen validation passes.

Selected lightweight completion contract passes after correcting plan schema (section name and optional-review verdict). Overall completion gate stops at pre-existing unrelated harness-audit failures: three active-plan profile/rationale/auditor errors and four unowned iPad workbench files. No broader checks reached. Doc freshness and diff checks pass. DESIGN/ui-flows updated, architecture/rules/protocol/QA intentionally unaffected, no historical cleanup. Task simulator verified Shutdown and Simulator process absent. Deliver scoped confirmation verification and clearly failed next-screen spacing check, not repository-wide completion.
