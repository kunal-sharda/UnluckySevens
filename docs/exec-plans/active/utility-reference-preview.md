# Approved Settings, Rules and Help integration

## Purpose and Outcome
Ship the user-approved paper Settings, expandable Rules and Help flow through ordinary lobby/game Settings. Recovery says “Resend the previous game update to continue.” Remove the extra reassurance and standalone Strategy destination; retain embedded tutorial teaching.

## Execution Settings
- Validation profile: `standard`
- Rationale: production UI and navigation changes.
- Delivery posture: `direct`
- Posture rationale: user approved the shown candidate and explicitly requested wiring on 2026-12-01.
- Scope: utility surfaces and affected navigation tests only. Preserve gameplay/transport semantics and unrelated dirty build-guide work.
- Locked proof: canonical iPhone harness `scripts/ui-screenshot-catalog-utility-integration.txt` for ordinary ready-lobby utility navigation plus `testGameplaySettingsOpensOverTheLiveTable`; both preview flags absent. Capture Settings, Rules and revised recovery. A separate `scripts/ui-screenshot-catalog-utility-accessibility.txt` route at accessibility-medium checks scroll reachability and captures the same three surfaces. Source checks preserve rule/cost wording, real preference bindings, resend gate/callback and tutorial teaching. Existing affected catalog expectations are updated, without running unrelated catalogs. Run doc-freshness, whitespace, one fresh constraint/product-UX/behavioral review and standard completion gate. Initial capture plus at most one diagnosed correction per route. No new engine/transport, physical multiplayer, distribution or iPad acceptance claims.

## Context and Boundaries
[DESIGN](../../../DESIGN.md) owns paper utility style; [UI flows](../../product-specs/ui-flows.md) owns Settings/Help navigation; [QA](../../quality/qa.md) owns validation. Preserve individual-tip settings and report bodies. The accepted lobby remains a separate preview: this slice promotes utilities only. No send, export or clear during capture. Disabled recovery remains governed by the unchanged canonical capability gate.

## Plan of Work
1. Promote paper utilities without DEBUG selection; remove dead legacy utility paths and standalone Strategy hook, preserving tutorial rendering.
2. Apply requested recovery copy and update affected harness expectations/owner docs.
3. Run contracted native captures, inspect results, obtain fresh review, run completion gate and commit/push.

## Approval Gate
Passed: user said “this looks good wire it up” with the exact recovery-copy correction on 2026-12-01. No further visual approval required for this settled integration.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| UTIL-001 | mechanical | user; existing contracts | Paper utilities available without DEBUG flag; Strategy link absent; Rules/costs, preferences, resend gate and tutorial teaching preserved | Source diff and canonical build | file:MessagesExtension/Sources/Features/Utilities/AppSettingsView.swift; artifact:output/utility-integration; artifact:DerivedData/LobbyTabletopPreview/Logs/Build | pass | Flag removed, canonical build/runtime passed; exact rule/cost and tutorial comparisons; unchanged real gates/bindings; final tint correction compiled by separate canonical make build after unrelated audit blocked gate |
| UTIL-002 | observable | user; UI flows | Normal lobby and gameplay Settings reach approved flow, tips/report/back navigation and revised recovery; AX-size scroll reachability | Two scoped catalogs and inspected captures | artifact:output/utility-integration; artifact:output/utility-accessibility-correction | pass | Normal utility/live-game routes passed first attempt; corrected AX route passed within budget; all six final images inspected by parent and reviewer |
| UTIL-003 | judgment | user | Approved appearance and requested recovery copy retained | User approval and product-UX review of final captures | report:user-approval-2026-12-01 | pass | User explicitly approved wiring; final fidelity reviewed before completion |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:utility_fresh_review-2026-12-01; artifact:output/utility-integration; artifact:output/utility-accessibility-correction |
| product-ux | yes | pass | report:utility_fresh_review-2026-12-01; artifact:output/utility-integration; artifact:output/utility-accessibility-correction |
| behavioral | yes | pass | report:utility_fresh_review-2026-12-01; file:MessagesExtension/Sources/Features/Lobby/LobbyDriverViewModel.swift |
<!-- fresh-review:end -->

## Living Record
2026-12-01: visual gate approved. Promoting utilities only; lobby remains separately checkpointed. Recovery copy is user-authored. Production owner docs now need the paper treatment, expandable Rules and Help navigation. No protocol changes.

