# Rolling replay [#67](https://github.com/kunal-sharda/UnluckySevens/issues/67)

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: Owner requested bounded detailed replay on beta-1.3 with legacy recovery. No visual changes.

## Locked proof
Core and Transport Swift suites, focused Messages CatchUpHistoryTests and TranscriptTransportSupportTests after generation, build and selected gate. Initial plus one diagnosed retry per command. Check action argument coverage, multi-turn recovery, pruning and malformed/missing details, legacy equality/hash, raw and compact round trips, old decoder shape, encoded size against 64 KiB and viewer-safe projections. Review architecture, behavior, constraints. No live delivery, release or device claims. Preserve unrelated workbench files by using an isolated checkout for the gate if needed.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| RR-001 | mechanical | #67 | Replay exact actions including trades, discards, devs and builds within rolling window | Core tests | report:core | pass | Bounded verified replay |
| RR-002 | mechanical | decisions 7 and 9 | Compatible metadata and bounded payload | Transport tests and source | report:wire | pass | No canonical change |
| RR-003 | mechanical | ui-flows | Recover from latest update, only viewer receipts and public actions | Messages tests | report:ledger | pass | No UI edits |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:audit |
| behavioral | yes | pass | report:behavior |
| architecture | yes | pass | report:architecture |
<!-- fresh-review:end -->

## Evidence and limits
New turn logs opt in with their first audited action, including games that have not moved beyond setup. Existing turn logs without metadata keep bounded legacy reconstruction. See [architecture](../../../ARCHITECTURE.md) for the wire contract. Unavailable anchors, lifecycle gaps, unrepresentable actions and rounds exceeding the 64-revision window can still yield incomplete history. The reported live game was unavailable.

Architecture review identified a legal but unfulfillable trade request above 255 cards that could disable subsequent detail. Keep an empty marker for that row and verify replay resumes from a later anchor. A reduced transport budget exercises stripping and rejection. The Transport suite passed all 11 tests, including 240 audit rows with 64 synthetic maximum-width arguments (1,662 bytes without and 3,555 bytes with detail in this run). The legacy reader consumes only four fields. Fresh architecture review passed after inspecting the correction, transport evidence and viewer projection.

The iPhone 17 test writes the local end turn, reopens the ledger and delivers only the final compressed update after two rolls, an offer, a counter and two turn endings. It compares every frame and receipt against sequential delivery and verifies that frame JSON omits the offer hash and private arguments. This is in-process simulator proof. Leave #67 open for actual group delivery and mixed-version play.

Final source passed 197 Core tests in release configuration including the oversized request regression and scripted matches. All 13 focused Messages tests passed on iPhone 17 after regeneration. Simulator shutdown and app closure verified. Behavioral review passed after examining ledger recovery, public frames, failure paths and test evidence. Diff and doc freshness passed. Architecture and ui-flows changed. No decisions, QA process, design language or historical documents changed.

Fresh constraint audit passed RR-001 through RR-003 after reviewing all three final logs and the full diff. The earlier debug Core suite also passed 196 tests before adding the oversized request regression.

The standard completion gate passed for 9848ba3 in a clean local clone with prior output evidence linked. The original workbench was untouched. #67 records implementation, scoped validation and pending field checks.
