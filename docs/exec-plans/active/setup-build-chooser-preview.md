# Setup and Build piece chooser comparison

## Purpose and Outcome
Show the proposed interaction in native Messages: setup begins with the same-style Build chooser already open, settlement active then road active, beside the normal-turn Build chooser. User clarified that the ocean is the draggable/zoomable play area and must retain its footprint. The concern is inconsistent meaning and placement of bottom piece props.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: user requested “show me what that means”; this authorizes a visual comparison, not production replacement.
- Locked proof: one isolated iPhone canonical DEBUG route, three screenshots (settlement, road, normal Build). Verify selected/queued states, enabled active piece, no publication from preview selection, stable setup board frame, chooser above stable Build dock. First attempt plus one diagnosed correction; two visual feedback rounds maximum. No iPad, release, multiplayer or broader gameplay acceptance in this checkpoint.

## Context and Boundaries
[DESIGN](../../../DESIGN.md) and [UI flows](../../product-specs/ui-flows.md) own current behavior. Existing setup props are passive progress indicators; normal Build opens a separate actionable spread. Reuse native piece art, typography and model data in an opt-in DEBUG comparison. Preserve board/camera, Core setup order, real placement/publish path and all existing production defaults. Preview-only active setup selection reflects the already-current Core step; it does not invent legal choices or publish a move. Keep unrelated build-guide edits intact. Prior lobby verification gaps remain in their own plan and are not reopened here.

## Plan of Work
1. Add a DEBUG shared chooser comparison and setup Build anchor, with setup automatically open.
2. Capture three representative states using existing fixture helpers; inspect one batch, at most one correction.
3. Show images for owner judgment, record scoped evidence, commit/push preview, clean up simulator and pause before integration.

## Approval Gate
User is the visual authority. Stop after presenting the comparison. No production integration, automatic fresh review or completion gate while approval is pending.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| CHOOSE-001 | mechanical | user; QA | Opt-in DEBUG comparison using actual assets/models; production rules/layout unchanged | Source diff; canonical preview build | report:setup-chooser-preview-native-build; report:source-diff | pass | New chooser/dock are DEBUG-only and opt-in; ordinary paths remain intact |
| CHOOSE-002 | observable | user | Three inspected states, stable board, active/queued pieces and shared chooser placement | One bounded canonical capture route | report:setup-chooser-preview-first-attempt; report:three-images-inspected | pass | Native assertions and all three captures passed first attempt |
| CHOOSE-003 | judgment | user | Owner selects the direction before integration | Three-image comparison | report:pending | pending | Awaiting visual judgment |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | no | not-applicable | Deferred until owner-approved integration |
| product-ux | no | not-applicable | User owns this visual checkpoint |
<!-- fresh-review:end -->

## Living Record
Spatial direction: board remains primary and unchanged. Setup/Build choices share 76pt item slots and the same action-well height; Build remains at the normal dock anchor. Road and Settlement keep their normal chooser positions; setup omits City and costs. Active setup piece shows selection; other piece is queued or placed. All original production paths remain behind the default-off preview flag.

### 2026-12-01 — Whole-brief tabletop consistency audit
The user challenged the lone Build anchor and recalled Hand recentering between turns, then requested a review of the whole brief against the real-tabletop goal. CHOOSE-003 remains pending; the comparison is not selected for integration. This continuation is read-only design exploration within the existing checkpoint. Proof is limited to owner-doc/source inspection, existing native stills and two independent advisory assessments; no fresh captures, runtime tests or production changes are authorized by this audit.

Reviewed PRODUCT, DESIGN, the Tabletop UI System, current UI flows, locked decisions and original PRD flow wording. Current code/decisions outrank historical PRD proposals. Design assessment `/root/tabletop_design_assessment` and cheap evidence retrieval `/root/tabletop_evidence_scan` ran independently. Existing setup/normal-Build/first-turn captures provide visual evidence; source establishes waiting/forced-flow behavior. No fresh whole-app interaction or accessibility acceptance is claimed.

Findings, in priority order:

