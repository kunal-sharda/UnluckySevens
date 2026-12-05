# Long usernames on wooden player tabs

## Purpose and Outcome
Make the owner-selected B treatment the default corner layout after the native username comparisons. Use actual app components and existing typography; no inferred first names or tiny text. Owner-directed second round replaces repeated VP letters with a small gold star score badge and gives usernames more width.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: owner explicitly selected B; make that treatment canonical within the existing corner-seat layout, without promoting the surrounding DEBUG board/hand chain.

## Context and Boundaries
Extend the existing four-player fixture with usernames, retaining actual membership and public/private game data. Five/six remain presentation stress seats. Production details and layout remain unchanged. Preserve unrelated build-guide edits. Parent: [player-details-integration.md](player-details-integration.md).

## Plan of Work
1. Add an isolated long-username fixture and two existing-harness routes for four/six seats.
2. Capture four-seat table, six-seat table, and tapped long-username details (three images total); inspect and show the owner.

## Approval Gate
Owner selected B; this approval gate is satisfied. Earlier comparison rounds stopped for visual selection. No final fresh review, completion gate, or production changes while selection is pending. First comparison is recorded below. Owner requested a second visual direction; capture four/six seats once, with at most one diagnosed correction. Stop again for owner selection.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| NAME-001 | observable | user | Real four/six-seat layouts demonstrate actual ellipsis with avatar and VP retained; tapped detail shows the chosen sample username | Two-route native harness, three inspected screenshots, target/data/return checks | report:long-username-preview-four-six-and-detail | pass | Both native routes passed; all three images inspected; width/44pt targets/full AX names/VP/board-mount/no-publication assertions passed |
| NAME-002 | judgment | user | Truncation looks acceptable on the wooden tabs | Owner screenshot review | report:owner-selected-B | pass | Owner says “let’s do B”; muted circles and wooden usernames selected |
| NAME-003 | observable | user follow-up | Gold star score without repeated VP letters; more username room; four-player tags larger than five/six; retained avatar, score semantics and taps | Two native table captures and existing data/target/tap checks | report:owner-rejected-star | not-applicable | Owner rejected star and requested muted circle/avatar-only comparison |
| NAME-004 | observable | latest owner steering | Compare avatar-only and username markers with muted gold score circles; real taps and score semantics retained | Two native six-seat screenshots and existing target/name/score/tap checks | report:player-identity-preview-avatar-and-username | pass | Both native routes passed; both images inspected; full accessible names/VP, target widths/heights, actual-player taps, board identity and no publication retained |
| NAME-005 | observable | owner selects B | B becomes the default corner layout without an extra style flag; rejected avatar/VP-text variants removed; tap/data/target behavior retained | make build; one selected six-seat native route; source and fresh review | report:player-tabs-selected-native; command:make-build | pass | Build and six-seat native route passed first attempt without style flags; selected image inspected; corner-seat integration boundary unchanged |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:selected-B-review |
| product-ux | yes | pass | report:selected-B-review |
<!-- fresh-review:end -->

## Validation and Outcome
Locked proof: native catalog builds via gen.sh and checked-in harness; two routes, three captures; no duplicate unit/rules/release tests for fixture-only work. Check diff and doc freshness, then commit/push preview and shut down the used simulator. Existing unrelated gate blockers remain outside scope.

## Living Record
Owner selected B; B is the sole default corner treatment; build/native validation passed, fresh constraint/product-UX reviews passed; selected-plan contract passed; repository-wide gate remains blocked by unrelated issues. Current tabs have one-line tail truncation; detail heading has a two-line limit. This comparison does not promise unrestricted full names or test all username lengths/devices.

2026-12-04 result: harness build plus both native routes passed on the first round. Raw bundles and three images live under ignored `output/long-username-preview/`. Four-player capture `6B18F215-F01A-432F-AB34-6E1F2EEA8F38.png` shows Lon…/Defi…/bric…; six-player `2040741B-A3E2-4C2F-9082-1303F7CFA7FC.png` shows Lon…/Def…/bri…. Tapped `A3E3E6D4-6F5E-4C65-9CFD-31EA3C83A82A.png` reveals the sample full username but wraps it awkwardly with a system line-end hyphen. These are observed design limitations, not approved polish. Recommendation for next owner-directed round: increase the share of the tag available to the username and improve full-name heading layout; no production edits made here.

Doc freshness: QA owns the new reusable catalog; this plan owns findings/selection. DESIGN, product flows, architecture and rules intentionally unchanged because this is fixture-only evidence of existing behavior. Diff/doc-freshness passed. No broad tests, final review or completion gate while owner selection is pending. Task simulator shut down and Simulator closed; no booted devices remain. Unrelated build-guide files preserved.

