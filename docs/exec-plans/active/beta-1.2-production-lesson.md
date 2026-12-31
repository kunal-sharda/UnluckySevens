# First production lesson [#64](https://github.com/kunal-sharda/UnluckySevens/issues/64)

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: #59 and #18 landed. The ticket specifies the existing gains surface, illustration, dismissal and trigger.

## Locked proof
Run CatchUpHistoryTests and AppPreferencesTests, Messages catch-up catalog at Large and reduced route at Accessibility Medium. Inspect animated handoff, static large text, skip and gains lookup assertions with unchanged action evidence. Check diff for no engine, protocol or board mutation. QA diagnostic-first retry ceiling applies. Fresh product, behavioral and constraint review, doc freshness and completion gate. Preserve unrelated build guide work.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| GAIN-001 | observable | #64 | Verified other-player production only and shared local history | Scoped unit tests and source | report:unit64-2 | pass | Skip and disabled tips preserve eligibility |
| GAIN-002 | observable | #64 | Automatic handoff once, static fallback, accessible lookup and unchanged turn | Messages catalog and inspection | report:output/lesson64-3-and-ax2 | pass | Keep replay uninterrupted |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:production-audit |
| product-ux | yes | pass | report:production-ux |
| behavioral | yes | pass | report:production-behavioral |
<!-- fresh-review:end -->

## Living record
Locked before implementation. A cue can be seen without opening help. Only an actual lesson read should suppress teaching.

Stopped the first catalog during build before route execution because another simulator booted concurrently and the default harness shuts down all devices. No route artifacts or test result. Use target-only reset on the Integration device. Clear lesson state on manual access even after background dismissal.

Attempt 2 stopped before installation. /tmp/ui64-2.log reports build.db locked by the first build child which continued after the shell exited. No xcresult, hierarchy or still was produced. Wait for that builder to exit before reusing DerivedData.

Unit attempt 1 encountered concurrent workspace generation. The log shows a normal app link missing _main instead of standalone Messages packaging. /tmp/unit64.xcresult has zero executed tests and no UI artifacts. Regenerate via gen.sh immediately before the focused test command once both catalogs have generated.

Regenerated and passed all 24 focused tests (/tmp/unit64-2.log and /tmp/unit64-2.xcresult). Includes nonqualifying own and partial history, positive and zero receipts, cue versus manual read, disabled preferences, explicit topic reset and reopened storage. Unit simulator already shut down. Fresh behavioral review traced Core receipts through ledger, viewer gating, playback completion, Skip, manual routes and shared read history, and inspected tests. Source verdict pass. Corrected help location wording in UI flows.

AX attempt 1 stopped before fixture setup. simctl terminate MobileSMS was blocked for over two minutes while three devices were active and system load exceeded 500. No route log, xcresult or still. Shut down the AX target and serialize the retry on the Integration device after Large.

Large attempt 3 passed all six independent Messages journeys on matching installed and built hashes in output/lesson64-3. Inspected Summary and Replay attachments. Verified 2 wood and 2 brick, existing illustration and Back to the table. Skip, second Skip and lookup exclude the explanation. The static routes inject Reduce Motion and Skip Animations. Each route verifies unchanged action evidence. Skip then a later qualifying round is covered by the non-claiming Skip path and fresh eligible round, not a multi-game device session.

AX attempt 2 passed the reduced route in output/lesson64-ax2 at verified Accessibility Medium with matching hashes. Inspected the attachment. The lesson scrolls above the fixed dismissal, with the robber note below the initial viewport. Confirmed restored Accessibility Medium, all three task devices shut down and no Simulator process. Doc owner update is UI flows and this plan only. No changes to rules, transport, architecture, QA, design language or historical docs.

Fresh product UX review passed after inspecting the Large Replay and Summary and AX Reduced attachments, manifests, scroll and dismissal code and UI assertions. Fresh constraint audit passed GAIN-001 and GAIN-002 after inspecting source, docs, test assertions, unit log, both manifests and lesson captures. Clarified standard popup wording in UI flows. Run the gate in a detached worktree with ignored output linked to avoid concurrent previews and unrelated iPad workbench binaries.

Standard completion gate passed on 1315e89 in the isolated worktree (/tmp/gate64.log), including harness audit, freshness, generation and simulator build. Pushed to beta-1.2. Recorded outstanding installed-device checks on [#63](https://github.com/kunal-sharda/UnluckySevens/issues/63). No physical-device acceptance claimed.
