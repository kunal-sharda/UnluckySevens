# Lobby robber rim hops

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: Owner limited the route to the straight top edge after the [5896 lobby](5896-edition.md) landed. Preserve the approved board and controls. This supersedes the full perimeter route. The older tabletop integration plan has separate historical validation gaps.

## Scope and proof lock
Make two short, low hops along the available wood before each crossing, then alternate two landings with one jump over the measured top name. Scale the flight to the rendered tag. Reverse before the corner cuts. Clear an empty plus without landing. Use the active production view, isolate motion from board updates and leave input and game state alone. Verify geometry with LobbyRobberRouteTests on iPhone 17, and one Messages motion catalog with occupied and empty top recordings at verified default Large, matching hashes and hit checks. Inspect both recordings and policy bindings. One initial run and at most two diagnosed retries per route. Fresh product UX, behavioral and constraint reviews, owner docs, scoped diff, doc freshness and standard completion gate on a clean worktree to preserve unrelated local workbench files.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| TOP-001 | mechanical | owner | Two short wood hops precede each crossing. Both directions stay on top, sometimes land on the tag and sometimes clear it, adapting to name size | Geometry tests and anchor inspection | report:slower-timing-and-geometry-tests | pass | Supersedes RIM-001 |
| TOP-002 | observable | owner | Filled and open top seat crossings clear the label and keep controls usable | Messages recordings and hit checks | report:bc153833-both-routes-and-editor | pass | Supersedes RIM-002 |
| TOP-003 | judgment | DESIGN | Slower hops with planted feet and motion guards | Source and motion review | report:bc153833-recording-and-motion-guards | pass | Supersedes RIM-003 |
<!-- verification-contract:end -->

<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:slower-timing-full-and-solo-motion-audit |
| behavioral | yes | pass | report:slower-timing-routes-and-editor |
| product-ux | yes | pass | report:slower-wood-and-tag-frame-review |
<!-- fresh-review:end -->

## Superseded perimeter evidence
Inspected the tabletop, 10-point wooden rim, masked piece geometry and name layouts. The previous timeline ran on a straight line above the table.

Attempt one ended at the name editor. The failure still shows the alert and the harness looked for a field identifier absent in the hierarchy. Use the same alert lookup as the integrated lobby test. The recording also demonstrated that both decorations remained still with the new direct scene-phase check, including the edition shimmer. Add shimmer motion to the same recording inspection. Reviewed the Apple scenePhase and onAppear symbol pages (JS shell only). Restore the prior local lobby visibility behavior, using appearance and subsequent scene changes for both timeline guards. No host-level workaround. Hold longer around the captured circuit to allow for simulator recording timing drift.

Attempt two passed the catalog and name editor checks with matched dff2f0de at Large. Motion inspection found a production defect during side-tag departure and approach. In the right-side descent the piece briefly overlapped the first letters. Amend RIM-001 with sampled side-tag clearance in the same geometry test and route around the inner tag edges. Reinspect both video circuits on the last allowed catalog attempt. No broader change to lobby layout.

First geometry run identified intersections just after takeoff at the largest test width. The fixed 43-point height cap allowed the descent to start before the sideways motion cleared the tag. Tie side ascent to elevation change and delay the horizontal return for smaller boards. Sample the smallest width too.

The second focused test run passed the 48 combinations and 99 side approach samples per applicable flight. Final catalog attempt passed at default Large on iPhone 17 with matching bb9d502c hashes. Reviewed the occupied and empty top recordings, both side-tag sequences at 12 fps and moving edition highlight. Both editors opened and cancelled. Product UX review passed the circuits and side closeups. Updated DESIGN, UI flows and QA only. Gameplay rules, architecture and protocol are unchanged.

Behavioral reviewer passed the geometry, editor and route checks. Motion policies were inspected in source. Simulator deleted and Simulator closed. Scoped diff and doc freshness passed.

Fresh constraint audit passed RIM-001 through RIM-003. The standard completion gate passed in the clean worktree on c99f4b5 using the existing ignored QA evidence. The temporary worktree was removed.


## Top edge revision
Direct, standard. Owner specified the top run only, with turnarounds before the corners. Scope and evidence above are locked before this revision. Preserve board, seating, gesture and visibility behavior.