1. **Piece meaning changes.** Production setup pieces are passive progress indicators (`GamePhysicalSetupPieceRailView`), whereas the normal house-shaped Build prop opens another set of actual pieces. The DEBUG comparison additionally repeats the house and creates a lone off-center launcher. The candidate makes the contradiction more visible rather than resolving it. A prospective direction should distinguish a grouped supply/launcher from an individual placeable piece, while setup makes its already-forced next piece clear.
2. **The player's objects change position between phases.** `GamePhysicalTurnPropRailView.layoutSlots` preserves normal-turn anchors but filters available slots when `GameShellView` enables centering for waiting, discard and robber. Hand can therefore move to center and becomes non-interactive during required flows. The brief's stable-neighbor invariant and its phase-specific simplification permission need a single explicit boundary. Keeping a persistent resting position is a proposal, not an approved change.
3. **Opening an object often reads as opening another menu.** Hand/Build spreads occupy a separate action well and use opacity transitions in GameShellView. Existing stills demonstrate duplicated launcher/content representations, not the quality of motion. Explore clear visual origin/return relationships between a resting stack or supply and its expanded contents, using restrained motion and an equivalent static grouping for Reduce Motion. Do not add decorative choreography or infer a runtime animation defect from stills.
4. **The roll ritual interrupts table inspection.** The approved first-turn capture dims the mounted table behind Your Turn/dice and requires Inspect Board/Back to Roll to alternate contexts. This is approved behavior with a tabletop-continuity tradeoff, not a regression. Any revision must preserve deliberate Roll, eligible pre-roll Dev choices and explicit outcome continuation.
5. **Social orientation weakens during actions.** Named seats/setup order give way to action headings and player-colored props; public roster and previous-turn recap remain in Game Information. A quiet current-actor/identity cue is worth comparing for interrupted sessions, without a heavy permanent roster rail. This is a discoverability hypothesis, not observed user failure.

Preserve the playable ocean and pan/zoom footprint, shared artwork, separation of public and private cards, deliberate publishing, and approved paper Settings/Rules. Public Bank inspection, public Dev purchase and private Dev play legitimately differ; their ownership and purpose need to be understandable, not mechanically identical. Branding remains a separate deferred wordmark question. End-game behavior was read in the contract but no sufficiently current expanded end-state still was inspected, so no new visual verdict is made there.

Brief conflicts to resolve in a subsequent owner-doc cleanup: UI flows' journey row calls setup's live board numberless while its later section limits number withholding to transcript art; the normal-turn section retains H/M/L supply instead of the later approved bars and executable-only Build instead of later inspectable disabled choices. Its sole-public-Dev-purchase entry language also conflicts with later actionable Dev purchase on Build Costs. The Tabletop UI System reuse table retains a lobby rules/setup-card description superseded by the approved roster lobby. These are documented inconsistencies, not permission to restore obsolete behavior.

Suggested next comparison: setup, ordinary turn and waiting, judged together for stable object locations and consistent meanings before another isolated screen polish. The user remains the visual authority; no replacement direction is selected by this audit.

Audit validation: the bundled Impeccable detector was attempted against MessagesExtension/Sources and returned no findings; its markup-oriented scan cannot establish native SwiftUI usability or visual consistency. No browser overlay or server was applicable. Doc freshness and whitespace checks passed. Only this execution record changes in the audit; production owner docs and historical references remain untouched pending resolution of the recorded conflicts. No simulator was started, no runtime tests were rerun, and the existing checkpoint still prohibits a completion-gate claim pending selection.

## Validation and Outcome
First isolated iPhone attempt passed in `output/setup-chooser-preview` using `scripts/ui-screenshot-catalog-setup-chooser-preview.txt`, device `DECD82B7-69B6-4343-B201-01797C544C6A`, normal large text size and canonical generation. Inspected all three native images, copied unchanged to `review/setup-settlement.png`, `review/setup-road.png`, and `review/normal-build.png` for presentation. Active and queued/placed states are clear, controls fit, the board retains its footprint, and Road/Settlement keep identical slot positions across setup and Build. The setup Build dock toggles the chooser; tapping the already-current setup piece leaves game evidence unchanged. This is a visual/selection comparison, not proof of changed placement or publication behavior.

Layout scans before/after returned no findings. Doc freshness and whitespace checks passed. QA and this active plan are updated; production DESIGN, PRODUCT, decisions, UI flows, architecture and rules/protocol owners remain intentionally unchanged at the visual checkpoint. No historical cleanup is needed. No fresh review, completion gate, production integration or wider device/motion validation runs while selection is pending. The task simulator was shut down and Simulator-app absence verified. Preserve unrelated build-guide files and existing lobby verification gaps. Preview commit/push is scoped to this comparison only.
