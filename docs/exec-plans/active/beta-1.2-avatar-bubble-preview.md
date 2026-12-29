# Avatar and in-image Messages comparison for [#17](https://github.com/kunal-sharda/UnluckySevens/issues/17)

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: Owner approved caption A after exploring artwork and type. Keep the original map and use the selected one-line handoff.
- Approval gate: passed for caption A.

## Locked proof
Compare the [current integration](beta-1.2-continuation-preview.md) with three isolated simulator drafts using the same UX Lab fixtures for turn handoff, trade offer and agreed draw. Use the actual avatar and board, trade and result surfaces. Hide native caption fields only in these preview drafts. Keep public summary and accessibility text, with no actual sends, no new wire fields and no changes to the playable board. Check legibility, badge clearance and avatar identity. Canonical screenshot catalog, installed hash, attachment inspection, doc freshness and diff check. Initial plus two diagnosed retries, at most two design rounds. A local draft does not prove delivered behavior or text scaling.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| AB-001 | mechanical | user and #17 | Real player avatars and public copy in disposable preview only | Review driver, installed hash and diff | report:driver-inspected | pass | No production changes |
| AB-002 | observable | user | Show readable text and avatars inside native bubbles | Inspect three Messages composer captures | report:three-drafts | pass | No remote delivery claim |
| AB-003 | judgment | owner | Select an artwork direction | Owner review | report:caption-A | pass | Owner selected A |
| AB-004 | observable | owner | Compare two compact handoffs with the same event and avatar | Inspect both Messages drafts, spacing, type, host controls and height | report:round-two-drafts | pass | Round two only |
| AB-005 | mechanical | owner and #17 | End-turn roll handoff alone drops visible receipt, retains full accessibility and history | Copy, renderer and transport tests and diff | report:focused-35 | pass | No renderer change |
| AB-006 | observable | owner | Full board and native single caption match A | Inspect production composer and installed hash | report:composer-5cd4f837 | pass | Unsent fixture |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:caption-audit |
| product-ux | yes | pass | report:caption-ux |
<!-- fresh-review:end -->

## Living record
Round one uses an isolated DEBUG worktree based on 846f89a. Compare against the existing native caption captures. Raster text cannot track a recipient’s preferred type size. Preserve native text fallback if adopted.

The handoff passed. The first trade route failed at the preview trigger lookup before rendering. The runner summary and hierarchy still showed restoreChrome and the simulator still showed the trade screen. Expose the dedicated draft button directly on hidden UX Lab fixtures and wait for the host to settle. Retry only trade and final draw.

### Round one results
The handoff capture passed on build c83cf921. The focused follow-up passed for the trade and agreed draw on 889db7dc. Both installed hashes matched their built extensions. Inspected the three composer screenshots and the isolated driver. The handoff has a cream avatar beside the action and receipt on felt. The trade roster keeps status symbols and the sender clears the app badge. The final board sits above a single draw title and three named avatar/score entries. Native caption and subcaption were nil in these drafts. History and accessibility values remained populated. These fixtures use short names at a fixed image size. Long names, Dynamic Type, received transcript behavior and VoiceOver need production proof after approval.
The temporary simulator was removed and Simulator verified closed. Doc freshness and diff checks passed. Production owner docs remain unchanged while the visual decision is pending. No fresh reviews or completion gate at this checkpoint.

### Round two scope and locked proof
Owner rejected the large artwork, split surfaces and heavy typography. Retain the standard checkpointed posture. Compare two compact landscape options using the same turn-needs-roll handoff and current avatar. Use SF Medium and Regular on one continuous surface, without gold secondary lettering. Limit this round to two unsent composer drafts via the same simulator-only catalog workflow. Verify matching extension hashes, public metadata, relative height, legibility, simulator cleanup and doc freshness. Initial run plus at most two diagnosed harness corrections. Pause for owner judgment, with no integration, fresh review or completion gate.

Round two attempt 1 stopped on the A draft trigger dismissal wait. Runner and hierarchy found the A and B controls but the final still remained on the launch overlay, so no draft was judged. For the focused retry, use the full label as the tap target, wait for host settling and allow more time for the simulator handoff. Keep both renders on the same public game state.

