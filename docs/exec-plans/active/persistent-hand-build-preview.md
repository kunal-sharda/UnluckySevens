# Persistent hand and available-build preview

## Purpose and Outcome
Owner rejected the mat/header composition and selected a persistent hand, a separate Build Costs reference, and a wooden Build disc opening a dimmed-board chooser. The reference retains all costs and VP information for planning. The chooser shows only Core-enabled builds and their resource costs, with no VP captions. Owner additionally requested the same bottom Cancel Build control in both chooser and board placement; cancel restores the hand and tools.

## Current Follow-up: Seats and Device-Centered Ocean
Owner selected flat wooden seat tabs, then explicitly required the center of the ocean/board to align with the device center. The earlier island-only downward shift is superseded: actual ocean remains ~32pt below the iPhone midpoint. Keep the ocean size and hand/footer frames; reclaim 28pt from the Bank/Dev band using compact existing artwork and full 44pt targets, and move the upper stack 4pt up within its current content bounds. These DEBUG-only iPhone comparison constants total a 32pt ocean move. Use zero extra island offset so the scene fits within its centered viewport. Production integration must replace fixture-specific positioning with host geometry adaptation.

Keep standard/checkpointed, opt-in `uls.debug.playerSeats`. Exact proof: the focused three native states (resting, chooser, reference), using a dedicated noninteractive viewport-bounds probe to avoid accessibility bounds including translated children. Assert ocean midpoint equals device midpoint within 1pt, dimensions remain the prior 362.7×438.7pt on the pinned iPhone, hand position stable, upper controls/seats clear with >=44pt targets, local seat by hand, reference between seats, public summaries correct, details/End/Build cancels and legal placement targets available without publication. Source proves flat top-down tabs, zero island offset, original Core/public data and action callbacks; compact Bank toggle retains approximate supply display and compact Dev opens/closes existing purchase information without buying. Initial seat run already built and captured; the one diagnosed correction now incorporates this explicit owner contract change. No further expansion or rerun after this correction. Stop before integration/review/completion gate for owner visual approval.

## Execution Settings
- Validation profile: `standard` (UI/behavior).
- Delivery posture: `checkpointed` (default-off native DEBUG comparison).
- Current proof/round budget is locked in Current Follow-up above. Earlier contracts retain their scoped evidence; they do not imply owner approval of superseded compositions.
- Use the canonical simulator harness and generation command. No committed placement, new animations, other device/phase redesign, fresh final review or completion gate before owner selection.

## Spatial Thesis and Boundaries
Keep the original header/ocean viewport/hand positions. Two opponent tabs sit across the upper ocean rim, with the local matching tab near the hand. The full ocean moves up to the device center without resizing; the Bank/Dev band becomes compact and the island uses its default centered scene fit. Flat existing wood/ink colors and no perspective transforms keep the tabs on the board’s top-down plane. Public summaries remain visible and each tab opens existing details. Three tools stay below the hand; red-outline End remains in the header. Reference fits between upper/lower seats. Core-enabled chooser, canonical placement, fixed Cancel Build and all rules/protocol behavior remain unchanged; unrelated dirty portrait-reference edits are preserved.

## Plan of Work
1. Add opt-in flat seat tabs and the isolated island offset using existing presentation models.
2. Run the locked three-state native route; inspect and correct once only if diagnosed.
3. Record evidence, commit/push scoped preview, shut down simulator and present for iteration.

