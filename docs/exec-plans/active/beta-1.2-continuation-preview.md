# Messages continuation preview [#17](https://github.com/kunal-sharda/UnluckySevens/issues/17)

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Approval gate: owner endorsed the round 1 hierarchy. Production implementation and its proof remain outstanding.

## Scope and locked proof
Use a disposable DEBUG simulator harness from 5f8f53b, an isolated test conversation, UX Lab states and production board renderer. Compare three examples of a public caption and supporting subcaption for turn handoff, ordinary roll and seven. Sample names and copy are illustrative. No real recipients, private data, protocol, tutorial or #18 changes. Inspect the native Messages screenshots for hierarchy, clipping and readability. One focused XCUITest route, initial plus two diagnosed retries, at most two visual rounds. Run doc freshness, diff check and verify simulator cleanup. No delivery, rules coverage or device acceptance claim.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| CB-001 | mechanical | #17 | No shipping changes or private payloads | inspect diff and fixture inputs | report:isolated-debug-fixtures | pass | Simulator only |
| CB-002 | observable | user | Show three conversation examples | inspect host stills | report:round-1-drafts | pass | Local appearance only |
| CB-003 | judgment | user | Approve continuation hierarchy | owner feedback | report:round-1-owner-feedback | pass | Direction only |
<!-- verification-contract:end -->

<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | report:pending |
<!-- fresh-review:end -->

## Living record
Current layout sets caption and summaryText only. Preview a visible subcaption to retain the receipt.

### Round 1
- The disposable iPhone 17 simulator used a synthetic Messages thread. DEBUG UX Lab invoked TranscriptBubbleImageRenderer with the public board visual for each selected fixture. Separate sample captions and subcaptions use MSMessageTemplateLayout, without a real game payload. No change to shared session handling or production messaging.
- Attempt 1 reached the board. The launch fixture hid the trigger, confirmed by the restoreChrome accessibility element. Attempt 2 restored controls, passed XCUITest and captured the seven. The simulator displayed only the last example in the composer. This establishes local draft appearance only. Attempt 3 isolates the two other examples using one draft per fixture with MSConversation.insert.
- Waiting-on-discard fixture, “Theo must discard” above “Dorothy rolled 4 + 3 = 7”. Native caption and subcaption are both readable. A simulated sender preview cannot establish received transcript size, long-name wrapping, or VoiceOver order.
- Turn-needs-roll fixture, “Anna rolls next” above “Kunal ended the turn”. Both fit on individual lines. The host owns the typography, board frame, dismiss affordance and sender app badge.
- Turn-after-roll fixture, “Anna continues” above “Anna rolled 3 + 5 = 8”. Both fit. Attempt 3 passed testTranscriptPreview17 and testTranscriptRoll17 with matching installed/build hashes. Inspected all three draft captures. The temporary simulator was shut down and removed, with Simulator closed. A separate integration simulator was untouched.
- Doc freshness and scoped diff checks passed. Only this plan changes. No change to product, design, architecture, decisions, QA or historical contracts.

### Round 1 owner feedback
The owner liked the #17 direction. Lead with the next player and action, keep the prior event in the subcaption and retain the board artwork. Use historical event text for collapsed summaries to avoid stale instructions. Exact copy and received appearance remain unverified. The separate manual Nudge proposal is tracked in [#40](https://github.com/kunal-sharda/UnluckySevens/issues/40).
