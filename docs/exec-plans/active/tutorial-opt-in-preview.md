# Tutorial opt-in preview

## Purpose and Outcome
Show the requested first-lobby tips choice, including the information-button instruction, in the real native lobby. Related #55; parent content map is contextual-tutorial-tips-review.md.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: visual direction requires owner screenshot approval; bounded DEBUG-only native preview.

## Plan of Work and Locked Proof
Add a real SwiftUI card and default-off DEBUG lobby overlay. Both choices dismiss in memory only. No production first-run trigger, persisted preference changes or new contextual help controls. Copy includes unfamiliar rules/strategy and the info-circle instruction. Two native captures: ordinary text with Show tips dismissal, accessibility-medium with No thanks dismissal. Canonical harness scripts/ui-screenshot-catalog-tip-opt-in.txt and scripts/ui-screenshot-catalog-tip-opt-in-accessibility.txt, generator only scripts/gen.sh. Assert readable containment, 44-point choices, background controls inaccessible, dismissal and unchanged canonical diagnostics. Inspect both screenshots. Initial attempt plus at most two diagnosed retries per route; no broad test expansion. Diff/doc checks and simulator cleanup. No completion gate or fresh final review pending approval.

## Approval Gate
Owner reviews the native composition before production first-open/preferences integration. The info-circle gameplay controls are proposed in the parent map and are not shipped by this preview. No claim that these controls already exist outside preview teaching.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OPT-001 | mechanical | owner | Preview defaults off; choices do not mutate preferences/game | Source review and native diagnostic comparison | report:round2-corrected-native-and-source | pass | Scoped preview only |
| OPT-002 | observable | owner | Ordinary/large-text card and reachable controls | Two canonical native captures and bounds assertions | report:round2-corrected-standard-and-accessibility | pass | Background actions disabled; AX absence not inferred |
| OPT-003 | judgment | owner | Accept composition and copy | Screenshot review | current chat | pending | Stop before productionization |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | Deferred until visual approval and production integration |
<!-- fresh-review:end -->

## Living Record and Validation
Production/design/QA owner docs intentionally unchanged for unapproved DEBUG-only preview. Preserve unrelated build-guide edits. No simulator or test evidence yet.

Initial standard command stopped inside gen.sh before compilation: Tuist mkdir denied by filesystem sandbox. Infrastructure-only failure; retry with elevated build/simulator access, unchanged product/test code. No product screenshot or assertions ran.

Standard attempt 2 reached card and passed choice containment/44pt checks, but failed the assertion that obscured Start Game disappears from AX. Native diagnostic shows readable card at inherited accessibility text size. SwiftUI retains the node despite accessibilityHidden; strengthen background disabled state and verify non-enabled actions rather than assuming AX tree removal. Final standard retry explicitly selects large content size. Diagnostic image is not final proof.

Final standard route passes in output/tutorial-opt-in-standard-final, with explicit large content size and matching build/install hashes. Screenshot inspected: full title/body/info instruction, separated controls and Settings footer fit. Both controls meet 44pt minimum and card containment; background Start disabled, Show tips dismisses, canonical diagnostic string unchanged. Source confirms both callbacks only set in-memory preview visibility false and default-off flag lives under DEBUG. Large-text decline route pending.

Accessibility-medium decline route passes on first attempt in output/tutorial-opt-in-accessibility. Both final screenshots inspected; large text retains full copy, info-circle explanation, choices and footer without overlap. Native checks prove controls >=44pt and inside card, background Start disabled, both independent dismissal paths restore Start, and exact canonical diagnostics unchanged. Corrected native assertion checks enabled state rather than assuming hidden nodes disappear from XCTest. Matching build/install hashes in each manifest. No complete VoiceOver, compact, iPad or preference-persistence claims; screenshot approval remains pending.

Doc-freshness and diff checks pass. Task simulator shut down; Simulator closed; booted inventory empty. Product/design/QA owner docs intentionally unchanged because DEBUG-only preview changes no ordinary runtime behavior or reusable validation policy; exact preview catalogs/proof live here. No historical cleanup. No completion gate or fresh final review before owner approval. Preserve unrelated dirty build-guide work.

## Round 2 — actions and info Easter egg
Owner requests cleaner Show tips / No thanks / settings footer and a title-adjacent information control showing exact text “This is an example tip, but why did you click this?” while adding nerd glasses to the real mascot. Retain standard/checkpointed and DEBUG-only default-off scope. Use a cohesive paired felt-primary/outlined-secondary action row, stacked at accessibility text sizes, and quiet single footer. Existing canonical RobberIdentityMark is reused with registered vector glasses in a preview-only wrapper; local state keeps glasses on for the current preview after opening help, with no persistence. Exact proof: standard before/after info expansion (2 captures) checks text, glasses state, close/reopen, enabled-state blocking, controls >=44pt, no canonical mutation and accept dismissal. One accessibility-medium expanded capture checks stacked actions and decline dismissal. Max3 final captures, initial +2 diagnosed retries per route. No further visual iteration after passing proof; stop for owner approval before persistence or gameplay-info integration. Prior native proof is superseded for revised composition, not new whole-device/VoiceOver acceptance.