## Approval Gate
Stop at owner visual selection. No production integration, routine final reviews or completion gate while this comparison is pending.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| HAND-001 | mechanical | user; architecture | Default-off DEBUG, canonical costs/eligibility, original rules and callbacks | Build and source review | report:persistent-hand-build-preview-build; report:source-review | pass | Existing Core-derived isEnabled and cost inputs; DEBUG-only opt-in; no rules or protocol changes |
| HAND-002 | observable | user | Reference remains separate beside visible hand, contains all pieces/costs/VP | Native reference capture and assertions | report:persistent-hand-build-preview; report:reference-native-image | pass | All three build rows and 0/1/2 VP observed, unavailable Settlement retained, hand visible below reference and board frame stable |
| HAND-003 | observable | user | Only enabled builds/costs in chooser; same Cancel Build on chooser/placement restores hand and publishes nothing | Two native captures; focused route, target/frame/evidence checks | report:persistent-hand-build-preview; report:chooser-and-placement-native-images | pass | Road/City enabled, Settlement absent, canonical costs and no VP in chooser; legal edge targets, identical 44pt Cancel frame, both hand restores and no publication pass |
| HAND-004 | judgment | user | Coherent persistent-hand/disc interaction | Owner review | report:pending | pending | Direction is still a visual checkpoint |
| ROW-001 | mechanical | user | Isolated opt-in and Core-aligned reference facts | Build/source review | report:player-action-row-build; report:source-review | pass | Default-off DEBUG; original totals derived from Core deterministic deck, rules matched to AwardsV1; existing actions reused |
| ROW-002 | observable | user | Below-hand actions, full roster, confirmation/cancel and expanded reference usable without board movement/publication | Three-state native route | report:player-action-row-preview | pass | All three native states inspected; below-hand targets, roster/hand restoration, End/Build cancels, disclosure counts and scrolling, stable board/no publication passed |
| ROW-003 | judgment | user | Coherent row and reference detail | Owner review | report:owner-feedback | not-applicable | Superseded: owner requires a persistent roster instead of avatar-only access |
| FLOAT-001 | mechanical | user | Default-off public-roster overlay; original actions and board interaction path | Build/source review | report:floating-roster-build; report:source-review | pass | Opt-in DEBUG uses public GameInfo summaries and original callbacks; no board geometry/camera/gesture changes |
| FLOAT-002 | observable | user | Roster visible and stable; three footer actions; red-outline End confirmation; reference clearance and cancels | Three-state native route | report:floating-roster-preview-corrected | pass | Three native states inspected; persistent readable roster, three tools, End confirmation/cancel, fixed board/roster, reference clearance and build/placement/details return checks pass |
| FLOAT-003 | judgment | user | Coherent persistent roster and End emphasis | Owner review | report:owner-feedback | not-applicable | Upper-ocean placement rejected for covering the game; superseded by gap placement |
| GAP-001 | mechanical | user | Same opt-in public summary; unchanged board, hand and action paths | Build/source review | report:gap-roster-build; report:source-review | pass | Same DEBUG public summary and action paths; no board or hand geometry/camera changes |
| GAP-002 | observable | user | Roster outside board, above hand, clear of reference; three tools and original callbacks | Three-state native route | report:gap-roster-preview-corrected | pass | Roster outside ocean/above hand; reference clearance, stable geometry, three tools, details and End/Build cancels pass |
| GAP-003 | judgment | user | Persistent roster leaves playable area clear | Owner review | report:owner-feedback | not-applicable | Superseded by selected seat-tab exploration for stronger tabletop composition |
| SEAT-001 | mechanical | user | Flat top-down tabs, public data, isolated device-center layout and original actions | Build/source review | report:player-seats-centered-build; report:source-review | pass | DEBUG-only layout, public data, flat wood with no transforms/extrusion; compact controls compile and source callbacks preserved |
| SEAT-002 | observable | user | Device-centered unchanged viewport, edge seats/local hand seat, clear controls/reference, stable hand and working cancels | Three-state native route | report:player-seats-centered-preview-entry-failure | blocked | Native route failed entering Messages conversation before game opened; centered geometry and interactions remain unverified |
| SEAT-003 | judgment | user | Seated-player composition and balanced island with consistent perspective | Owner review | report:pending | pending | Stop at visual checkpoint |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | no | not-applicable | Deferred until owner-approved integration |
| product-ux | no | not-applicable | Owner is visual authority |
<!-- fresh-review:end -->

## Living Record
Earlier persistent-hand preview (`1c4f922`, `output/persistent-hand-build-preview/results/testPersistentHandAvailableBuildPreview.xcresult`) passed native reference/chooser/placement checks: all costs and VP in reference, only Road/City Core-enabled, no Settlement or VP in chooser, legal edge targets, same 44pt Cancel frame and hand restoration without publication. Header/board geometry remained original.

Action-row preview (`2592938`, `output/player-action-row-preview/results/testPlayerActionRowReferencePreview.xcresult`) passed avatar/full-roster access, header End confirmation/cancel and expandable awards/original-deck reference. Core AwardsV1 owns thresholds/ties/blocked routes; DevDeckV1 supplies original 25-card totals. Owner then requested a persistent roster, superseding avatar-only access. QA/plan updated and simulator cleanup verified for both earlier slices; production owner docs stayed unchanged pending selection.

2026-12-03 floating-roster initial run: build passed, route stopped at first roster existence assertion. xcresult line 1746, exported hierarchy, runner log and simulator still inspected: roster is visibly rendered at (31.7,257.3), 338.7×48, but its identifier is on an accessibility Other wrapper containing the tappable Button. This is an assertion/query mismatch, not absent UI. Correct the test to use the existing type-agnostic turnElement helper; no UI/geometry change. Native diagnostic image confirms readable three-player strip, three lower controls and red End outline. One permitted diagnosed correction rerun follows; no scope expansion.

