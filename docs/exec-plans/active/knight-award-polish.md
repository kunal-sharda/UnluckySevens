# Knight and awards polish

## Purpose and Outcome
Follow up on gameplay-tips-integration.md for #14 and #55. Use immediate VP language in the first Knight example and the same once-per-turn timing in automatic and manual help. Use Quick strategy's tint for the shared award rule in Build Costs. Keep the rule heading and no lightbulb. No engine, purchase, score, layout or disclosure changes.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: Two settled presentation edits to the existing help set.

## Locked Proof and Verification Contract
Check TurnStateV1.allowsDevCardPlay and the once-per-turn guard. Use the two existing testDevPurchaseTeachingCadence and testManualTableHelp rows of scripts/ui-screenshot-catalog-contextual-tips.txt on iPhone 17 Large via bash ./scripts/run-ui-screenshot-catalog.sh iphone. Review first draw, both awards and scrolled deck in the native captures. Refresh the local overview. Run make build, doc freshness, diff and completion gate. Shut down the simulator. Allow two diagnosed focused reruns per failure. No release claim or ticket closure.
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| POLISH-001 | mechanical | owner | Shared wording and strategy colors, preserve the game rules | Inspect diff and Core timing | report:scope | pass | Shared values |
| POLISH-002 | observable | owner | First Knight includes VP and timing, award rule and deck remain reachable | Purchase and table catalog | report:catalog | pass | Existing interactions |
| POLISH-003 | judgment | owner | Legible first draw and shared tinted award inset | Inspect paired native captures | report:images | pass | No overlap |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:cream_contract inspected all three rows, Core, source diff, manifests, capture hashes and paired images |
| product-ux | yes | pass | report:cream_ux inspected first Knight, awards and deck. Timing and VP are distinct and the shared tint reads clearly. |
| behavioral | no | not-applicable | Copy and tint only |
| architecture | no | not-applicable | No boundary change |
<!-- fresh-review:end -->

## Living Record
Locked before changes. Core permits card play before and after a roll, excluding pending discard, robber and steal steps. The owner requested a short natural description of that flexibility.

output/tips-polish-1 passed both rows on the first run with matching installed hash. /tmp/uls-polish.txt selected testDevPurchaseTeachingCadence and testManualTableHelp from the locked catalog. Actual Knight, awards and deck captures are in output/cream-review/{Knight,Awards,Starting-Deck}.png. The timing rule lives in GameHelpTopic.development.text for both views. GameTheme.noteFill and noteHeading are shared between Quick strategy and the award rule.

Inspected both updated screens, the scrolled deck and refreshed review PDF. The first Knight shows timing and immediate VP credit. Both badges and transfer rule fit, and all five deck counts remain readable. make build passed (uls-polish-build). Confirmed Simulator absent and no devices booted after shutdown. DESIGN updated. No gameplay, architecture, QA or historical documentation changes.
make completion-gate passed the scoped contract then stopped on the three unrelated preview plan schema failures and four unowned iPad workbench files documented in table-text-cream.md. Repository-wide validation remains blocked.