Round2 standard route passes first attempt in output/tutorial-opt-in-round2-standard. Both native images inspected: paired actions and quieter footer fit; title-adjacent info reveals the exact sentence and the foreground canonical mascot gains glasses. Toggle close preserves glasses locally. Native proof checks exact example text/glasses accessibility value, close behavior, control sizing/nonoverlap, disabled background, unchanged canonical diagnostics and accept dismissal. Original dimmed lobby robber remains visible behind the perched foreground mascot; record as visual review limitation, do not silently add another iteration. Accessibility route pending.

Parent inspection identified duplicate mascot as a concrete defect against the single-mascot Easter egg. One bounded correction authorized before code: suppress only the existing dimmed lobby robber while the opt-in is visible via default-false presentation opacity, preserving its identity/animation state and restoring it on dismissal. Re-capture standard before/after once with existing checks; retain passing accessibility-medium card/control proof from round2 because the correction changes no card, text, action layout or interaction. This is the one correction pass, not another design iteration. Final representative set remains corrected standard2 + reusable AX1, with provenance noted.

Round2 AX route passes; exact example/glasses state, stacked choices/nonoverlap/sizing, close and No thanks dismissal, unchanged canonical state verified. Large-text capture inspected; scroll adaptation preserves access to actions. No further AX run needed for underlying decorative opacity change.

Final correction route passes in output/tutorial-opt-in-round2-corrected (standard content size large). Both final images inspected: single visible mascot, contained ordinary text and paired choices, exact joke and registered glasses. Only underlying robber opacity changes; mounted animation state is preserved and follows preview dismissal. Reused output/tutorial-opt-in-round2-accessibility large-text evidence applies to the identical card/control implementation; its background still shows the prior decorative mascot and is not evidence of the corrected background. Final representative set is corrected standard before/after plus that AX card/control capture. Both dismissal paths, unchanged canonical diagnostics, help toggle, retained session-local glasses, minimum control sizes and nonoverlap pass through native harness. No persistent preference or production first-open integration added.

Final scoped diff/doc-freshness checks pass. Simulator DECD82B7-69B6-4343-B201-01797C544C6A shut down, Simulator process absent, booted inventory empty. Only this active execution doc owns the changed preview/evidence facts; product/design/QA owner docs intentionally unchanged, with no historical cleanup. Owner composition approval, productionization, fresh final review and completion gate remain pending. No further validation/visual iteration in this round.

## Narrow follow-up — title/info baseline
Owner identifies title/info misalignment. Standard/checkpointed follow-up changes only semantic title/icon baseline alignment, retaining the 44pt info target and wrapping title. Use a text-backed SF Symbol with firstTextBaseline alignment so its font baseline propagates through the hit frame; no pixel offset. Frozen proof: existing standard accept route (before/after) plus accessibility-medium decline route (one capture), inspect icon/first-line alignment and wrapping, reuse assertions for target sizing/nonoverlap, exact joke/glasses, unchanged canonical state and dismissals. Canonical generator/harness only; initial plus at most one diagnosed retry per route. No new unit tests, other visuals, persisted preferences or contextual features. Stop at preview approval gate after scoped docs/commit/push and simulator cleanup.

Alignment standard route passes first attempt in output/tutorial-opt-in-alignment-standard. Inspected both ordinary captures: info circle follows the title baseline before/after expansion, with unchanged 44pt hit target and remaining composition. Existing native checks pass for joke/glasses toggle, accept dismissal, disabled background, sizing/nonoverlap and unchanged canonical diagnostic. AX route pending.

Alignment accessibility-medium route passes first attempt in output/tutorial-opt-in-alignment-accessibility. Capture inspected: info follows the first title baseline while the title wraps; full example/body, stacked actions and footer remain contained and readable. Existing native checks pass including info target >=44pt, action sizing/nonoverlap, exact example/glasses, decline dismissal and unchanged canonical state. Both routes regenerated canonically and checked built/installed hashes. No new test or other UI change. Task simulator shut down, Simulator absent and booted inventory empty. Scoped diff/doc-freshness checks pass; only active plan updated, product/design/QA owner docs intentionally unchanged for the DEBUG-only correction. No historical cleanup, fresh final review, completion gate or production preference integration.
