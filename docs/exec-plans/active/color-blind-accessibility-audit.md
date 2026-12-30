# Color-Blind Accessibility Audit (#22)

## Approved scope and proof · 2026-12-30
The owner supersedes the exploratory stop, always-marked transcript proposal and pre-closure human review below. Retain clean shared art, add public descriptions to live and shared boards, unify palette and disambiguate names. Keep settings off by default. No protocol or game changes.

Locked unit groups: GameBoardScene, GameBoardOverlayModelBuilder, GameScreenModelBuilder, GamePlayerDetails, PlayerPseudonymResolver, PlayerRecordModel, GameTradePanelModelBuilder, TranscriptBubbleCopy, TranscriptTransportSupport, TranscriptBubbleImageRenderer and AccessibilityAudit tests. Production five-family gallery replaces separate end screenshot. Native audit catalog at Large on iPhone 17 uses testOwnershipCuePreview, testDifferentiateOwnershipTargets (ownership fixture, forced presentation input for Differentiate Without Color, legal then selected edge) and testWoodCornerTabsTradeRecipientsReview, the current recipient route. Use Accessibility Medium for testCaptureProductionLobbyAccessibilityLayout and testStandingsIdentityAndScoreFit on a compact iPhone 13 mini with Increase Contrast. Inspect retained build, discard, robber, Dev and final evidence alongside new captures. Inspect gray and three Machado simulations on representative board, targets, trade and bubbles, measure contrast. Max two diagnosed corrections per failed route. Fresh UX and constraint review, diff and doc freshness, completion gate. Transfer real speech, physical devices and human color review to #63 before closing #22.

## Original exploratory scope

Create evidence-backed, implementation-ready findings for the gameplay and transcript surfaces that communicate player, resource, legality, or outcome state with color. This exploratory slice stops before production UI changes and does not claim accessibility compliance.

## Execution Settings

- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: Owner approved the opt-in markers, clean shared artwork with public descriptions, and deferred field review in #63. Implement and verify directly.

## Historical audit boundaries

Issue #22 asks for a color-blind audit. The audit reads the code, tests, fixtures, `DESIGN.md`, and [QA](../../quality/qa.md). It inventories centralized palette/token ownership, identifies only demonstrated color-only signals, and specifies central remediation batches and proof fixtures. It does not change session, lobby-convergence, trade-correctness, engine, transport, or production UI files. Existing accessibility routes are evidence inputs, not compliance proof.

## Original audit milestones

1. Map gameplay, transcript, and player-record color semantics to their rendering and token owners.
2. Inspect existing non-color cues, accessibility semantics, fixtures, and test harness support; record demonstrated gaps.
3. Publish a dated audit with scoped implementation batches and a frozen, post-implementation proof set.

## Verification Contract and Fresh Review

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| C-001 | mechanical | issue #22 and code | Audit maps the production color-semantic surfaces and their token owners | Static source and test/fixture inventory | file:docs/quality/audits/2026-08-28-color-blind-accessibility.md | pass | Corrected inventory includes DEBUG-only board semantics and both Player Record palette copies |
| C-002 | judgment | issue #22 and DESIGN.md | Findings identify demonstrated color-only cues and central remedies without asserting compliance | Code-level accessibility review against documented design direction | file:docs/quality/audits/2026-08-28-color-blind-accessibility.md | pass | Board ownership failure and passing redundant-cue surfaces are explicitly separated |
| C-003 | observable | docs/quality/qa.md | Audit locks the exact fixture settings and routes needed to prove the proposed remediation | QA and UX Lab catalog inspection | file:docs/quality/qa.md | pass | Both accessibility catalogs specify the routes. target-contrast forces the presentation input in DEBUG only |
| C-004 | mechanical | owner | Shared palette, safe labels, stable same-name distinction and clean artwork | Unit tests and source review | report:Simulator evidence below | pass | Public state only |
| C-005 | observable | #22 | Cues survive simulations, contrast and compact large text | Native captures and measured contrasts | report:Simulator evidence below | pass | Human checks in #63 |
<!-- verification-contract:end -->

<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:Independent review below |
| architecture | no | not-applicable | no module or protocol change |
| behavioral | no | not-applicable | presentation only, no state transitions or action handling changed |
| product-ux | yes | pass | report:Independent review below |
<!-- fresh-review:end -->

