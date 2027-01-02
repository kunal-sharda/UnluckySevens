# Recap recovery after skipped messages

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: Restore verified recaps through the existing Core query. The report does not identify the exact skipped events.

## Locked proof
Reproduce skipped bank trade, steal and repeated roads with reducer tests. Require exact delivered snapshot equality, bounded work and refusal on mismatch. Preserve the existing missing summary, viewer isolation, validation and wire format. Run Core package tests, make build, source review of ledger and frame projection, fresh behavioral and constraint review, diff, doc freshness and selected gate. Initial and one diagnosed retry per failure. No UI or transport edits.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| CR-001 | mechanical | User and ui-flows | Recover verified skipped actions and reject mismatches | Core tests | report:core | pass | Three red cases now green, mismatch rejected |
| CR-002 | mechanical | ARCHITECTURE | Bounded local query, unchanged privacy and protocol | Diff and build | report:scope | pass | Projection unchanged, make build passed |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:audit |
| behavioral | yes | pass | report:behavior |
<!-- fresh-review:end -->

## Findings
The owner saw the fallback across different turns. The exact live audit sequence is unknown. Before the fix all three skipped-action assertions returned nil. The old query rejected every skipped steal or maritime trade and could not order two added roads. Core now checks legal candidate actions against the recorded audit, predecessor chain and entire final snapshot with a shared 128-attempt budget and the existing 64-revision limit. Unsupported actions, exhausted searches and absent anchors still use the missing summary. TranscriptGameLedger continues to select the local viewer and GameCatchUpHistory projects only public pieces and that viewer’s roll receipts. No change to stored data, UI, protocol, validation or rules. The extension build passed.

All 193 Core tests and five focused checks passed, including mismatched starting state rejection. Fresh constraint and behavioral reviews passed after inspecting the diff, ledger, projection and test/build logs. Diff and doc freshness passed. Existing architecture, product, decision and QA contracts remain unchanged.

The main checkout audit flagged four unrelated iPad workbench files. The standard completion gate passed on a clean local clone of 3e3ba03 with the original output directory linked for prior evidence. No live device or Messages delivery reproduction.
