# Settings and Help visual checkpoint

## Purpose and Outcome
Refine the accepted paper Settings/Rules candidate: nest individual tutorial controls, remove standalone Strategy, and explain update recovery under Help alongside Reliability Report. Preserve tutorial teaching and the approved Rules appearance.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Scope: opt-in DEBUG visual candidate, real preferences and current reference content. No production redesign until owner feedback.
- Locked proof for the Settings/Help refinement: one canonical isolated iPhone `testUtilityReferencePreview` route, `lobby-ready`, large text, three screenshots (Settings, Help, Game not updating). Assert tutorial toggle round trip, subordinate individual-tip entry/navigation, unchanged Rules expansion with no standalone Strategy, report navigation/back, and enabled resend explanation/action without sending/exporting/clearing. Source checks preserve rule/cost wording, preference bindings, resend callback and capability gate. Initial capture plus at most one diagnosed correction; stop/report beyond that. Inspect all three captures, source/layout and contrast scan, whitespace and `make doc-freshness`. No production integration, fresh review, completion gate, iPad or accessibility-size acceptance in this round.

## Context and Boundaries
[DESIGN](../../../DESIGN.md) owns production felt/paper typography; [QA](../../quality/qa.md) owns capture commands. [Tutorial controls](beta-1.2-tutorial-controls.md) owns preference semantics; retain all existing toggles, individual tip choices, reset, conditional resend, diagnostics and privacy destinations. Rules wording remains unchanged. Standalone Strategy is absent only from the opt-in candidate; the shared embedded tutorial teaching scene and release behavior remain unchanged pending integration. Reuse real native components and the lobby's off-white tone. Other dirty source/assets and plans are unrelated and must not be staged or reverted.

## Plan of Work
1. Group tutorial details beneath the master preference and separate Rules from support.
2. Add Help and the explained Game not updating route, retaining real report/recovery handlers.
3. Capture three native states and return screenshots to the parent for independent visual inspection before user feedback.

## Approval Gate
User judges the native candidate. Stop before productionization, fresh independent review and completion gate. Do not mistake the user's request to explore a nicer treatment for approval of an unseen implementation.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| UTIL-001 | mechanical | user; current code | DEBUG-only refinement; no standalone Strategy in candidate; unchanged Rules text, preferences and recovery gates | Source diff; canonical build | artifact:output/utility-help-preview-correction; file:MessagesExtension/Sources/Features/Utilities/UtilityHelpPreviewView.swift | pass | Build passed; DEBUG opt-in and original resend gate/callback retained; Rules/cost text unchanged; embedded teaching untouched |
| UTIL-002 | observable | user | Nested tutorial controls; Settings/Help/recovery navigation; real report reachable; explicit resend action explained without execution | Scoped harness; inspect three captures | artifact:output/utility-help-preview-correction | pass | Corrected canonical route passed all navigation/availability assertions without send/export/clear; worker and parent inspected all three images |
| UTIL-003 | judgment | user | Owner accepts candidate appearance | User screenshot feedback | report:pending | pending | Visual gate |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | Deferred until integration |
| product-ux | yes | pending | Deferred until integration |
<!-- fresh-review:end -->

## Living Record
Latest user request accepts the paper direction and explicitly removes standalone Strategy. Rules appearance is approved and stays unchanged except its Strategy link. Tutorial detail controls become subordinate to Tutorial pop-ups. Main Settings retains Rules, Help and Privacy; Help contains Game not updating and Reliability Report. Recovery wording explains when to use Send update again without promising delivery or replaying a move. Existing embedded tutorial Strategy teaching remains because it is part of the guided tutorial rather than the redundant standalone reference.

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
