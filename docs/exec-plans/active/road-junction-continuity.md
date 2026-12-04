# Road junction continuity

## Purpose and Outcome
At a shared board vertex, two roads belonging to the same player must read as a connected pair above an incident different-player road. The current independent segment draw order creates a dark cap/seam and can put the third color over that pair. Correct the local rendering without changing road ownership, connectivity rules, interaction targets or camera behavior.

## Execution Settings
- Validation profile: `lightweight`
- Delivery posture: `direct`
- Rationale: narrow deterministic presentation bug explicitly requested by the owner; no competing product direction or rules, protocol, dependency or gameplay change.
- Proof locked before implementation: targeted GameBoardSceneTests covering all three pair orientations, input-order independence, opposite majority owners at neighboring junctions, no matching pair, local geometry and structure layering; native four-player corner-tab capture includes the reported junction. One initial build/test/capture attempt and at most one diagnosed correction. Reuse the native run shared with the separately checkpointed seating preview; never infer expansion gameplay from its extra summaries.
- Run diff/doc-freshness and this plan's completion gate after proof. No broad test suites unless a demonstrated defect or sourced contract gap requires amendment.

## Plan of Work
1. Build a presentation-only local same-owner junction path and layer it above ordinary roads, below structures.
2. Run focused scene tests and inspect the real reported junction in the canonical native screenshot; verify input ordering cannot change the selected pair.
3. Record evidence, update DESIGN/QA owner facts, commit/push the coherent fix, and run the lightweight completion gate. Seating preview retains its own approval gate.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| ROADJOIN-001 | mechanical | user screenshot/request | Each exactly-two same-owner branch pair is joined locally independent of input order; opposite junction priorities coexist; unmatched colors unchanged | Focused scene tests/source | report:road-junction-unit-final | pass | 22/22 scene tests pass; all orientations/reverse ordering, neighboring opposite priorities and unmatched-owner cases covered; presentation only |
| ROADJOIN-002 | observable | user screenshot/request | Reported red pair reads continuously above blue; overlay remains local and below structures; stable native board | Scene graph/geometry checks and real native capture | report:corner-tabs-road-final; report:road-junction-unit-final | pass | Final three/four native captures and junction crop inspected: red pair continuous above blue without seam; local bounds, all road layers below join, structures above join and cache invalidation pass |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | no | not-applicable | Optional for narrowly scoped lightweight contract |
| product-ux | no | not-applicable | Explicit continuity correction; native inspection against supplied reference, no new visual language or flow |
<!-- fresh-review:end -->

## Living Record
Implementation and scoped proof passed. Preserve unrelated build-guide work and the seating preview's independent approval boundary.

Initial focused suite: 21/22 pass; the only failure compared two UIColor objects with equal printed RGBA using object equality. xcresult summary and runner log inspected; use the existing component-wise `XCTAssertColor` helper. During the same bounded correction, source review found that join z51 plus outline z-1 ties an ordinary road's z50 fill. Make the local join z52 and assert its lowest child layer exceeds the highest ordinary road layer, while remaining below structures at z60. This closes the existing all-layers-above-third-road constraint, not new scope. Re-run the focused suite once; native screenshots remain the planned observable check.

Corrected scene suite passed 22/22 (`output/road-junction-unit-corrected.xcresult`). First native visual inspection (`output/corner-tabs-road-joins`, three-player attachment) proves majority continuity but exposes an actual rendering defect: the duplicate join shadow is translated 0.75pt beyond its butt endpoint, creating a short dark seam on the existing straight road. User updated before correction. Preserve the original full-road shadow and omit only the duplicate local-join shadow; add a scene assertion for that ownership of shading. This is the first visual correction within the seating catalog's initial-plus-one visual budget, separate from its prior numeric-color unit-test correction. Re-run the same focused scene suite for this demonstrated production defect, then one final three/four/six native round. No further visual correction/retry beyond that round; no new feature scope.

Final proof scope clarification: the shadow correction changes only shared road rendering. Retain the initial clean three/four/six seating-route results for their unchanged layout constraints; repeat the focused scene suite and native three/four captures for final visible road evidence. The unchanged six-seat geometry does not need a duplicate cold run. The second native round therefore uses the first two entries of the same refinement catalog (`/tmp/ui-corner-tabs-road-final.txt`) and remains the final visual round.

Final evidence: `output/road-junction-unit-final.xcresult` passed 22/22 tests. `output/corner-tabs-road-final/results/` contains clean three- and four-player native routes. Both images and the derived unretouched junction crop were inspected: two red roads form a continuous bend above the blue branch, with no duplicate endpoint shadow. Original road shading remains, structures sit above the join, and no Core/transport/camera code changed. Native four-player details/gesture smoke preserves mount/board/hand/Bank and publication evidence. DESIGN owns the visual continuity rule; QA owns the focused evidence lane. PRODUCT/specs/architecture/decisions/README intentionally unaffected; no historical cleanup deferred. Optional fresh review not invoked for this lightweight direct mechanical correction. Seating remains an independent checkpoint. Final completion-gate result and cleanup recorded below.

Delivery validation: final scene suite 22/22 and native catalogs pass; scoped source/layout/diff/doc-freshness checks pass. The road plan's completion contract passes, but the repository-wide completion gate is blocked by pre-existing schema errors in `player-strip-tool-mat-preview.md`, `grouped-build-supply-preview.md`, and `setup-build-chooser-preview.md`, plus unowned local workbench residue `ipad/stamp-originals.zip`, `ipad/tree-and-road.png`, `ipad/tree-and-road.pdf`, and `ipad/stamps-and-drawing-ideas.zip`. Do not alter/delete those unrelated files to force the gate green. Current seating metadata was normalized to the exact schema with required auditor pending until its owner approval gate; that review is not run now. No repository-wide completion claim. Task simulator shutdown and Simulator app cleanup verified; five unrelated build-guide edits preserved.
