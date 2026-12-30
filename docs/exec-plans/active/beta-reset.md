# Beta 1.2 compatibility reset and compact roll check

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: Owner explicitly discards earlier beta games, messages and history, retains settings and asks for current compact roll proof. No distribution or release sign-off.

## Plan and exact checks
1. Record compact roll with the production turn-needs-roll-only fixture on isolated iPhone 17 Large. Inspect video and settled state. If compact clips the roll, document the defect before adjusting expansion, then repeat on the same route. Two diagnosed corrections maximum per failed route.
2. Reject old envelope versions and hosts, discard earlier ledger schemas, delete migration logic, unused UI and dead rolling branch. Preserve canonical rules and current raw/compact payloads.
3. Run Transport Swift tests, MessagesExtensionTests on isolated iPhone, simulator build, new compact roll route and testDrawerRelaunchStartsFreshLobbyWithoutDiscardingSavedGames (the older recovery route unconditionally skips). Inspect captures, diff, doc freshness, independent reviews and completion gate.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| C-001 | mechanical | owner reset | Reject earlier envelopes, old hosts and old saves while current messages and recovery work | Transport and extension tests | report:Final verification below | pass | No protocol migration |
| C-002 | mechanical | owner cleanup | Delete unused components and obsolete migration branches, retain active UI and settings | Source review and build | report:Final verification below | pass | Preserve current functionality |
| C-003 | observable | owner roll question | Inspect real roll animation and recovery on device simulator | Native journey recordings | report:Final verification below | pass | No beta distribution |
<!-- verification-contract:end -->

<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:Final verification below |
| architecture | yes | pass | report:Final verification below |
| behavioral | yes | pass | report:Final verification below |
| product-ux | yes | pass | report:Final verification below |
<!-- fresh-review:end -->

## Progress
Isolated from concurrent Build Costs edits. The idle SwiftUI pair never animates. The active roll uses the SceneKit overlay. Only Inspect Board requests expansion in the initial source.

### Compatibility implementation
Envelope v2 rejects all other versions before decoding the body. The HTTPS message route is restricted to the current host and path. Both raw and compact state encodings can still be produced by this build. Schema 6 retains the existing index so that bootstrap prunes old records and active pointers. No build-to-build migrations. The tutorial switch itself records consent without an extra marker. Retired seven uncalled components, removed the unused chip and preview wrappers, retained active shared helpers, and simplified the idle dice pair.

Transport suite passed 8 tests. Generic simulator build passed. Initial test compilation exposed one stale ledger argument in StatePublicationHandoffTests, removed before the full test run. Architecture and behavior review of the code, new files, tests, transport log and simulator build passed after verifying that correction.

### Reproduced compact roll defect
Before cleanup, roll1 recorded the roll-only fixture staying in the compact drawer. The bowl shrank and the settled 3 + 2 prompt lacked the continue instruction even though playback finished. The shell only requested expansion from Inspect Board. Checked Apple [requestPresentationStyle](https://developer.apple.com/documentation/messages/msmessagesappviewcontroller/requestpresentationstyle(_:)) and [didTransition](https://developer.apple.com/documentation/messages/msmessagesappviewcontroller/didtransition(to:)). Use the existing committed host measurement. No framework workaround. Expand on one compact Roll tap and consume only for the same live state. If no transition, clear the pending tap without publishing. Require compact entry, expanded result, visible correct total and continuation, one roll and post-roll state on the second recording. Retain current animation and expanded path.

### Nested save format
Inspection of the ledger's CanonicalStateConvergenceContextV1 uncovered fallback decoding of missing trade claims, accepted hash and lineage. Current observe writes all three. Remove partial-record reconstruction, preserve valid current records and all preference rules. Before changing it, add the CoreGame non-eval suite with explicit round-trip and missing-field tests to C-001 and rerun extension tests on the final tree.

### Playback corrections
Roll2 passed native assertions including expanded, 3 + 2 and revision 9. Inspecting frames at 200 ms revealed motion in the resizing panel for the first 400 ms. The settled capture also showed a 4 adjacent to 3. setTopFace can repeat values. On the final focused roll recording, hold the pre-roll pose for 500 ms of stable expanded layout before starting. Keep expanded entry immediate. Use rigid orientations of the original die and add a six-orientation opposite-face and unique-face test to the already contracted extension suite. Do not change the rolled result or duration. Run this route alone on attempt 3.
Behavioral review caught a potential context change during the yield between preview and send. Recheck the original state hash before publishing and discard stale previews.

## Final verification
- On iPhone 17 iOS 26.5 the extension suite passed 528 tests, including prior-envelope rejection followed by opening the current lobby, discarding incompatible records, six valid die orientations, preference persistence and the one-shot completion gate. All 175 non-eval Core tests and 8 Transport tests passed. Generic simulator build passed. Neither game rules nor random number generation changed.
- Roll2 drawer relaunch passed. Inspected the compact entrance, fresh expanded lobby and Player Record attachments. The saved identities remained the same. This route preceded only dice-specific corrections and exercised the current ledger.
- Independent architecture and behavior review checked the final decoder changes, code and tests and both package logs, and confirmed the state-hash check before publication after correction. No blockers.
- Local evidence under output/beta-reset is optional. Reproduce using the test groups and QA catalogs above. The fixture publishes to an isolated test context. No live game was sent.
- Roll3 passed the compact entry, expanded result, 3 + 2 and revision 8 to 9 assertions. Native captures and the 200 ms filmstrip show expansion with the idle dice, followed by the toss, the correct total and the visible continue prompt. As in the existing toss, dice briefly overlap in projection during motion. Final recording trimmed at original speed. Removed the isolated simulator and verified cleanup.
- Fresh constraint-auditor and product UX review passed C-001 through C-003 after inspecting the final code, unit and simulator logs, motion filmstrip, settled roll and relaunch captures. No findings blocking the scoped work.
- Diff, doc freshness and the scoped standard verification contract passed. The global completion gate stopped at the existing harness audit on three unrelated plan metadata errors and four unowned iPad workbench files, before the profile build. Simulator build and native test lanes ran independently.
