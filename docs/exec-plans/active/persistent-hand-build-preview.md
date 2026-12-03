# Persistent hand and available-build preview

## Purpose and Outcome
Owner rejected the mat/header composition and selected a persistent hand, a separate Build Costs reference, and a wooden Build disc opening a dimmed-board chooser. The reference retains all costs and VP information for planning. The chooser shows only Core-enabled builds and their resource costs, with no VP captions. Owner additionally requested the same bottom Cancel Build control in both chooser and board placement; cancel restores the hand and tools.

## Execution Settings
- Validation profile: `standard` (UI/behavior).
- Delivery posture: `checkpointed` (native comparison, default-off DEBUG only).
- One iPhone route with three captures: reference with hand visible, affordable chooser, Road placement. The fixture has wood/brick/wheat/ore but no sheep, so Road/City are enabled and Settlement remains reference-only.
- Exact proof: independent reference while hand is visible; reference contains 0/1/2 VP and all three builds; chooser contains Road/City with canonical costs and omits Settlement/VP; chooser and placement share the same 44pt Cancel Build frame; both cancels restore hand; legal placement targets available; selecting/canceling sends no action; stable board bounds and existing public header. Source review proves Core eligibility/cost consumption and no new rules or protocol.
- Canonical simulator harness, initial plus one diagnosed correction. No placement commit, new animation work, broader device/phase redesign, fresh final review or completion gate before owner selection.

## Spatial Thesis and Boundaries
Restore original header/board positions. Hand remains in the existing action area at rest. A small flat wooden disc groups actual piece artwork; Build Costs remains a separate paper/reference entry. Only building replaces the bottom tool controls with explicit Cancel Build. Dim the board while choosing; then use the canonical placement highlights and target behavior. Reference opens above the hand so resources remain visible. Reuse existing production reference (including VP and City replacement explanation); preserve unrelated dirty portrait-reference edits. Trade and End keep their existing callbacks/locations for this focused bottom-area preview.

## Plan of Work
1. Add isolated footer/chooser views and opt-in wiring; reuse production reference and canonical placement.
2. Add the constrained-resource fixture and native three-state route; inspect and correct once if needed.
3. Record evidence, commit/push scoped preview, shut down simulator and present for iteration.

## Approval Gate
Stop at owner visual selection. No production integration, routine final reviews or completion gate while this comparison is pending.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| HAND-001 | mechanical | user; architecture | Default-off DEBUG, canonical costs/eligibility, original rules and callbacks | Build and source review | report:persistent-hand-build-preview-build; report:source-review | pass | Existing Core-derived isEnabled and cost inputs; DEBUG-only opt-in; no rules or protocol changes |
| HAND-002 | observable | user | Reference remains separate beside visible hand, contains all pieces/costs/VP | Native reference capture and assertions | report:persistent-hand-build-preview; report:reference-native-image | pass | All three build rows and 0/1/2 VP observed, unavailable Settlement retained, hand visible below reference and board frame stable |
| HAND-003 | observable | user | Only enabled builds/costs in chooser; same Cancel Build on chooser/placement restores hand and publishes nothing | Two native captures; focused route, target/frame/evidence checks | report:persistent-hand-build-preview; report:chooser-and-placement-native-images | pass | Road/City enabled, Settlement absent, canonical costs and no VP in chooser; legal edge targets, identical 44pt Cancel frame, both hand restores and no publication pass |
| HAND-004 | judgment | user | Coherent persistent-hand/disc interaction | Owner review | report:pending | pending | Direction is still a visual checkpoint |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | no | not-applicable | Deferred until owner-approved integration |
| product-ux | no | not-applicable | Owner is visual authority |
<!-- fresh-review:end -->

## Living Record
2026-12-02 evidence: initial canonical build and `output/persistent-hand-build-preview/results/testPersistentHandAvailableBuildPreview.xcresult` passed. Three exported native states inspected and copied unchanged to `review/reference.png`, `review/chooser.png`, `review/placement.png`. The island renders in both chooser and placement; no capture discrepancy from the rejected header/mat candidate is carried into this evidence. The separate reference fits above visible resource cards, includes Road/Settlement/City costs and VP, and keeps unavailable Settlement readable with its missing-sheep reason. Only Road/City appear in the chooser, with resource costs and no VP. Selecting Road exposes canonical legal targets; Cancel Build stays in the same 180×44pt bottom frame in chooser and placement. Cancel from both states restores the hand/footer; reference inspection and selection/cancellation leave action evidence unchanged. Source review confirms existing canonical eligibility/costs/placement callbacks; no committed build, rules or protocol change. Original header and board positions are retained; Trade/End are unchanged in this focused candidate.

Layout detector, diff check and `make doc-freshness` passed. QA owns the new native route and this plan owns current preview direction/evidence. The rejected mat plan links to this successor. PRODUCT, DESIGN, product specs, decisions and architecture intentionally unchanged pending visual selection; no historical cleanup deferred. Unrelated dirty portrait-reference/Build Costs edits remain untouched. Simulator shutdown and Simulator app closure verified. No second visual round, fresh final review or completion gate was run; owner visual selection remains pending before integration.
2026-12-02: User clarified separate costs/VP reference, affordable/legal chooser only, and bottom Cancel Build in chooser and placement. Scope/proof locked before edits. Previous mat/header candidate remains rejected and off. Existing `GameBuildShelfItem.isEnabled` and `.cost` are the sole eligibility/cost inputs; shipping `GameBuildCostReferenceView` already contains the requested VP explanation. The reference's preview bottom reservation will include the visible hand. Use canonical generation and simulator DECD82B7-69B6-4343-B201-01797C544C6A. Production owner docs remain unaffected until selection; QA owns the new route.