## Prior second round — score badge and username room
Owner asks for a score that reads as VP without repeating VP and agrees names truncate too aggressively. Preview a gold star bearing the number, echoing the existing VP-card star. Keep type size, avatar, wood height, 44pt target, ocean/hand unchanged. Use 140pt four-player tabs and 112pt five/six-player tabs, clamped to available row geometry. Enable through a resettable DEBUG-only score-badge flag; baseline stays available. Locked proof: harness build, four/six table screenshots (two captures), existing full accessible username/score/target/board/tap checks, diff/layout/doc freshness, then stop for owner review. No production integration/fresh audit/completion gate pending selection; detail heading issue remains separate.

## Prior owner steering — avatars versus usernames
Owner rejected the star as silly and asks about avatar-only tap-to-reveal and a muted gold circle. Supersede the star candidate; its four/six native routes passed but are rejected comparison history. New explicit owner direction authorizes this comparison round: six seats with (A) avatar-only markers plus a small overlapping muted gold score circle, no wood/name; (B) wooden username tabs plus the same score circle. Real avatars currently use initials/color. Preserve actual score/privacy, full accessibility labels, >=44pt taps, board geometry and correct detail routing. Use two screenshots, one per candidate, one harness run plus at most one diagnosed correction. Include a two-digit score in a presentation-only extra seat. Keep baseline/default behavior unchanged and stop for owner choice.

Muted-circle comparison result: `output/player-identity-preview/` contains two passing native result bundles and two inspected captures: avatar-only `111F5CB2-2C4D-49FC-854F-927B151C98C4.png`, wooden usernames `68695D65-99EC-427D-9680-F8C45BA00E02.png`. Avatar-only leaves more water visible but initials require more identification taps. Username tabs retain more text (Longest…/Definite…/brick_ba… versus prior Lon…/Def…/bri…). Two-digit 10 is legible in both circle treatments; score circles remain inside the rounded corners. Both test routes verify actual-player tap/return, unchanged ocean mount, full AX usernames and VP values, targets and no publication. Comparison does not establish uncoached score recognition, all devices, or expansion gameplay.

Final validation: harness build and both current native routes passed first attempt; layout scan, diff and doc-freshness checks passed. Only whitespace indentation changed after capture. No separate unit/rules/release tests, fresh review or completion gate at this pending owner checkpoint. QA and this execution plan updated; DESIGN/product/rules/architecture unchanged because treatment is unselected and DEBUG-only. Task simulator shut down and Simulator closed; no booted devices. Save comparison on beta-1.2, preserving unrelated build-guide changes.

## Current owner selection — B
Owner approves wooden usernames with muted gold circles. Earlier approval gates above are satisfied for this component. Standard/direct scope: remove score-style/avatar-only branching, retain the selected 140/112pt clamped sizing, 36/30pt visual height and 44pt tap height, correct existing harness expectations, retire the avatar-only route and make selected-B validation run without any style flag. Keep corner layout in its existing DEBUG context; no blanket promotion of surrounding board/hand/build previews. Locked proof: make build, one six-seat selected-B native capture/tap/data/target route, fresh constraint/product-UX review, diff/layout/doc-freshness and completion gate. Initial native attempt plus one diagnosed correction; reuse prior data/privacy and owner-selected visual evidence outside changed default wiring. Preserve unrelated edits.

Selected-B evidence: `make build` passed (`/tmp/player-tabs-selected-build.log`); `output/player-tabs-selected/results/testWoodCornerTabsScoreBadgeSix.xcresult` passed first attempt. Inspected `82478FEA-7CF0-4235-AEBC-431AEB81B773.png`: same approved username/circle treatment and legible 10-point fixture. Runner sets neither retired style flag; source removes both branches. Existing native assertions verify width112, >=44pt targets, full accessible names/VP, tap/return, board identity and no publication. Source retains140pt three/four and112pt five/six geometry clamps; no broader device claim. Simulator shut down and app closed; no booted devices remain. DESIGN/QA/current plans updated; product scope, detail/privacy behavior, Core/transport and architecture intentionally unaffected. Diff/layout/doc-freshness checks passed.

Fresh `player_details_audit` verdict: constraint-auditor PASS and product-UX PASS for NAME-005, no blockers. Reviewer opened raw native result (1/1), selected screenshot and prior approved B reference, final build log, source/harness/catalog and owner-doc changes. New proof is six seats on iPhone17/iOS26.5; other sizing source-reviewed; prior privacy/data evidence reused. No expanded production/device/username/recognition claim.

Selected-B delivery status: owner design decision cleared and default wiring validated. `make completion-gate PLAN=docs/exec-plans/active/long-username-preview.md` passed this plan's contract, then stopped at existing unrelated active-plan metadata errors (missing rationale, invalid profile, standard auditor requirement) and four unowned `docs/design/workbench/ipad/` files (stamp-originals.zip, tree-and-road.png, tree-and-road.pdf, stamps-and-drawing-ideas.zip). Raw log `/tmp/player-tabs-selected-gate.log`. No unrelated repair/deletion attempted. Standard baseline make build passed separately. Overall repository completion is not claimed. Scoped changes saved on beta-1.2; remaining five build-guide edits preserved.
