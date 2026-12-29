# Trade colors and public result captions (#17, #52)

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: New visual direction for the trade receipt and draw wording. Owner approved the equal-size comparison and requested all bubbles match.
- Approval gate: passed for the equal-size trade, victory and draw layouts and shared sizing.

## Locked proof
Follow [trade](beta-1.2-trade-bubbles.md) and [caption](beta-1.2-avatar-bubble-preview.md) decisions. Separate disposable worktree only. Three unsent iPhone Messages drafts via screenshot catalog and real UX Lab fixtures. Compare the trade offer against current names, colors and responses, show existing game-over victory unmodified, and identify outstanding voters on draw-vote. Check public query and wording, driver, installed hashes, attachments and stills. No sends, gameplay or transport changes. Initial plus two diagnosed retries maximum. Doc freshness, diff check and simulator cleanup. Pause for approval before production, fresh reviews and completion gate.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| TC-001 | mechanical | Owner | Public pending voters, canonical player colors and existing victory | Inspect query, driver and diff | report:source-reviewed | pass | Preview |
| TC-002 | observable | Owner | Three legible drafts | Inspect Messages stills and manifests | report:three-drafts | pass | No remote proof |
| TC-003 | judgment | Owner | Approve visual direction | Owner feedback | report:approved-equal | pass | Approval gate |
| TC-004 | mechanical | Owner and ui-flows | Shared 360×260 canvas, one caption, historical and accessible details and public results | Model, renderer, transport and publication tests plus source review | report:focused-41 | pass | Fail-soft text retained |
| TC-005 | observable | Owner | Equal host sizes and readable dense layouts | Production composer comparison and stress gallery | report:uniform-drafts | pass | Local iPhone |
| TC-006 | judgment | Owner | Match approved layout and use compact player identities | Fresh product review | report:uniform-ux | pass | No gameplay change |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:uniform-audit |
| product-ux | yes | pass | report:uniform-ux |
| behavioral | yes | pass | report:public-transcript-review |
<!-- fresh-review:end -->

## Checkpoint results
All three routes passed first try on matching built and installed d847be17. Inspected the driver, attachments and stills. The unchanged victory draft shows Kunal at 10 and two opponents at 2, repeating the winner above and below the score list. Trade uses the corner tabs’ name tile palette and avatar tints with response labels, preserving the exchange and current caption. The native receipt duplicates some status information. Core starts with proposer approval and lists active players who have not approved. Rejection ends the proposal. The preview reads “Waiting on Maya & Theo” over the proposal receipt. No shipping changes. Larger trade groups, long names, dynamic type and delivered behavior are unverified. Temporary device and worktree removed and Simulator closed. Await owner decision.

## Round two locked proof
Owner rejected oversized trade tiles and victory and draw layouts. Remain standard, checkpointed. Three unsent simulator drafts only, trade-offer, game-over and game-over-draw. Compare total draft height against round one trade (target about 25% smaller). Check card counts, compact inline response icons, native caption, full map, winner-only crown, public scores, equal draw styling and color consistency. Same catalog, hash, source, attachment, diff, cleanup, doc checks and retry ceiling. No shipping changes or final reviews before selection.

## Corrected size checkpoint
The compact trade draft measured 168pt against a 232pt regular handoff. Owner clarified the outer size must stay consistent across bubbles. Supersede the height reduction target. Retain standard checkpointed posture. Lock shared 360×260 artwork and one native caption in the preview. Check existing lobby and board canvas paths, then run the three corrected trade, victory and agreed draw catalog routes, comparing rendered dimensions to the approved turn handoff at the same device settings. Preserve the full map, compact player row, resource counts and historical receipt. Same driver checks, cleanup, approval boundary and retry budget. Prior run is exploratory only.

The corrected catalog passed all three routes on first attempt with built and installed hash dbb94386. Reviewed driver, stills, attachments and the board/lobby path using the existing 360×260 canvas. On iPhone 17, screenshot samples across y=2170 and x=680 showed the same x=261…1100 and y=1685…2381 bounds for trade, victory, draw and earlier approved handoff (840×697 pixels each). Trade keeps the offer and two inline replies with colored initials and response icons. Both results give 212 points to the full map and 48 to scores with only the winner crowned. Public summaries retained. Only these three new short-name fixtures were captured. Pending vote copy, dense trades, long names, larger rosters and other host settings require verification before shipping. Simulator and worktree removed, Simulator closed. Owner approval pending. Product and design docs intentionally unchanged.

## Production proof lock
Approval received. Keep standard profile. One presentation path, no wire changes. Test TranscriptBubbleCopyTests, TranscriptBubbleImageRendererTests, TranscriptTradeSnapshotRendererTests, TranscriptTransportSupportTests and StatePublicationHandoffTests in isolation. Inspect dense offers, long names and final scores. Two iPhone catalog groups of three unsent production drafts via isolated driver (trade, victory, agreed draw and lobby, setup, pending draw), compare to the approved handoff at identical settings, check built and installed hashes. Initial plus two diagnosed retries per failed command. Fresh product UX, behavioral and constraint reviews, scoped diff, doc freshness, completion gate and simulator cleanup. Update DESIGN and ui-flows. No claim about received delivery, other text settings or platform-enforced truncation.

The initial focused run passed 39 of 41 tests. The old minimum of eight name characters made the long victory fixture 29 characters. Reserve the entire result suffix when shortening names. The template's absent subcaption read back as an empty string. Assert no visible subtitle whether nil or empty. Inspected the gallery including the five-resource trade, mixed responses, four-player victory and draw. Counts, icons and public scores fit. Repeat the same suite after correction.

The focused rerun passed 41 tests (21 copy, 7 image, 3 trade, 8 transport, 2 handoff). Reviewed the exported production renders including long names and dense offers. The player row shortens long names while keeping amounts and scores. The independent behavioral review checked public queries, targeted trade status, public points, summary text, full spoken details, payload/session and handoff tests. Verdict passed. The production composer driver uses only local fixtures and a placeholder envelope. Built and installed hashes match at de6ae6f9.

All six production catalog routes passed. Inspected attachments and direct stills for trade, victory, agreed draw, invitation, setup and pending draw vote. Each measured x=261…1100 and y=1685…2381 at the same scan lines as the reference handoff on iPhone 17. The current trade, victory and draw detail captures match the approved comparison byte for byte. Fresh UX review passed the six captures and the mixed, dense and four-player gallery. The statuses, ten quantity labels and scores fit. The preview-only fixture driver was removed and the tested source diff matched the production patch. Temporary simulator and worktree removed, Simulator closed. Dynamic Type, localization and delivered messages are outside this local check.

Independent constraint audit passed TC-001 through TC-006. The auditor checked public continuation and roster paths, the isolated driver, production diff, tests, manifests, gallery, approved design and measured host bounds independently.

The selected standard contract passed. The global harness audit stopped the completion gate before its build on pre-existing validation metadata in unrelated plans and four unowned iPad workbench files. Kept unrelated work intact. Scoped builds, tests, composer checks, diff check and doc freshness passed. DESIGN and ui-flows own the changed facts. Protocol, architecture, gameplay, QA runbooks and historical references are unaffected.
