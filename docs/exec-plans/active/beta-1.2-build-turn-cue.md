# Beta 1.2 Build and End Turn
## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: owner requested a scoped UI and copy adjustment using existing components and Core queries. No new game behavior or release distribution.
- Scope: owner requested compact predictable Build and a local End Turn reminder. Avoid altering rules, turn submission, network or reminder delivery.
## Locked proof
GameScreenModelBuilderTests for raw capability and cue policy. One production Messages XCUITest route using end-turn-action on SE3 and 16 Pro at Large. Assert stable row and button targets, capture chooser and timed cue, exercise cancellation and confirmation. Inspect enabled and unavailable choices. Initial plus two diagnosed retries per journey. Independent product, behavior and constraint review, diff, doc freshness and standard gate. Use previous phone proof for unchanged screens only.
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| CUE-001 | observable | owner | Build stays compact and horizontal | Native frames and captures | report:cue-se-1-and-pro-1 | pass | Predictable geometry |
| CUE-002 | mechanical | owner | No other action or prolonged local turn, respect motion and confirmation | Unit tests and UI | report:wins-cue1-and-native | pass | No automatic action |
| CUE-003 | judgment | owner | Clear and readable | Independent screenshot review | report:results_review | pass | Legibility |
| CUE-004 | mechanical | owner | Message summary orders receipt then next prompt, bubble subcaption remains receipt | Copy and transport suites | report:wins-cue1 | pass | Public preview |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:results_review |
| behavioral | yes | pass | report:results_review |
| product-ux | yes | pass | report:results_review |
<!-- fresh-review:end -->

Owner supplied a conversation-list screenshot matching the previous receipt. Add the next public prompt first in MSMessage.summaryText, preserving in-bubble subcaption and prior receipt, neutral outcomes and context-only lobby messages. Include TranscriptBubbleCopyTests and TranscriptTransportSupportTests with constructed message fields. No send or platform-wide preview guarantee.

Owner revised order before implementation. Keep the action first, then the next player and prompt in summaryText. The example matches the existing receipt, but the OS conversation list source is not guaranteed by Apple's summaryText documentation.

All 53 scoped tests passed in output/wins-cue1.xcresult. The 19 model tests include all 64 capability masks. The 26 copy and eight transport tests include constructed MSMessage and layout assertions. No real conversation-list delivery claim.

The SE3 and 16 Pro Large native catalog passed in output/cue-se-1 and output/cue-pro-1 on the first attempt. Verified matching installed binaries in both runs and eight attachments. Before spending, reopening and after upgrading a city, Road, Settlement and City stayed aligned, the board stayed put, and the unavailable City read “Need 1 Ore”. The timed cue preserved button geometry and confirmation, and Keep Playing preserved state. The immediate trigger is policy-tested. Reduced motion is verified in source. Independent results_review passed all four constraints. Simulator cleanup verified.

No dedicated remote Nudge exists on either beta branch. Settings → Help → Game not updating? is manual recovery only. Apple documents [summaryText](https://developer.apple.com/documentation/messages/msmessage/summarytext) for collapsed transcript entries. The owner's chat-list image matches the receipt used for both subcaption and summary, so the OS source remains unconfirmed. No network sends or timer-based handoffs.
The initial gate rejected a missing plan rationale. Added the scoped validation rationale before retry.

The corrected standard completion gate passed the contract, harness audit, diff, doc freshness and Messages extension build.
