# Manual Nudge in Messages
## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: owner requested the waiting-screen action and [#40](https://github.com/kunal-sharda/UnluckySevens/issues/40) specifies an editable manual draft separate from recovery. Preserve active turn controls and all game and transport state.
## Locked proof
Use the waiting context suite for public next action, sender and cooldown boundaries. On the existing waiting-on-alice fixture run one unsent composer XCUITest on iPhone 16 Pro at Large. Verify header placement, preserved board, draft text, editable cancellation and no publication. No sends. Inspect header and composer captures. Initial run plus up to two diagnosed corrections per failing journey. Fresh behavior, UX and constraint review, doc freshness, diff and standard gate. No push service or guaranteed mention. Use [insertText](https://developer.apple.com/documentation/messages/msconversation/inserttext%28_%3Acompletionhandler%3A%29) for user-controlled editing and sending.
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| NUD-001 | mechanical | #40 | Public next actor only and local cooldown | Unit tests and code review | report:wins-nudge1 | pass | No private state |
| NUD-002 | observable | owner | Editable group draft without sending or publishing state | Native draft and review | report:nudge-pro-2 | pass | User retains control |
| NUD-003 | judgment | owner | Legible waiting action with stable geometry | Capture and UX review | report:results_review | pass | Clear hierarchy |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:results_review |
| behavioral | yes | pass | report:results_review |
| product-ux | yes | pass | report:results_review |
<!-- fresh-review:end -->

All six waiting-context tests passed. The first native run confirmed placement and exact draft insertion. The runner then attempted bulk synthetic deletes at the field center and failed its removal check. The failure capture shows the draft still in the field with the keyboard visible. Retry with a trailing cursor and the keyboard's actual delete key, scoped to the exact fixture text. Assert the composer is empty and reopen to verify cooldown and game evidence.

The corrected native run passed at Large on the iPhone 16 Pro simulator. Built and installed hashes match (0a1a5a80). Confirmed balanced 44pt target alongside the waiting title, exact editable roll reminder, cleared composer, cooldown after reopening and unchanged game evidence. Reopen capture shows the compact host while expanding. The simulator conversation was one-to-one. No send, group delivery or alert claim. Independent results_review passed NUD-001 through NUD-003. Both simulators shut down.

Standard gate passed contract, harness audit, diff, doc freshness and extension build. Updated DESIGN, UI flows and QA. No protocol or rule changes.
