# Beta 1.2 dead code audit

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: Owner requested independent confirmation and a visible inventory before deletion. Three reviewers checked the source and the inventory was shown before editing. No changes to live designs, rules, protocol, settings or behavior.

## Scope and proof
Baseline 5d83265. Remove unreachable preview and lobby types, the duplicate drawing routine, uncalled internal helpers, inert preview controls and their A/B/C comparison catalogs. Preserve current journey assertions, fixtures, player mat and gathered controls, package APIs, shared geometry and unrelated edits. Check source reachability, runner syntax, catalog references, generate with gen.sh, build Debug and Release for generic simulator, run non-eval Core tests, MessagesExtensionTests on isolated iPhone 17 and compile UI tests. No new visual claims. Inspect diff and get a fresh review, check freshness and completion gate. For harness failure allow only diagnosed retries per QA.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| C-001 | mechanical | owner cleanup | Remove only disconnected code and references | Source and diff review plus both builds | report:Verification below | pass | No live changes |
| C-002 | mechanical | QA | Preserve current tests, catalogs and production behavior | Catalog scan, test compilation, Core and extension suites | report:Verification below | pass | No changes to player UI |
<!-- verification-contract:end -->

<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:Verification below |
<!-- fresh-review:end -->

## Audit
Three read-only audits confirmed nine disconnected DEBUG views (including the holder referenced only by its orphan parent), three uncalled lobby controls and the standalone robber drawing helper. Production and package scans identified nine extension functions, one private Core function and 26 unreferenced properties or constants. The renderer, SwiftUI identity mark and geometry tests still need RobberPieceGeometry. Framework overrides, FileDocument requirements, dynamically registered fixtures, both wire encodings and the stored board strategy remain live. BuildCostsRoadPrint belongs to a separate edit.

## Follow-up scan
The first scan after removal exposed two additional unreachable dependencies. The only caller of GameTurnFlagPropView was GameSharedTrayEndPreview. The only readers of GameMode.buildShelfKind were handleCancelBoardCommit and isBuildMode. A separate reviewer confirmed both by examining the original and reduced source. Include these in C-001 and regenerate before final validation. Retain the production End control and GameBuildShelfItem.

Removed the two variant-only tests. Retained the ordinary Build, shared tray and rack interactions and their tutorial settings. Removed 13 unused preference keys plus three keys for the disconnected previews. Updated QA and the affected preview plans. Normalized validation metadata for the related setup, supply and player mat checkpoints without approving them or changing pending design decisions.

## Verification
- Repeated the scan on the final checkout. All 195 retained UI test functions are unchanged from 5d83265. All 245 entries in 102 catalogs resolve uniquely after parsing fixture and actor overrides. The runner passed bash syntax checking. All remaining debug preference keys in the runner have Swift matches. The only single-reference top-level types, helpers and properties found by the final lexical scan were package namespace enums, UIKit overrides and FileDocument witnesses. This scan does not prove that every multiply referenced symbol is reachable.
- Of the 14 image sets in the baseline, only BuildCostsRoadPrint lacked a source match. That separate working-tree edit was excluded. Registry fixtures and current encoding choices remain intact. No simulator screenshot comparisons were made. The two removed routes selected the rejected A/B/C designs. Retained historical catalogs may still contain outdated UI expectations, particularly the player strip show/tuck controls.
- The 175 non-eval Core tests passed with the private resourceOrder helper removed. Core source was identical between this run and the final validation checkout.
- The final isolated simulator build passed Release and Debug build-for-testing including UI tests. All 529 MessagesExtensionTests passed on iPhone 17, iOS 26.5. Xcode shut down the test device and it was removed. The independent booted session was untouched. The existing GameShellView accessibility interpolation warning remains.
- Validation used an isolated checkout of 5d83265 with the scoped patch checked byte for byte. The unrelated concurrent Build Costs changes and ignored personal iPad artwork stayed in the primary checkout. Existing local evidence referenced by the older approved-integration plan was linked from that checkout for the repository audit.
- Fresh constraint auditor passed C-001 and C-002 after reviewing the scoped patch, comparing both checkouts and inspecting the final builds, test logs, catalog check and source comparison. No blocking findings.
- Diff and doc freshness passed. The standard completion gate passed in the isolated final checkout, including the generic Debug build. A separate primary-checkout harness audit still reports four pre-existing ignored iPad workbench files. The three preview schema errors are resolved. No design originals were changed.
