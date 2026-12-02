# Grouped Build supply visual checkpoint

## Purpose and Outcome
Show the user the proposed compact settlement/city/road composition in the actual phone turn rail before iterating. The user supports the overall direction but wants to judge whether the objects look cohesive, with restrained flat artwork rather than elaborate shading.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Exact proof: one opt-in DEBUG iPhone fixture route, two native captures (resting supply and opened Build). Verify 44pt Build target, open/close behavior, no publication and stable board/Hand frames. Initial attempt plus one diagnosed correction. Maximum two visual feedback rounds; this is round one.
- Use the canonical screenshot runner and its `bash ./scripts/gen.sh` generation. No broader device, accessibility, motion, release or multiplayer acceptance.

## Context and Boundaries
Continues the critique in [setup comparison](setup-build-chooser-preview.md). Preserve current production defaults, canonical piece geometry, board/ocean pan/zoom, Core rules and all unrelated build-guide edits. This is a visual prototype of the compact Build supply and its expanded endpoint, not the broader Hand/waiting/setup redesign or a completed unfolding animation. Retain the existing Build label as the close target while the compact artwork is put away in the open state, avoiding a duplicate settlement launcher. No generated art, new shadows, tray or material background.

## Plan of Work
1. Compose native city, settlement and road in one small DEBUG prop; gate behind an explicit UX Lab flag.
2. Capture resting/open states through one bounded XCUITest route and inspect the actual images.
3. Show the result, record any weaknesses, commit/push the scoped preview, clean up simulator, and await owner judgment.

## Approval Gate
The user owns visual selection. Stop after showing the comparison; no production integration, fresh final review or completion gate while direction is pending. Do not spend the next feedback round without user direction.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| SUPPLY-001 | mechanical | user | Default-off DEBUG preview, existing piece geometry and flat styling, production behavior retained | Diff and canonical build | report:build-supply-preview-correction-build; report:source-diff | pass | Opt-in UX Lab flag; existing piece renderer and default production branch preserved |
| SUPPLY-002 | observable | user; QA | Two inspected native states, usable Build target, stable board/Hand, no publication from opening | Focused capture route | report:build-supply-preview-correction; report:two-native-images-inspected | pass | Corrected route passed target, toggle, frame and publication assertions |
| SUPPLY-003 | judgment | user | Group reads cohesively at actual size without excessive shading | Owner comparison | report:pending | pending | User selects after capture |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | no | not-applicable | Deferred until owner-approved integration |
| product-ux | no | not-applicable | User owns this visual checkpoint |
<!-- fresh-review:end -->

## Living Record
2026-12-01: Scope and proof locked before implementation. Road binds the base; settlement sits forward/left, city behind/right; all share player color. Existing light contact shadows are retained, with no new shading layers.

2026-12-01 owner feedback: disappearing compact artwork is liked, but the open state needs an explicit put-away affordance. The compact supply symbol itself is not selected; the user requested an agent-led search for real app/design references before another iteration. SUPPLY-003 remains pending. Research and proposed return-control treatment do not consume a new native capture round or authorize production integration. Keep shading restrained and use reference compositions to improve the silhouette, overlap and visual grouping.

Reference research used the requested cheap agent `/root/grouped_piece_references`, web image search and parent browser inspection of the original images. Useful composition examples: [flat card fan/pawn/dice illustration](https://www.flaticon.es/icono-gratis/juegos-de-mesa_1587077), [Good Ware outlined card/pawn/die icon](https://www.freepik.com/icon/board-game_3430778), and [Board Games app listing with chips/die icon](https://www.aiting.com/board-games/cat.minkusoft.jocstauler). The first two are stock design references, not shipped app interaction evidence; the third is a third-party app listing. The [Carcassonne remaining-tiles screenshot](https://interfaceingame.com/games/carcassonne-tiles-tactics/) is a real inventory UI but less relevant to a compact Build symbol. No source establishes a put-away interaction. No external binary assets were downloaded or added to the repository.

Proposed next direction (not yet implemented/selected): change the remaining Build label to `Put away` plus a downward chevron in the same anchor while open, so it explicitly closes the spread and restores the compact supply. A collapse action should preserve the same local-state semantics as the current Build toggle; it must not undo a committed placement. For the compact composition, the current upright buildings on a horizontal road read as a skyline/plinth. Borrow shallow overlap, a small difference in angle and a clear dominant silhouette from the references; keep the native flat piece shapes, player color and restrained shading. References inform arrangement, not a wholesale style replacement.

Follow-up research: the user requested actual board games and their adaptations instead of generic icons. Parent visually inspected original images in the browser: [physical CATAN components from publisher Devir](https://empresas.devir.com.br/Catan), [CATAN Universe official media](https://catanuniverse.com/en/media/) (image `2020/06/1.png` shows same-color spare structures/roads organized beside the board), [Colonist press screenshot](https://colonist.io/press-kit) (separate road/settlement/city controls with counts), [Everdell publisher screenshot](https://www.direwolfdigital.com/everdell/) (separate personal hand, public cards and resource summaries), and an [older Ticket to Ride app screenshot](https://www.pockettactics.com/wp-content/sites/pockettactics/2020/03/ticket-to-ride-mobile-1.jpg) with a visible Done button beside the player's area. The requested retrieval agent contributed Carcassonne inventory and Ticket to Ride candidates; the selected Ticket image was then independently visually inspected by the parent. These are source screenshots, not hands-on tests or proof of a collapse gesture. No remote media was downloaded or committed.

These examples favor organized supplies and distinct contents over a fused emblem: proximity, common player color and consistent placement do the grouping. Prospective refinement is a miniature arrangement of individually readable pieces with small gaps/shallow overlap, retaining the owner's liked disappearance and explicit Put away return control. The previous mixed stock icons are secondary composition studies, not the main product references. No further native iteration or production change in this research slice. This plan records the findings; product/design owner docs remain unchanged. Doc freshness and whitespace checks passed; no runtime tests or simulator work were needed.

## Validation and Outcome
Initial native build passed; first capture route stopped on its open-spread assertion. Inspected xcresult, runner log, failure screenshot and exported AX hierarchy: the Build choices are visible and functional, but the parent buildSpread identifier is replaced by the outer actionSpread identifier. The actual Road choice is exposed as `uls.physicalProps.build.buildRoad`; Hand is `uls.physicalProps.hand`. Correct those two test selectors only, then use the single allowed focused rerun. Failed bundle `output/build-supply-preview` is diagnostic, not final proof. No visual correction or product-scope expansion.

PRODUCT, DESIGN, decisions, UI flows and architecture intentionally unchanged at this preview checkpoint. QA documents the capture entry. No historical cleanup required.

The focused correction passed in `output/build-supply-preview-correction/results/testGroupedBuildSupplyPreview.xcresult`. Both actual native attachments were inspected and copied unchanged to `review/resting.png` and `review/open.png`. Settlement/city retain distinct outlines and group coherently at the resting size; the road can read as a plinth/underline, a useful next owner-judgment question. Open Build puts away the grouped artwork and retains its label/close target; the resulting empty anchor is visible in the comparison and remains subject to owner judgment. No unfold/matched-motion claim is made.

The native route proves minimum Build target size, open/close, unchanged board and Hand frames, and unchanged publication evidence. Doc freshness and whitespace checks passed; the markup detector returned no findings but is not native UX proof. QA and this active plan changed; production visual/product owner docs are deliberately unchanged. No completion gate or final independent review is run while SUPPLY-003 is pending. The task simulator was shut down and Simulator app closed; cleanup verified. Preserve unrelated Build Costs edits and older lobby verification gaps.
