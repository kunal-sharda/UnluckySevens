# Table text cream

## Purpose and Outcome
Use the Start Game and End turn cream for the other two off-white tabletop text colors. Leave paper, title, illustrations, controls' geometry, icons, overlays, avatars, dice and player pieces alone. Adjacent #22, #42, #19 and #14 retain their own accessibility and gameplay acceptance. No ticket closure. See DESIGN.md.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: Owner approved one existing text color. Verify actual composited pixels and preserve decorative uses of both inks.

## Plan of Work and Locked Proof
1. Audit foreground versus decorative uses. Share primaryText for names, light control labels, light scores and card counts. Preserve opacity and all other artwork. Exclude unrelated build-guide edits.
2. Run the existing testAutomaticSetupTeaching route from the contextual catalog in isolation on iPhone 17 at Large with the canonical screenshot harness. Compare its Bank reveal against the same capture in tips-live-2 and inspect unchanged regions, full screenshot, names and Dev count. At most two focused diagnostic reruns. Use the catalog's gen.sh, then make build, doc freshness, scoped diff check and completion gate. Shut down the target and verify cleanup. No new interaction, device or release claims.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| CREAM-001 | mechanical | owner | Only the two additional light text inks converge on primaryText | Inspect diff and all token uses | report:scope | pass | Preserve non-text colors |
| CREAM-002 | observable | owner | Name, label and Dev count use the same rendered foreground while the rest stays put | Matched Bank capture, pixel and geometry comparison | report:catalog | pass | Same fixture |
| CREAM-003 | judgment | owner | Names and counts read cleanly in the existing table | Review before and after captures | report:images | pass | No new direction |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:cream_contract reviewed CREAM-001 through 003, scoped diff, DESIGN, manifest, comparison and pixel proof |
| product-ux | yes | pass | report:cream_ux inspected Large native pair and detail crops. Legibility and hierarchy preserved |
| behavioral | no | not-applicable | No action, state or journey change |
| architecture | no | not-applicable | Same view and palette owners |
<!-- fresh-review:end -->

## Living Record
Locked scope before edits. Source review found shared trim, card icons and settings glyphs using the former text colors. Keep their values intact.

testAutomaticSetupTeaching passed on the first run via bash ./scripts/run-ui-screenshot-catalog.sh iphone with /tmp/uls-text-cream.txt (the single matching row from scripts/ui-screenshot-catalog-contextual-tips.txt). Compared “03 Both supplies after tapping Bank” in output/tips-live-2 and output/text-cream-1 at 1206 × 2622. /tmp/uls-creamcheck.py and /tmp/uls-creamcheck.log verify exact #F1EDE3 at every formerly solid foreground pixel of the two pile labels, three names, development count and New. Zero pixel changes outside those seven text regions below the host header. Inspect output/cream-review/Table-Text.png and the original captures. The former warmer ink stays on strokes, dividers, the gear and compact launch symbol. Card symbols retain their prior tint.

Inspected the updated table and paired crops. All 3,875 formerly solid text pixels in the seven regions use the shared cream. No cut-off or shift. make build passed (uls-cream-build), as did doc freshness and scoped whitespace checks. Verified no simulators booted and Simulator absent after shutdown. DESIGN owns this visual change. No flow, QA, architecture, rule or historical doc changes.

make completion-gate passed the scoped contract and stopped in the repository audit on the same unrelated three preview plan schema failures and four unowned iPad workbench files recorded in gameplay-tips-integration.md. No edits to those files or repository-wide sign-off.
