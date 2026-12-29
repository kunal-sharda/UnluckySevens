# Trade icon comparison (#52)

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: Owner requested three options for the redesigned trade bubble. Owner selected read-only review C for production.
- Approval gate: passed for read-only trade review C.

## Locked proof
Use the [approved common canvas](beta-1.2-trade-color-preview.md), current trade-offer fixture and one native caption. Hold the redesigned layout, cards, avatars, public terms and status indicators fixed. Compare curved gold arrows, engraved wooden token and single gold arrow centered on card faces. Three unsent iPhone 17 drafts using the catalog in a disposable worktree. Inspect driver, manifest hashes, attachments and stills. Measure outer dimensions against the regular turn handoff. Initial run plus two diagnosed retries maximum. Verify simulator cleanup, scoped diff and doc freshness. No production, protocol or gameplay changes.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| TI-001 | mechanical | Owner | Same fixture and outer size for all options | Driver and pixel measurements | report:uniform-840x697 | pass | Simulator only |
| TI-002 | observable | Owner | Three distinct icons centered against card faces | Inspect catalog stills and attachments | report:three-icon-drafts | pass | Local drafts |
| TI-003 | judgment | Owner | Choose direction | Owner review | report:panel-C | pass | Approval gate |
| TI-004 | mechanical | Owner and ui-flows | Public proposer-relative terms and statuses with no controls, unchanged interactive direction and session | Focused tests and source inspection | report:focused-49 | pass | Same transport |
| TI-005 | observable | Owner | C matches approved host size and composition, crowded offers readable | Native draft comparison and stress renders | report:production-panel | pass | iPhone simulator |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:shipc-constraint-audit |
| product-ux | yes | pass | report:panel-review |
| behavioral | yes | pass | report:trade-behavior |
<!-- fresh-review:end -->

## Results
All three catalog routes passed on attempt one with matching installed and built hash 786fe4ae. Inspected the isolated driver, stills and XCTest attachments. The two-sheep for one-ore offer uses fanned cards with shadows, felt texture, proposer heading, colored initials and response icons. All three symbols share a 52-point slot on the card centerline. The quantity labels sit below. Each draft and the regular turn reference measured x=261…1100, y=1685…2381 on the same iPhone 17 at the same settings. Caption remains “Waiting on Kunal”. No messages sent. The throwaway driver only covers this simple offer. Dense offers and larger rosters need production handling after owner selection. Simulator removed and Simulator closed. Only this plan changed, with design and product docs unaffected.

## Round two after owner rejection
Owner rejected A, B and C as inconsistent with the design system. The textured gradient, simulated highlights, extra shadows, enlarged heading and custom glyphs conflict with the restrained tabletop direction. Keep standard and checkpointed. Lock one unsent Messages draft on trade-offer using production felt, cards, typography, badges, response indicators and the stock GameTradeExchangeView arrow style. Only change the exchange symbol, its tint and card-face alignment. Inspect source, canonical catalog hash, draft and attachment against current trade and handoff bounds. Same retry ceiling, cleanup, diff and freshness checks. No production edits or final gate before owner selection.

The single stock-arrow draft passed the catalog on the first attempt. Installed and built hashes matched at 6232ae21. Reviewed the still, attachment and source against GameTradeExchangeView. The system arrow.right is headline size in selectedKeyline amber with a shared alignment guide at the center of the card stacks. It retained the exact 840×697 bounds of both the original trade and regular turn draft. Simulator removed and Simulator closed. No production change. Awaiting owner selection.

## Read-only trade review checkpoint
Owner requested a new direction C after the stock-arrow comparison. Standard, checkpointed. Lock one trade-offer draft through the canonical iPhone Messages catalog in isolation. Render the real incoming panel and exchange sides with the shared public offer, sender-relative labels and the existing public response row replacing controls. Keep the original handoff dimensions and native caption. Check source, manifest hashes, still, attachment, card direction and exact outer size against production. Initial plus two diagnosed retries, diff check, doc freshness and simulator cleanup. Pause for judgment before production, fresh reviews or completion gate.

Option C passed the catalog on the first attempt with built and installed hash 2f9c088e. The draft uses GameIncomingTradePanelView and GameTradeExchangeView. “Gives” and “Wants” describe Maya’s side so both sender and recipients see the same public terms. Two sheep and one ore are correct. The player status row replaces the action buttons. The smaller cards emphasize counts and mute the underlying resource illustrations. The inset stroke passes behind the Messages controls. Inspected attachment and still, both clear of text overlap. The 840×697 pixel bounds match the approved turn and trade. Dense cases remain untested. Simulator removed and Simulator closed. Await owner judgment, no production or design contract changes.

## Production lock
Owner selected read-only panel C as shown, including the keyline and counts. Standard checkpoint approved. Reuse review panel styling and exchange components. Keep sender-relative Gives/Wants, public recipient statuses, fixed canvas, native caption and unchanged in-game controls. Use compact rows when either side exceeds two types. Lock TranscriptTradeSnapshotRendererTests, TranscriptBubbleImageRendererTests, TranscriptBubbleCopyTests, TranscriptTransportSupportTests, StatePublicationHandoffTests and GameTradePanelModelBuilderTests. Inspect single, two-per-side, mixed and dense long-name renders. One unsent production trade-offer composer capture via isolated simulator catalog, installed hash, dimensions and approved C comparison. Initial plus two diagnosed retries. Update DESIGN and ui-flows, fresh behavioral, UX and constraint reviews, scope diff, doc freshness, completion gate and simulator cleanup. No real send or protocol changes.

Production uses a shared panel frame and exchange view. Only the interactive flow owns actions and reverses the offer for the responding player. The public receipt keeps proposer order. A third type on either side selects labeled rows using the same card component. Retired the receipt-only fan view. All 49 tests passed on first run. Inspected the four trade renders, including two resources per side with double-digit counts, mixed statuses, and five resources per side with long names. Full counts, resource labels and symbols remain visible. Long recipient names shorten in the artwork. The fresh behavioral review passed TI-004 against the implementation, owner docs and focused results.

The production composer route passed on the first run with built and installed hash 48e39fd1. Reviewed the attachment and still. The production crop matched approved C byte for byte and the full screenshot measured x=261…1100, y=1685…2381 as in the handoff. Fresh UX review passed TI-005 after comparing the crops and four trade renders. The fixture driver was removed, the tested diff verified against production, the temporary worktree and device removed, and Simulator verified closed.

Fresh constraint audit passed TI-001 through TI-005. The reviewer independently compared dimensions for the icon drafts, panel and handoff, inspected the production screenshot and stress gallery, and verified the driver, six test suites, offer direction and owner docs.

The selected standard verification contract passed. The repository completion gate stopped before its build on the existing unrelated plan metadata errors and four unowned iPad workbench files. Local builds, 49 focused tests, one simulator draft, fresh reviews, diff check and doc freshness passed. DESIGN and ui-flows updated. No change to architecture, protocol, QA or historical references. No real delivery claim.
