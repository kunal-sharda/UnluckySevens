# Build Costs awards integration

## Purpose and Outcome
Promote the owner-approved HELP-020 reference from [the tips pass](contextual-help-setup-preview.md) into normal Build Costs. Track remaining tutorial work separately under [#55](https://github.com/kunal-sharda/UnluckySevens/issues/55). Related #13 and #26 still require broader verification.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: owner approved the inline layout and requested wiring. No new design decision.

## Context and Boundaries
Retain the existing read-only costs, local illustrations, original deck from Core, stable board and turn. No changes to tutorial preferences, other tip previews, other build-guide work, game rules, messages or private state. Owner docs are DESIGN.md and ui-flows.md.

## Plan of Work
1. Remove the preview conditions and old text-only branch. Align native tests with approved copy.
2. Run the canonical screenshot catalog on iPhone 17 using testBuildCostsAwardsReference without help preview flags at Large and XXXL. Inspect up to three Large captures against awards-ink-1. One initial attempt plus two diagnosed retries per size. Verify simulator cleanup.
3. Check scoped diff, docs, fresh constraint and behavioral/product UX review, then make completion-gate for standard build and doc freshness. Commit and push only the scoped files.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REF-001 | mechanical | owner | Single production path independent of tutorial preview and private cards | Inspect source and diff, check owner docs | file:MessagesExtension/Sources/Components/GameAwardsDeckReferenceView.swift;file:MessagesExtension/Sources/Components/GameBuildCostReferenceView.swift;file:DESIGN.md;file:docs/product-specs/ui-flows.md | pass | Sole path reads the original Core deck |
| REF-002 | observable | UI flows | Expand, scroll to heading, collapse, reopen, display two 2 VP labels, separate transfer and tie rule, original counts, dismiss with unchanged board and actions | Production catalog at both text sizes | report:awards-wired-1;report:awards-wired-xxxl-1 | pass | No award pop-ups |
| REF-003 | judgment | owner | Match approved contrast, art, spacing and hierarchy | Compare normal Large captures with approved HELP-020 | report:awards-wired-1;report:awards-ink-1 | pass | Approved in chat |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:award_contract inspected REF-001 through REF-003 against the diff, Core, docs, launch preferences, both results and approved images. No blockers. |
| behavioral | yes | pass | report:award_behavior inspected REF-002 against shell, reference, test changes, manifests, preferences, xcresult trees and activities. No blockers. |
| product-ux | yes | pass | report:award_product reviewed REF-003, scoped Swift and docs diffs and both sets of captures and manifests. Only status bar pixels differed. No blockers. |
| architecture | no | not-applicable | No module, rules or protocol changes |
<!-- fresh-review:end -->

## Living Record
Approval covers Build Costs awards and deck. Other contextual topics remain separate. Locked the reference proof before editing.

### Tutorial Tips handoff
The owner has seen the planned visuals. Keep the 20 reference topics consolidated where they overlap. The two awards, ties and starting deck share this reference. The opt-in and existing Dev preferences are wired. As of this slice, the illustrated gameplay topics, score and trade links and revised draw panels are DEBUG previews. Under #55, wire manual reopening even with tips off, one cue per unseen topic per learner with Reduce Motion support, the selected first-event overlays and Settings persistence. Replace recurring Bank teaching with once-only discovery. Preserve one general Dev introduction and one effect per new type. Build and routine turn actions stay quiet. Exercise reopening and interruption without losing choices across devices and text sizes. #14 still needs clean production purchase-cadence proof. #13 and #26 retain mixed availability, access and context-preservation checks. #24 and #25 are separate curriculum and practice features. No issue closure here.

## Validation and Outcome
The scoped verification contract passed. The repository completion gate stopped at harness-audit on three pre-existing plan errors (grouped-build-supply-preview, player-strip-tool-mat-preview and setup-build-chooser-preview) and four unowned iPad workbench files. Left the unrelated plans and files untouched.
The separate standard make build passed. Scoped diff checks passed. Updated DESIGN.md and docs/product-specs/ui-flows.md for appearance, disclosure behavior and the read-only reference. Rules, architecture, QA policy and historical records are unaffected.
Both iPhone 17 catalog runs passed on the first attempt via bash ./scripts/run-ui-screenshot-catalog.sh iphone with scripts/ui-screenshot-catalog-build-costs-awards.txt (Large) and scripts/ui-screenshot-catalog-build-costs-awards-large-text.txt (XXXL). Run manifests and results under output/awards-wired-1 and output/awards-wired-xxxl-1. XXXL checks were programmatic. Verified no booted simulator and Simulator closed.
Inspected the normal default, inline awards and deck captures under output/awards-wired-1/attachments/testBuildCostsAwardsReference against the approved awards-ink-1 files. Both awards and the full shared rule fit after expansion. Icons, labels, deck and table arrangement match the approved design. The catalog invokes bash ./scripts/gen.sh and does not enable contextual preview flags for these tests.