## Living Record

### Progress

- 2026-08-28: Static inventory completed and dated audit published. No production edits or simulator/build checks run, by boundary.

### Decisions

- 2026-08-28: Treat color-blind accessibility as a combination of color vision and non-color differentiation. Proposals must preserve the established tabletop language and centralize shared semantics.

### Discoveries

- 2026-08-28: The shared board palette encodes four player identities only as colors, including in transcript snapshots. Resource and selection surfaces generally have text, icon, shape, or accessibility redundancy. No production reader uses `accessibilityDifferentiateWithoutColor`.
- 2026-08-28: Fresh review established that the existing generic diagnostic board accessibility label/value is DEBUG-only, not production VoiceOver support, and that both Player Record ledger and honors views duplicate the four-color palette.
- 2026-08-28: The future Differentiate Without Color proof cannot be called frozen until its exact catalog route and simulator preference or launch-argument mechanism exist and are named by the implementation plan.

## Validation and Outcome

### Simulator evidence · 2026-12-30

Use the [QA reproduction steps](../../quality/qa.md) and the locked groups above. The local proof directory is `output/audit22`. No binary fixtures are required by the app or checked into the repo.

- The ownership summary is computed from rendered roads and structures plus public roster names. Empty shared boards keep the existing receipt. Neither the sender’s preference nor private cards feed the shared summary. Duplicate names use roster positions. Tests cover Japanese duplicates, ordinary and final receipts and legal versus selected tile, node and edge geometry.
- AccessibilityAuditTests measured normal sRGB text ratios on opaque tokens. Settings ink, secondary and accent on paper were 11.68, 5.97 and 6.69. Player names on wood, table text on felt and Dev ink on blue were 10.45, 11.43 and 5.58. Black and white target strokes measured 21. These are sampled pairs, not an assertion about every textured or antialiased pixel.
- The five-family renderer gallery preserves lobby roles, setup stamps, play numbers, named trade amounts and final winner and score labels through grayscale and full-severity Machado protan, deutan and tritan transforms. As designed, a grayscale shared board alone cannot identify owners. Its accessible description supplies totals by player, not spatial narration. Retained Seven 01–03 and Owned ready references show discard counters, robber, Build Costs shapes, Dev names and readiness. These older captures are supporting inventory only.
- [#63](https://github.com/kunal-sharda/UnluckySevens/issues/63) owns physical receipt, real VoiceOver, system settings and color-vision-aware human review. Reopen #22 on a material finding. No accessibility compliance or release sign-off.
- Compact lobby attempt 1 stopped at Open Lobby before reaching the layout. The failure screenshot and hierarchy showed the launch button still present. Retry only that route after waiting for landed and hittable, with unchanged layout assertions.
- Compact attempt 2 passed with the phase wait. iPhone 13 mini, iOS 26.5, Accessibility Medium and Increase Contrast (verified enabled with simctl) passed standings, all four detail sheets, lobby controls and terminal scores. The similar names preserve distinguishing suffixes and Japanese text has the full accessible name. The compact standings capture predates only the selection check placement adjustment, with no highlighted target on that route.
- iPhone 17, iOS 26.5, Large passed all three catalog journeys. Local symbols toggled both ways without remounting, both Alex labels include different seat numbers, the selected road gained a check while legal roads retained outlined paths, and selected recipients kept their checks and accessible values on return. Reviewed the original and four transformed columns of the ownership, target and trade captures alongside the gallery.
- Final scoped XCTest run passed 109 tests in 11 groups including duplicate trade recipient descriptions. The trade capture contains a simulator notification over the header, clear of the composer, recipient names and checks under review.

### Independent review

Fresh constraint-auditor and product-UX review passed C-001 through C-005 with no blocking findings. The reviewer checked the audit and QA catalogs, scoped diff and tests, logs, compact captures and transformed board, selection, recipient and five-family bubble sheets. The review confirmed the distinction between simulated target presentation and system switch verification and the limits of aggregate speech.

The scoped verification contract, diff check and doc freshness passed. The repository-wide completion gate stopped before build on three unrelated plan metadata errors and four existing unowned iPad workbench files. The two temporary simulators were shut down and removed.