### Round two results
Both compact handoff routes passed on the focused retry with matching built and installed hash c329adae. Inspected the native drafts. A uses a 360×194 ocean with board left and centered avatar above two lines. B uses 360×162 with inline avatar, left-aligned type and smaller board right. Both keep the public history and accessibility label while omitting the native caption strip. Both fit the sample lines with clear host controls. The small initials and board numbers merit inspection before shipping. No claims about other names, text sizes or recipient rendering. Simulator removed and Simulator app verified closed. The owner decision remains open. Only the plan changed.

### Board direction checkpoint
Both compact layouts rejected. Owner reopened exploration with a board close-up and text underneath. Standard, checkpointed. Lock one unsent turn-needs-roll composer draft against the original, isolated simulator catalog and real public fixture. Inspect matching hashes, crop, pieces, control clearance, native caption and receipt, unchanged summary and accessibility, cleanup, diff check and doc freshness. Two diagnosed retries maximum. Pause for judgment before integration or final review.

The board checkpoint passed the catalog on the initial run (f5c3f5d9 built and installed). Inspected attachment, still and driver. The 360×178 angled detail replaces the 360×260 overview above identical native text. Both central settlements clear the controls. The badge overlaps a peripheral piece and a lower token is cropped. The fixed focal point suits only this fixture. A general solution needs a public focus rule. No send or received-state proof. Temporary simulator and worktree removed, Simulator closed. Owner judgment pending. No production or durable design change.

### Caption-only checkpoint
Owner rejected the close-up. Keep the original full updating map. Standard, checkpointed. Lock two unsent Messages drafts with the same turn-needs-roll fixture and untouched board renderer. Compare a single action line with a two-line handoff using native type. Inspect screenshot catalog hashes, attachments, full map parity, text fit and history metadata. No sends or integration. Initial run plus two diagnosed retries maximum, cleanup, diff check and doc freshness. Pause for owner judgment before reviews or completion gate.

Both catalog routes passed first try with matching installed and built hash 33b675df. Reviewed attachments, stills and driver. The full board matches the original fixture in both. A uses “Kunal’s turn to roll” with no second line and saves about 18 points. B uses “Theo passed the dice” over “Kunal rolls next”. Both fit. Only the native caption fields differ, preserving summary and accessibility metadata. Simulator and worktree removed, Simulator closed. No recipient proof. Awaiting owner selection.

### Approved integration
Approval gate passed. Owner selected A. Standard checkpointed production scope is only an end-turn update with a roll continuation. Keep the full board, historical receipt and spoken metadata. Other events retain existing copy. Lock focused TranscriptBubbleCopyTests, TranscriptTransportSupportTests and TranscriptBubbleImageRendererTests, one production composer draft using a simulator-only driver in isolation, matching hashes and comparison with A. Initial plus two diagnosed retries. Fresh product UX and constraint reviews, selected completion gate, diff and doc freshness, simulator cleanup. Update DESIGN and ui-flows. No protocol, behavior routing or device delivery claims.

Production checks passed on the initial run. 20 copy, 7 renderer and 8 transport tests passed. Catalog build and installation matched at 5cd4f837. Inspected the still and attachment against A. The production copy and template show “Kunal’s turn to roll” with no second line below the original board. Previous action remains in history and the full spoken label. Temporary simulator and worktree removed, Simulator closed. Fresh product UX review passed the paired drafts, tests, scope and owner docs. Fresh constraint audit passed AB-001 through AB-006 after checking the comparison drafts, manifests, production driver, tests and scoped diff. Neither review found blockers. Recipient rendering, actual VoiceOver playback and Dynamic Type remain outside this local proof.

The selected standard verification contract passed. The global harness audit still fails on unrelated plan metadata and four pre-existing iPad workbench files, stopping before the gate build. Kept those files untouched. Scoped build, tests, composer, diff and doc freshness checks passed. DESIGN and ui-flows updated, no architecture, protocol, QA or historical changes.
