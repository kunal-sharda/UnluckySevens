# Messages continuation preview [#17](https://github.com/kunal-sharda/UnluckySevens/issues/17)

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: shared gameplay copy requires public-state, accessibility and host evidence. The owner approved the preview hierarchy and requested implementation.
- Approval gate: passed after round 1.

## Scope and locked proof
Use a disposable DEBUG simulator harness from 5f8f53b, an isolated test conversation, UX Lab states and production board renderer. Compare three examples of a public caption and supporting subcaption for turn handoff, ordinary roll and seven. Sample names and copy are illustrative. No real recipients, private data, protocol, tutorial or #18 changes. Inspect the native Messages screenshots for hierarchy, clipping and readability. One focused XCUITest route, initial plus two diagnosed retries, at most two visual rounds. Run doc freshness, diff check and verify simulator cleanup. No delivery, rules coverage or device acceptance claim.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| CB-001 | mechanical | #17 | Preview only, no shipping changes or private payloads | inspect diff and fixture inputs | report:isolated-debug-fixtures | pass | Simulator only |
| CB-002 | observable | user | Show three conversation examples | inspect host stills | report:round-1-drafts | pass | Local appearance only |
| CB-003 | judgment | user | Approve continuation hierarchy | owner feedback | report:round-1-owner-feedback | pass | Direction only |
| CB-004 | mechanical | #17 and architecture | Canonical setup, forced steps, trade, draw and terminal routing, public data only | Core tests and exhaustive copy tests | report:core-184-focused-40 | pass | No wire changes |
| CB-005 | mechanical | #17 and ui-flows | Native caption, receipt, historical summary, complete accessibility text and image fallback | Transport and renderer tests, inspect publication path | report:focused-40 | pass | No session changes |
| CB-006 | observable | #17 | Production metadata and art readable in Messages | Inspect setup, seven, turn end, trade, draw and terminal drafts | report:production-composer-6 | pass | Device delivery separate |
| CB-007 | judgment | #17 | Approved hierarchy, concise group and long name handling, no stale directions in history | Fresh specialist and constraint review | report:constraint-audit-and-product-ux | pass | Owner docs and scoped gates |
<!-- verification-contract:end -->

<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:constraint-audit-17 |
| architecture | yes | pass | report:architecture-recheck |
| behavioral | yes | pass | report:behavioral-recheck |
| product-ux | yes | pass | report:production-composer-6 |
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

## Production integration
Owner requested implementation after approving the hierarchy. Retain standard profile and checkpointed posture with the visual gate passed. Use Core public queries and existing template/board families. Preserve the session, URL, rules, private information, #18 and #40. Draw and trade requests can coexist with normal play, so distinguish an outstanding vote from mandatory gameplay. No new artwork direction.

Locked proof before implementation: swift test for ULS_CoreGame, focused TranscriptBubbleCopyTests, TranscriptTransportSupportTests, TranscriptBubbleImageRendererTests, TranscriptTradeSnapshotRendererTests and StatePublicationHandoffTests on an isolated iPhone simulator. Use the canonical Messages catalog and a simulator-only fixture driver to inspect six production composer drafts (two groups of three). Initial plus two diagnosed retries per failed command. No real messages. Confirm fixture hash, inspect accessibility values in model tests, run doc freshness, diff check, fresh reviews and standard completion gate. One paired phone available, both iPads unavailable. Cross-device consistency, received history and reopening are deferred under #8, not claimed by this implementation. Update DESIGN and ui-flows. Commit and push only this scope.