Top-edge geometry passed on the first run. First catalog attempt timed out waiting for the expanded host canvas before named attachments. The failure screenshot already shows the expanded lobby with the robber on the top tag. Retry unchanged on the initialized phone.

Second catalog run passed on iPhone 17 with default Large and matching 89880be3 hashes. Inspected the full and solo clips and 4 fps samples of the top strip. The piece lands on wood, clears the corner cuts and either lands on the occupied name or clears the plus. Both name editor checks passed. Only the top guest emits an anchor. The route test samples both directions at five widths and guards the whole base against the corner cuts. Motion preferences, visibility and accessibility verified by source. Updated DESIGN, UI flows and QA. No gameplay, architecture or protocol changes.

Product UX and behavioral reviewers passed the top edge route, editor checks and motion guards. Simulator removed and Simulator app closed.

Fresh constraint audit passed TOP-001 through TOP-003. Standard completion gate passed against 90a722d in the clean worktree with existing QA evidence. Removed temporary checkout.

## Shorter steps
Owner requests two smaller hops on the wood before jumping onto the name. Standard, direct. Retain the existing proof set and retry limits for the revised cadence with explicit short-hop count, height and duration checks across the same five board widths. This supersedes the single approach jump. No game or interaction changes.

First focused unit and catalog runs passed. The route test checks two shorter and lower wood steps before each crossing, loop continuity and clearance in both directions at five widths. Both Messages recordings at verified Large and matching 1cbd08f5 hashes showed short approaches, planted feet on the wood, a landing on the top name or clearance over the empty plus. Inspected six frames per second and the full screens. Name editing remained available. Updated DESIGN, UI flows and QA. Architecture, protocol and gameplay remain unchanged.

Behavioral and product UX reviews passed all three constraints. Motion settings were verified by source inspection only. The temporary simulator was removed and Simulator closed.

Fresh constraint audit passed TOP-001 through TOP-003 for short hops. The standard completion gate passed on 068ed72 in a clean detached checkout with the existing QA evidence. Removed temporary checkout.

## Occasional jumps over the name
Owner asks to keep normal hops while sometimes jumping over the tag and adapting to its size. Standard, direct. Keep the same proof set and retry budget. Test a full repeating cycle in both directions at five board sizes with an empty seat and short, wide and taller tags. Check dynamic clearance and timing, and record both kinds of occupied crossings plus the open plus in the existing Messages harness. Top tag hugs short names within the prior width cap. Other stations unchanged.

First geometry test caught two clear jumps in a row because reversing the three-pass sequence reversed the cadence too. Reverse each path independently and retain landing, landing, clear in both directions. Rerun unchanged tests.

Second focused test run passed both geometry tests. The first Messages catalog run passed at verified Large with matching 20ad63c5 hashes on iPhone 17. Reviewed full and solo recording samples, editor checks, the full-screen video and GIF frames. Both moves appeared in both directions and the empty plus remained clear. Product UX passed. Actual capture uses Maya and the empty seat. Tests cover additional widths and heights. Motion guards checked in source. Updated DESIGN, UI flows and QA. No changes to gameplay, architecture or protocol.

Fresh behavioral and constraint reviews passed TOP-001 through TOP-003. Simulator removed and Simulator app closed.

The standard completion gate passed on abeeb69 in a clean detached checkout using the existing QA evidence. Temporary checkout removed.

## Final pace
Direct, standard. Owner requested slower motion to finish. Use 75% of the previous speed for the full route, preserving landing locations and rhythm. Reuse the locked proof set and retry budget above, with timing assertions and a longer capture for a full cycle. No changes to edition shimmer or game logic.

All three unit tests and the first Messages catalog passed at verified Large on iPhone 17 with matching bc153833 hashes. Inspected the full video, GIF and open seat frames. Times scale equally for all four hop types while the six-pass path stays intact. Both editor checks passed. Updated DESIGN for pace. UI flows, QA procedures, architecture and gameplay are unchanged.

Behavioral and product UX reviews passed all three constraints. Motion settings checked in source. The temporary simulator was removed and Simulator closed.

Fresh constraint audit passed TOP-001 through TOP-003. Standard completion gate passed on 95decc8 in a clean detached checkout using existing QA evidence. Removed the temporary checkout.
