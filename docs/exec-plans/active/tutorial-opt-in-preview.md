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
| OPT-001 | mechanical | owner | Preview defaults off; choices do not mutate preferences/game | Source review and native diagnostic comparison | file:GameTutorialOptInView.swift; report:standard-accept-and-AX-decline-pass | pass | Scoped preview only |
| OPT-002 | observable | owner | Ordinary/large-text card and reachable controls | Two canonical native captures and bounds assertions | report:output/tutorial-opt-in-standard-final; report:output/tutorial-opt-in-accessibility | pass | Background actions disabled; AX absence not inferred |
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