## Integration Evidence
Canonical build passed. `testUtilitySettingsIntegration` passed first attempt with both preview flags absent; inspected Settings `1576716E-0CF0-4FC7-B6EA-3BBF4A7643AF.png`, Rules `DF4AB0FC-4E5A-4C57-B5FB-DFF34149ED5E.png` and recovery `020A1967-E7F3-491D-B6E5-376046AFAD13.png` under `output/utility-integration/attachments/testUtilitySettingsIntegration/`. Approved styling and requested copy fit without clipping. Source comparison confirms all Rules/build-cost strings unchanged and embedded tutorial card exactly matches pre-experiment production source at `c4a1c88`. Actual canonical resend gate and callback remain unchanged. Normal gameplay overlay proof also passed. Corrected larger-text proof and all fresh reviews passed; the final canonical build passed; overall completion gate is blocked by unrelated audit findings.

The normal catalog also passed the live-game overlay journey. Initial AX catalog passed navigation, and all three images were inspected. Settings fact values broke midword in three narrow columns at accessibility-medium; the one diagnosed correction stacks facts only for accessibility sizes. Rules and recovery remain unchanged. Corrected AX proof goes to `output/utility-accessibility-correction`; normal-size evidence remains applicable because its layout branch is unchanged. No extra journey or scope was added.

Source boundary review found the new parent green tint would leak into unchanged dark Tutorial Tips/Report destinations (contrast 1.75:1/1.46:1 versus original gold 6.13:1/5.12:1 on felt/feltRaised). Explicit per-destination gold tint restores their prior appearance without changing their bodies, controls or handlers. This closes the existing preserved-destination/contrast constraint; final standard build passed with this two-modifier correction. Captured paper surfaces and their navigation behavior are unaffected.

Corrected AX route passed within its locked two-attempt ceiling. Parent and fresh reviewer inspected Settings `5237CD4C-1ECF-4781-891B-A9A8B182517E.png`, Rules `F06DBC3C-5260-417D-9B40-4EFDE6EEDC49.png`, recovery `18FFC62D-1697-48EF-B5E8-052A5FB51397.png` in `output/utility-accessibility-correction/attachments/testUtilitySettingsAccessibility/`; values now fit without midword breaks and lower navigation is reachable by scrolling. Both final catalogs retain matching built/installed hashes and omit utility/lobby preview flags. No send/export/clear ran.

Fresh reviewer `utility_fresh_review` independently opened source, owner docs, build metadata, raw manifests/launch plists/xcresult summaries and all six final PNGs. Constraint-auditor, product-UX and behavioral verdicts are pass, with no unresolved findings. It confirmed the unchanged rule/cost strings, exact original embedded Strategy source, actual resend gate and preference storage. Final destination-local tint modifiers were source-reviewed as restoration of the previous contrast; the separate canonical final build compiled them successfully.

Doc freshness: updated DESIGN, decisions, UI flows, QA and this plan. PRODUCT, README, architecture, MVP rules/protocol contracts and historical/reference docs are intentionally unaffected; no historical cleanup is required. Task simulator shutdown and absence of booted simulators/Simulator GUI verified. Initial completion gate stopped at plan parsing because its profile line included an inline rationale; moved rationale to the required standalone `Rationale` field to match the schema, with no profile/contract change. After these schema-format corrections, the selected plan contract passed. The repository audit then blocked the gate on existing issues outside this slice: `lobby-tabletop-preview.md` lacks a Rationale field; its DEBUG lobby uses non-SF-Pro typography; four pre-existing unowned iPad workbench artifacts remain. These were not changed or deleted. The gate was not rerun after that unrelated failure. `make build` separately passed, including canonical generation, doc-freshness and compilation of the final tint correction; evidence is `output/utility-integration/final-build.log`. Full completion is not claimed while the repository gate is blocked. Scoped integration is implemented and verified; commit/push contains only this utility slice.

The earlier sections below describe historical preview evidence, superseded by this integration contract.

## Retained earlier evidence
The historical PDF is not current Settings evidence. Current code includes Tutorial pop-ups, individual tip choices, Reliability Report, Privacy Policy and conditional Resend Game Update in addition to Skip animations/current-game facts/Rules. Baseline capture preceded UI edits and passed in `output/utility-current-settings`; inspected Preferences and Reference/Support images. The ready fixture also exposes Resend Game Update, so the candidate must retain that action.

## Earlier Validation and Outcome
Baseline passed on the first attempt. Inspected `output/utility-current-settings/attachments/testUtilityCurrentSettingsCapture/3D316FA2-0AD6-492E-8918-C069C444EA67.png` (preferences) and `F95F0C73-3AFC-499B-A7B6-1B909ED0789B.png` (reference/support). Current Settings has a 440-point cap and requires scrolling for its lower actions.

