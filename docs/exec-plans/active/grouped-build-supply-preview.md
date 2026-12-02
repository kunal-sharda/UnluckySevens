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

## Validation and Outcome
Initial native build passed; first capture route stopped on its open-spread assertion. Inspected xcresult, runner log, failure screenshot and exported AX hierarchy: the Build choices are visible and functional, but the parent buildSpread identifier is replaced by the outer actionSpread identifier. The actual Road choice is exposed as `uls.physicalProps.build.buildRoad`; Hand is `uls.physicalProps.hand`. Correct those two test selectors only, then use the single allowed focused rerun. Failed bundle `output/build-supply-preview` is diagnostic, not final proof. No visual correction or product-scope expansion.

PRODUCT, DESIGN, decisions, UI flows and architecture intentionally unchanged at this preview checkpoint. QA documents the capture entry. No historical cleanup required.

The focused correction passed in `output/build-supply-preview-correction/results/testGroupedBuildSupplyPreview.xcresult`. Both actual native attachments were inspected and copied unchanged to `review/resting.png` and `review/open.png`. Settlement/city retain distinct outlines and group coherently at the resting size; the road can read as a plinth/underline, a useful next owner-judgment question. Open Build puts away the grouped artwork and retains its label/close target; the resulting empty anchor is visible in the comparison and remains subject to owner judgment. No unfold/matched-motion claim is made.

The native route proves minimum Build target size, open/close, unchanged board and Hand frames, and unchanged publication evidence. Doc freshness and whitespace checks passed; the markup detector returned no findings but is not native UX proof. QA and this active plan changed; production visual/product owner docs are deliberately unchanged. No completion gate or final independent review is run while SUPPLY-003 is pending. The task simulator was shut down and Simulator app closed; cleanup verified. Preserve unrelated Build Costs edits and older lobby verification gaps.
