# Settings, Rules and Strategy visual checkpoint

## Purpose and Outcome
Capture the actual current Settings (the old PDF omitted tutorial controls, reliability and privacy), then show a coherent native candidate for Settings, Rules and Strategy. User requested all three to look nicer after the lobby critique.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Scope: opt-in DEBUG visual candidate, real preferences and current reference content. No production redesign until owner feedback.
- Locked proof: isolated iPhone canonical harness, `lobby-ready`, normal large text. First capture current Settings top/bottom using `testUtilityCurrentSettingsCapture`; then capture candidate Settings, Rules and Strategy using `testUtilityReferencePreview`. Candidate verifies preference toggle round trip, all Settings entries reachable, Rules disclosure/navigation and Strategy close. One initial run per route plus at most one diagnosed correction per route; stop/report harness instability beyond that. Maximum three representative candidate states, one candidate round plus at most one correction. Inspect all captured images; source/layout scan, whitespace and `make doc-freshness`. No broader performance/lifecycle/AX or iPad acceptance at this visual gate.

## Context and Boundaries
[DESIGN](../../../DESIGN.md) owns production felt/paper typography; [QA](../../quality/qa.md) owns capture commands. [Tutorial controls](beta-1.2-tutorial-controls.md) owns preference semantics; retain all existing toggles, individual tip choices, reset, conditional resend, diagnostics and privacy destinations. Rules wording and strategy facts remain unchanged. Reuse real native components and the lobby's off-white tone. Other dirty source/assets and plans are unrelated and must not be staged or reverted.

## Plan of Work
1. Capture the current Settings surface and show it as the baseline.
2. Add an opt-in shared paper treatment: quieter typography, grouped compact Settings, browsable Rules topics and aligned Strategy styling.
3. Capture three candidate states and present for feedback.

## Approval Gate
User judges the native candidate. Stop before productionization, fresh independent review and completion gate. Do not mistake the user's request to explore a nicer treatment for approval of an unseen implementation.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| UTIL-001 | mechanical | user; current code | DEBUG-only opt-in; real settings handlers and rules/tips content retained | Source diff; canonical build | artifact:output/utility-paper-preview; file:MessagesExtension/Sources/Presentation/UtilityReferencePreviewStyle.swift | pass | Canonical build passed; release flag is false; real bindings/callbacks retained and reference text matches HEAD |
| UTIL-002 | observable | user | Current Settings capture; coherent readable candidate with reachable controls and working reference path | Two scoped harness routes; inspect images | artifact:output/utility-current-settings; artifact:output/utility-paper-preview | pass | Both routes passed first attempt; inspected two baseline and three candidate images, toggle round trip and reference navigation passed |
| UTIL-003 | judgment | user | Owner accepts candidate appearance | User screenshot feedback | report:pending | pending | Visual gate |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | Deferred until integration |
| product-ux | yes | pending | Deferred until integration |
<!-- fresh-review:end -->

## Living Record
The historical PDF is not current Settings evidence. Current code includes Tutorial pop-ups, individual tip choices, Reliability Report, Privacy Policy and conditional Resend Game Update in addition to Skip animations/current-game facts/Rules. Baseline capture preceded UI edits and passed in `output/utility-current-settings`; inspected Preferences and Reference/Support images. The ready fixture also exposes Resend Game Update, so the candidate must retain that action.

## Validation and Outcome
Baseline passed on the first attempt. Inspected `output/utility-current-settings/attachments/testUtilityCurrentSettingsCapture/3D316FA2-0AD6-492E-8918-C069C444EA67.png` (preferences) and `F95F0C73-3AFC-499B-A7B6-1B909ED0789B.png` (reference/support). Current Settings has a 440-point cap and requires scrolling for its lower actions.

Candidate implementation uses a shared DEBUG-only opt-in flag and off-white palette. Existing preference bindings, support callbacks, privacy URL and destination types remain. Rules topics expand in place using the existing text; Strategy uses the same original tips with less ornament and aligned paragraphs. Rule, build-cost and strategy strings match HEAD by source comparison. Source/layout scan passed. Source color contrast against paper: primary 11.68:1, secondary 5.97:1, accent 6.69:1. Candidate runtime capture passed on the first attempt in `output/utility-paper-preview`. Inspected Settings `3132A9B1-6CC9-40E7-B50D-A96D078BCFD8.png`, Rules `A58993E9-DC3B-4758-8A45-0C69668E5A40.png`, and Strategy `97428AAC-5EC4-4B9C-B92F-7385689E5298.png` under `attachments/testUtilityReferencePreview/`. All current fixture settings, including conditional resend and privacy, are visible on the candidate's first screen. Rules expands/collapses Setup with the original content, and the Strategy close returns to Rules; the underlying Rules action is not hittable while Strategy is focused. Tutorial pop-ups was toggled and restored to its original value. Only legacy-branch indentation changed after capture, with no token or behavior change.

Both captures used canonical generation, target-only isolated device `DECD82B7-69B6-4343-B201-01797C544C6A`, `UI_SCREENSHOT_CONTENT_SIZE=large`, and the two catalog files named in Execution Settings. The preference/subpage semantics owned by the tutorial-controls plan were not changed. Wider layouts, accessibility sizes, individual-tip and diagnostics screens remain outside this checkpoint and need integration proof later.

 QA and this plan own the candidate harness/execution facts; production DESIGN, product specifications, architecture, decisions and tutorial preference contracts intentionally remain unchanged. No historical cleanup required. Harness restored the original content size on both runs; task simulator shutdown and absence of Simulator GUI were verified at handoff. `make doc-freshness` and whitespace checks passed. Owner visual judgment remains pending; no productionization, fresh reviews or completion gate ran.
