# Player strip and collapsible tool mat preview

> The [beta cleanup](beta-dead-code-audit.md) retired the unused mat view after the original rail was removed. Earlier captures document the prototype. The remaining playerToolMat flag controls layout only.

## Purpose and Outcome
Owner requested the combined direction discussed in chat: player awareness and End turn at the top, the existing playable ocean unchanged, and a flat bottom tool mat that can tuck away while Hand or Build uses the recovered area. Continue the visual checkpoint from [grouped supply](grouped-build-supply-preview.md), not production integration.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: The owner judges layout and behavior through a native preview before integration.
- Default-off DEBUG flag, canonical post-roll fixture, one iPhone route and three captures: tools stored, Hand open/mat tucked, Build open/mat tucked.
- Exact proof: same board frame across states; native public player names/colors/current-player indicator; players route opens/closes; End relocated and opens existing confirmation/cancel without publication; at least 44pt targets for tools, mat handle, put-away, player strip and End; mat manual show/hide, Hand/Build open/put-away, original props restored; expanded action well receives recovered rail height. Source review proves canonical data/callbacks, board budgeting, flat styling and DEBUG opt-in. Trade keeps its existing chooser/return route and expanded mat in this first composition; no nested Trade redesign.
- Initial attempt plus one diagnosed correction only. No extra screenshots beyond three per round, no broader device/phase/motion acceptance, no turn commit, no productionization or fresh final review before owner approval.

## Spatial Thesis and Boundaries
Board leads, top identifies whose turn and players, bottom contains personal tools. Player strip has real header allocation (84pt total); the ocean retains its original size and moves down into existing clearance above the action contents. Board budgeting remains on original metrics. Flat felt mat groups actual props with printed labels and one thin edge, no perspective or new shadows. Opening Hand/Build tucks the mat to a small lift handle and gives its reserved height to the action well; a separate down arrow puts contents away and restores the mat. The visual handle retains a 44pt target. Existing motion policy controls state transitions. End is a compact text action beside Your turn; player strip opens existing details. Preserve unrelated Build Costs edits, rules, transport and gameplay publication behavior.

## Plan of Work
1. Add isolated header/mat/action-wrapper preview views and opt-in wiring.
2. Run the bounded native route, inspect three actual captures, fix one diagnosed issue if needed.
3. Record evidence, commit/push scoped preview, clean up simulator, show images and stop for owner feedback.

## Approval Gate
Owner selection of this combined composition is pending. Stop at the native comparison; no fresh final review or completion gate until approved integration.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| MAT-001 | mechanical | user | Default-off DEBUG, actual player/prop data, original callbacks and fixed board budget | Canonical build and source review | report:player-tool-mat-correction-build; report:source-review | pass | Default-off DEBUG flag, canonical public player models, native props and original action callbacks |
| MAT-002 | observable | user | Flat mat tucks, opens, puts away and restores props; recovered area belongs to actions; board stays fixed; 44pt controls | Three native captures and focused route | report:player-tool-mat-correction; report:native-attachment-render-discrepancy | pending | All native geometry/toggle/target checks pass, but island rendering in the three XCTest attachments is blank; final simctl capture renders it. Open-state full-board visual evidence remains unverified |
| MAT-003 | observable | user | Players visible and details accessible; End by status retains confirmation/cancel, sends nothing | Focused route and native images | report:player-tool-mat-correction; report:stored-live-native-image | pass | Player details and End confirmation/cancel pass with no publication; player row is visibly within shell and End beside status |
| MAT-004 | judgment | user | Combined arrangement is clear and cohesive | Owner review | report:pending | pending | Visual checkpoint |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | Deferred until owner-approved integration |
| product-ux | no | not-applicable | Owner is visual authority |
<!-- fresh-review:end -->

## Living Record
2026-12-02: Owner rejected this composition (disconnected header, shifted landscape, outlined mat and confusing arrows). Do not productionize. Follow-up direction and proof now live in [persistent hand and available builds](persistent-hand-build-preview.md). Preserve this candidate and its limitations as historical comparison evidence.
2026-12-02 corrected route: `output/player-tool-mat-correction/results/testPlayerStripToolMatPreview.xcresult` passed all contracted interaction and geometry assertions: stored/tuck/show, Hand/Build put-away and restore, 44pt controls, action well grows from 72 to 108pt, fixed board and End frames across states, content below the ocean/above the handle, player details, End confirmation/cancel and no publication. All three exported native images were inspected. They expose a capture/render discrepancy: the ocean bounds are present but island content is absent from XCTest attachments, while the runner's final `simctl` still after returning from player details shows the island correctly. This does not establish whether capture or transient renderer presentation caused it. Preserve both raw sets; do not claim full open-state board rendering acceptance. `review/stored-live.png` is an unchanged copy of that final native still; Hand/Build detail crops come from their actual attachments and show controls only. No compositing or generated images. MAT-002 remains pending for full-board evidence; the correction budget is exhausted, so no further rerun/polish is attempted at this owner checkpoint.

Source follow-up before integration: the dedicated put-away button restores the mat; toggling an already-selected Build from a manually reopened mat currently closes the spread and tucks the mat. Align that secondary path with the selected put-away rule before productionization. Trade intentionally retains its original expanded-mat chooser in this comparison. These are preview limitations, not accepted production behavior.

Source/diff review confirms board dimensions/budget preserved, origin lowered 44pt for the real player header, native data and callbacks, flat mat without perspective or new shadows, and existing motion policy. Layout detector and `git diff --check` passed. QA owns the new harness entry; both active plans record continuation/evidence. PRODUCT, DESIGN, product specs, decisions and architecture intentionally unchanged because direction is not approved. No historical cleanup deferred. `make doc-freshness` passed. Task simulator shut down and Simulator app closure verified. Fresh review and completion gate remain deferred at the visual approval gate. Preserve the scoped preview commit on beta-1.2 without claiming full validation.
2026-12-02 initial attempt: canonical build passed. Native route reached the first stored-tools capture, proved manual tuck/show and Hand open, then failed an assertion measuring the child-union AX bounds (`uls.preview.toolArea`, 59.5pt) instead of the actual action well. Exported AX shows `uls.turn.actionWell` is already 108pt; the ordinary well is 72pt. Inspected xcresult, runner log, AX hierarchy, stored attachment and failure still. Native visual inspection also shows the player row clipped by the existing host/shell boundary; no undocumented-platform claim or repo-wide workaround. Bounded correction: allocate the header's true 84pt height instead of drawing above a 40pt frame, keeping board dimensions/budget unchanged and shifting its origin down 44pt into existing clearance. Use the existing action-well geometry marker in the test; verify player row lies within the shell and Hand/Build content remains below the board. Same three-state proof set; initial bundle is diagnostic. This uses the only correction attempt.
2026-12-02: Scope and proof locked before implementation. Source evidence: shell header 40pt, original rail 56–62pt, action well 72–76pt. Existing native shell begins below an unused host/header gap; a 44pt player row above the header will be inspected for host clearance. Keep board calculation on original metrics; expand only action content when the mat is tucked. Target-only simulator DECD82B7-69B6-4343-B201-01797C544C6A, canonical screenshot catalog runner. Production owner docs remain unaffected until selection; QA will own the new preview route.
