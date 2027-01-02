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
| NUD-001 | mechanical | #40 | Public next actor only and local cooldown | Unit tests and code review | report:hotfix10-3 | pass | No private state |
| NUD-002 | observable | owner | Editable group draft without sending or publishing state | Native draft and review | report:final10nudge-pro-1 | pass | User retains control |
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

## Reliability and local hotfix preflight
Standard, direct. Lock NUD-001 to NUD-003 to this follow-up. Invalidate an in-flight request on host/context changes, prevent a late callback from dismissing another game or clearing a newer attempt, recover on failure or timeout without sending or automatically retrying, and retain the cooldown on confirmed insertion. Include a fresh waiting-on-alice native draft/delete/reopen smoke on the 16 Pro, no sends. Run GamePhysicalNotPrimaryPlayerContextTests, GameShellLayoutMetricsTests, MessagesHostLayoutStoreTests, TranscriptBubbleCopyTests, TranscriptBubbleImageRendererTests, TranscriptTradeSnapshotRendererTests, TranscriptTransportSupportTests, StatePublicationHandoffTests, GameScreenModelBuilderTests and ReliabilityReportTests. Use existing unchanged table-size and chooser evidence. Fresh behavioral, UX and constraint review, standard gate. Initial plus two diagnosed retries per failed journey. No protocol, rule or identity changes.

Assess local diagnostic readiness only. After committing the validated source, attempt Release archive and local App Store export with build 10 and commit-specific diagnostics tag. Inspect nested signatures, app/extension metadata, provisioning, diagnostics identity, privacy manifests, privacy link and DEBUG exclusion. Use the prior diagnostic contract in beta-1.2-testflight.md. No upload, distribution, new signing assets or milestone release. Live build uniqueness and Apple metadata require confirmation before upload.

Each draft has a single request ID and a ten-second deadline. Leaving the host, switching the conversation or changing the selected game context invalidates the request. Delayed callbacks cannot dismiss another screen. Review identified that persisting a late success depended on the original driver surviving. The final main-actor confirmation closure retains the defaults separately and resolves the intermediate Sendable warning. The ten focused suites passed 108/108 in hotfix10-3, covering timeout, failure recovery, duplicate and stale completions and cooldown. The first 16 Pro draft journey passed in hot10nudge-pro-1 before the final closure change. Repeat on final source for acceptance.

The final 16 Pro run passed at Large in final10nudge-pro-1. Built and installed extension hashes match (0e4a8503). The waiting title and button fit, Messages showed the editable roll reminder, deletion cleared the composer and reopening showed 15m. No send or game update. This is a simulator conversation, not proof of group delivery. Shutdown and Simulator closure verified. UI flows owns timeout and late confirmation behavior. Visual design, QA route, protocol and rules remain unchanged.
Fresh results_review passed NUD-001 through NUD-003 across behavior, UX and constraints after inspecting the final source, tests, installed hash and four captures. Timeout and stale callbacks are covered by unit tests and source review.
The standard completion gate passed including the extension build, verification contract, harness audit and doc freshness.

## Build 10 local preflight
Clean beta-1.2 source e10715b, 1.0 (10), beta-1.2-e10715b. Includes the table fit, Build and End Turn changes, Messages artwork and next-action summaries, and manual Nudge. No changes to Packages since 17e9c46. Reuse the unchanged diagnostic sharing evidence from beta-1.2-testflight.md. Earlier build 9 full-suite DEBUG fixture mismatch remains outside this scoped run.

After the initial missing-team error, specifying the existing team explicitly produced output/release/UnluckySevens-1.0-10-e10715b.xcarchive. Verified strict nested signatures, correct app and extension identifiers, versions, candidate, iOS 17 minimum and iphoneos26.5 SDK. Existing development profiles expire 2027-08-07. Encryption declaration false, extension privacy manifest declares CA92.1 and no tracking or collected data, privacy page returned 200, UX Lab and debug launch identifiers absent.

Local export verified. The initial export omitted -allowProvisioningUpdates. Xcode account warnings did not establish a sign-in failure. Retrying the same archive with that flag, automatic signing and destination export produced output/release/TF10-export/UnluckySevensApp.ipa using Cloud Managed Apple Distribution. Both strict signatures and exact app IDs passed. Both profiles expire 2027-08-24 with beta reporting enabled and debugging disabled. Version, candidate, privacy, encryption and DEBUG checks passed. Verify live build availability, privacy metadata and tester settings before any authorized upload. No upload, distribution or notifications. Build 9 remains the fallback.

For an internal group smoke, open a real game on separate phones, end a turn, check the next player in the thread preview, draft and clear one reminder, then verify cooldown and unchanged board. On the next eligible turn, send a reminder manually and verify receipt and continued play. Hold wider testing if any step fails.