Candidate implementation uses a shared DEBUG-only opt-in flag and off-white palette. Existing preference bindings, support callbacks, privacy URL and destination types remain. Rules topics expand in place using the existing text; Strategy uses the same original tips with less ornament and aligned paragraphs. Rule, build-cost and strategy strings match HEAD by source comparison. Source/layout scan passed. Source color contrast against paper: primary 11.68:1, secondary 5.97:1, accent 6.69:1. Candidate runtime capture passed on the first attempt in `output/utility-paper-preview`. Inspected Settings `3132A9B1-6CC9-40E7-B50D-A96D078BCFD8.png`, Rules `A58993E9-DC3B-4758-8A45-0C69668E5A40.png`, and Strategy `97428AAC-5EC4-4B9C-B92F-7385689E5298.png` under `attachments/testUtilityReferencePreview/`. All current fixture settings, including conditional resend and privacy, are visible on the candidate's first screen. Rules expands/collapses Setup with the original content, and the Strategy close returns to Rules; the underlying Rules action is not hittable while Strategy is focused. Tutorial pop-ups was toggled and restored to its original value. Only legacy-branch indentation changed after capture, with no token or behavior change.

Both captures used canonical generation, target-only isolated device `DECD82B7-69B6-4343-B201-01797C544C6A`, `UI_SCREENSHOT_CONTENT_SIZE=large`, and the two catalog files named in Execution Settings. The preference/subpage semantics owned by the tutorial-controls plan were not changed. Wider layouts, accessibility sizes, individual-tip and diagnostics screens remain outside this checkpoint and need integration proof later.

 QA and this plan own the candidate harness/execution facts; production DESIGN, product specifications, architecture, decisions and tutorial preference contracts intentionally remain unchanged. No historical cleanup required. Harness restored the original content size on both runs; task simulator shutdown and absence of Simulator GUI were verified at handoff. `make doc-freshness` and whitespace checks passed. Owner visual judgment remains pending; no productionization, fresh reviews or completion gate ran.

## Validation and Outcome
Initial canonical build passed. The first runtime route passed toggle round trip, tips navigation, Rules expansion/no Strategy, report navigation and resend availability, and captured all three states. It failed only at the final recovery Back identifier: the AX dump shows the container surface identifier on the back button. The diagnosed correction queries the actual Back labels and moves the 44-point frame inside the button label; its target dimensions are now asserted. Visual inspection also found 64 points of excess recovery-sheet height, reduced in this one allowed correction. Initial evidence is retained in `output/utility-help-preview`; final corrected capture passed in `output/utility-help-preview-correction`. No send/export/clear was invoked. QA and this active plan own the changed execution/navigation-preview facts. Production DESIGN, product specifications, architecture and decisions intentionally remain unchanged; no historical cleanup is needed. Parent inspected the screenshots and owns the subsequent coherent commit/push; no commit by this worker.


Corrected native proof passed on the second and final allowed attempt (76.072 seconds test execution). The canonical harness regenerated with `bash ./scripts/gen.sh`, verified the installed binary hash, used the isolated iPhone at large content size, and restored its previous content-size setting. Named copies of the three native attachments are `settings.png`, `help.png` and `game-not-updating.png` under `output/utility-help-preview-correction/`; logs, manifest and xcresult remain alongside them. The worker and parent independently inspected all three images: tutorial details read as subordinate, Rules/support are separated, Help rows are unclipped, and recovery fits its explanation/button with sensible bottom padding. The test passed preference toggle round trip, individual-tip navigation, Rules Setup expansion/collapse and Strategy absence, report destination/back, recovery explanation/enabled 48-point action, and both 44-point back targets/navigation. No resend, export or clear action was invoked.

Source/layout scan and rule/cost string comparison passed. The parent independently reviewed the original resend capability gate and canonical snapshot callback: recovery routes the same action without changing gameplay or delivery promises. Embedded `GameTutorialStrategyCardView` teaching and its `GameTutorialPreviewView` use remain untouched; only the standalone link is absent from this DEBUG candidate. Contrast against paper remains primary 11.68:1, secondary 5.97:1 and accent/button 6.69:1. QA route documentation and this plan own the changed facts. Production design, product, architecture, decisions and tutorial preference owner docs intentionally remain unchanged; no historical cleanup needed. Owner acceptance and production integration remain pending; no completion gate or fresh reviewers ran. No worker commit/push was made.

Final `make doc-freshness` and `git diff --check` passed. Task simulator `DECD82B7-69B6-4343-B201-01797C544C6A` was shut down; the booted-device list is empty and Simulator GUI absence was verified.