2026-12-03 corrected floating-roster evidence: `output/floating-roster-preview-corrected/results/testFloatingRosterPreview.xcresult` passed. Resting/chooser/reference images inspected (including a native chooser roster crop to check its text) and copied unchanged to `review/table.png`, `review/building.png`, `review/reference.png`. All three public summaries fit within the existing upper ocean space without moving the island. The roster stays readable above the dimmed chooser and above the reference; costs scroll within the smaller available card while the hand stays visible. Three lower tools use the existing rail width. End turn has a 2pt red outline, off-white text and no cream fill, preserving a 44pt touch target and original confirmation behavior. Source proves viewport-anchored overlay and unchanged underlying pan/zoom path; no separate gesture acceptance claim is made.

Initial query mismatch corrected once within the locked budget. Native checks, layout detector, diff check and doc-freshness pass. QA and this plan updated; PRODUCT, DESIGN, product specs, decisions, architecture and README intentionally unaffected for the default-off checkpoint. No historical cleanup required. No fresh final review/completion gate or production integration while visual selection is pending; unrelated five dirty build-guide files preserved.

Floating-roster session cleanup verified: target simulator shut down, no booted simulators, Simulator app closed.

2026-12-03 gap revision initial build passed. Native route passed roster bounds (y690–734, below board and above hand at y735.5), roster details, End confirmation and both Build cancels, then sampled reference maxY=874 immediately after appearance. Failure screenshot shows the settled card at y684, clear of the roster; the reference enters with an existing move-from-bottom transition. xcresult, runner log, exported hierarchy/attachments and simulator still inspected. Classify as an assertion timing gap: wait on the explicit clearance predicate before measuring, with no product/layout change. Run the one permitted diagnosed correction; no scope expansion.

2026-12-03 gap revision final evidence: `output/gap-roster-preview-corrected/results/testFloatingRosterPreview.xcresult` passed after the single timing correction. All three native states inspected and copied unchanged to `review/table.png`, `review/building.png`, `review/reference.png`. Bare-felt roster sits at y690–734 between board bottom y688 and hand top y735.5, with a 44pt target; the ocean is fully clear. Reference settles above the roster. Details, End confirmation/cancel and chooser/placement cancellation still work without publication; board and hand frames remain stable. Initial failure was sampled during entry animation, resolved by predicate-based waiting without product changes.

Layout detector, diff check and doc-freshness passed. QA and this active plan updated/compacted; PRODUCT, DESIGN, specs, decisions, architecture and README intentionally unaffected for the default-off visual checkpoint. No historical cleanup deferred. No final independent review/completion gate or production integration before owner visual selection. Unrelated five dirty build-guide files preserved.

Gap-roster session cleanup verified: target simulator shut down, no booted devices, Simulator app closed.

2026-12-03 initial seat run: native build passed; test stopped because board accessibility bounds included the translated scene child (maxY696) while the actual ocean ends at688. Native hierarchy/screenshot, xcresult and log inspected. This is a measurement-contract issue exposed by the 10pt island offset. User then clarified exact device-centered ocean/board. Actual painted ocean bounds remain x19.7,y249.3,w362.7,h438.7: center (201,468.7) versus 402×874 device center (201,437). Replace island shift with centered-ocean composition and dedicated frame probe, preserve hand and ocean dimensions, compact shared-pile controls with 44pt targets. This is a sourced user contract amendment, not exploratory validation scope growth.

2026-12-03 centered revision build passed. `output/player-seats-centered-preview/results/testPlayerSeatsPreview.xcresult` failed at MessagesExtensionDesignSliceUITests.swift:6394 entering the selected Messages conversation, before drawer/game navigation. xcresult, failure hierarchy/attachments, runner log and simulator still inspected: screen remains the Messages conversation list. No centered game screenshot or device-center measurement exists from this attempt. Classify as harness entry failure, not evidence of a centered-layout defect. The locked initial-plus-one-correction budget is exhausted; stop without another run or harness/product scope expansion. SEAT-002 remains blocked.

The earlier actual game capture is retained at `output/player-seats-preview/review/seats-before-centering.png`, explicitly before the centering correction. It demonstrates flat seat artwork only; it cannot validate current viewport position, compact public controls, or interaction paths. Current source targets a 32pt upward move with unchanged viewport/hand dimensions, but this is not a verified native result.

Layout detector, diff check and doc-freshness passed. QA and active plan updated; PRODUCT, DESIGN, specs, decisions, architecture and README intentionally unchanged for the default-off, unapproved candidate. No historical cleanup deferred. Native seat/centering validation remains incomplete; no final independent review/completion gate or production integration run. Preserve and push this as an unverified preview checkpoint, not a validated slice. Unrelated five dirty build-guide files remain untouched.

Seat/centering session cleanup verified: target simulator shut down, no booted devices, Simulator app closed.