### Implementation notes
- Added a pure Core public continuation query. The extension owns names, phrasing and existing artwork. The host receives caption, subcaption, accessibility label and the past-tense summary separately. The game envelope and session policy are unchanged. The native template supports these fields ([Apple layout](https://developer.apple.com/documentation/messages/msmessagetemplatelayout), [session history](https://developer.apple.com/documentation/messages/msmessage/summarytext)).
- Behavioral review identified a persistent trade offer overriding unrelated build receipts. Corrected the event context for trades and draws and added the mixed-state regression to CB-004. Architecture and behavioral re-review passed after inspecting the query, reducers, copy, transport and tests. The native fixtures have no unrelated concurrent offers. Verify that case independently with model tests.

- Production test run passed 40/40 with the trade context fix. The five suites cover 20 copy cases, 8 transport cases, 7 bubble renderers, 3 trade renderers and 2 publication handoffs. Core passed 184/184 on the initial query. The repeat run passed all 184 tests on the final query. Captures use a disposable local fixture driver, never a production send. This isolated iPhone runs with target-only reset to preserve unrelated tutorial sessions. The optional prelaunch termination helper stalled on a fresh Home Screen and was stopped. Messages then launched and restarted, with matching installed and built extension hashes.
- Inspected native setup, seven and turn-end composer drafts. All captions and receipts fit in separate lines. The numberless setup board accompanies “Kunal places a settlement”. The seven identifies Theo as ordered discarder and shows Maya’s two dice and total. Handoff leads with “Kunal rolls next” over “Theo ended the turn”. Snapshot test output and the local composer remain separate from live multi-device proof.

### 2026-12-28 trade correction
CB-006 and #17 require a readable proposer in the public exchange. The first native trade draft showed that the Messages app icon obscured “Maya” on the leading edge. This was a real visual defect. Center the sender line with symmetric clearance for the icon and close control and retain the approved receipt composition. Refine single-responder grammar. Repeat the single native trade route and focused model/render suites. Use the corrected trade draft as final evidence. Other routes share no affected visual or copy.

### Production composer evidence
The first catalog passed six XCUITest routes. Retain the five unaffected captures (setup, seven, turn handoff, draw vote and agreed draw). The single corrected trade route passed on the second build. Both runs verified matching built/installed hashes, with prefixes ae3f605b and 35e2fd93 respectively. The throwaway DEBUG driver inserted drafts from UX Lab states with production copy, rendered image, template and accessibility fields into the simulator test conversation. The payload was a fixture placeholder. All other publishing paths and recipient behavior are outside this visual proof.
- The two-voter headline and proposal receipt fit, and the final draw shows scores with a neutral title and no next action. On the corrected trade draft the full “Maya offers” line clears both badges, the terms and responses remain visible, and Kunal is identified below the image as the remaining respondent.
- Follow-up risk for #8 is same-session replacement on another participant’s device. On a named distributed build, verify the shared headline and receipt agree, prior events collapse without stale directions, VoiceOver reads full names, and tapping resumes that exact game. No claims for device delivery, localization expansion, or system truncation at all text sizes. Keep #17 open for this evidence.

### Final validation
The corrected trade build passed all 40 focused tests again, including three trade renderer fixtures. Architecture and behavioral re-review passed on the final code. Product UX reviewed the six native drafts against the design and flow contract and passed the visual hierarchy, trade clearance, history and accessibility text. Both temporary simulators were removed, with the Simulator app closed. The design and UI flow docs own this change. Rules, architecture, protocol, QA and reference history are unchanged.
The independent constraint audit passed CB-001 through CB-007 after checking owner docs, implementation, both manifests, all six drafts and the final Core and Messages results. Device checks remain open.

### Gate and scope
The scoped standard contract, diff check, doc freshness and independent make build passed. The isolated completion gate stopped at the global harness audit, including a main-workspace-only historical results bundle. After integrating onto beta-1.2 and moving this slice’s captures out of scratch, the main workspace gate passed the selected contract but remained blocked by unrelated validation metadata in grouped-build-supply-preview, player-strip-tool-mat-preview and setup-build-chooser-preview plus four unowned iPad design workbench files. Per the QA circuit breaker these were left untouched. No global gate pass or issue closure claimed. Tests and build used an isolated worktree based on ecbbc20 while the walkthrough retirement landed independently. The two publishing hunks integrate without altering its work.
A second make build in the main workspace passed after the walkthrough retirement at c4c3ee3. Its doc-freshness check passed as well.
