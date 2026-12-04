# Long usernames on wooden player tabs

## Purpose and Outcome
Show actual app truncation with recognizable medium/long usernames before the owner accepts the treatment. Use existing components, colors, widths and typography; no inferred first names or tiny text.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: owner requests a visual check of a high-judgment truncation treatment; fixture/harness only until owner selection.

## Context and Boundaries
Extend the existing four-player fixture with usernames, retaining actual membership and public/private game data. Five/six remain presentation stress seats. Production details and layout remain unchanged. Preserve unrelated build-guide edits. Parent: [player-details-integration.md](player-details-integration.md).

## Plan of Work
1. Add an isolated long-username fixture and two existing-harness routes for four/six seats.
2. Capture four-seat table, six-seat table, and tapped long-username details (three images total); inspect and show the owner.

## Approval Gate
Stop after these native captures for owner visual selection. No final fresh review, completion gate, or production changes while selection is pending. Maximum initial round plus one diagnosed correction.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| NAME-001 | observable | user | Real four/six-seat layouts demonstrate actual ellipsis with avatar and VP retained; tapped detail shows the chosen sample username | Two-route native harness, three inspected screenshots, target/data/return checks | report:long-username-preview-four-six-and-detail | pass | Both native routes passed; all three images inspected; width/44pt targets/full AX names/VP/board-mount/no-publication assertions passed |
| NAME-002 | judgment | user | Truncation looks acceptable on the wooden tabs | Owner screenshot review | report:pending | pending | Stop before production decisions |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | Deferred until owner selection/integration |
<!-- fresh-review:end -->

## Validation and Outcome
Locked proof: native catalog builds via gen.sh and checked-in harness; two routes, three captures; no duplicate unit/rules/release tests for fixture-only work. Check diff and doc freshness, then commit/push preview and shut down the used simulator. Existing unrelated gate blockers remain outside scope.

## Living Record
Native preview captured; awaiting owner visual selection. Current tabs have one-line tail truncation; detail heading has a two-line limit. This comparison does not promise unrestricted full names or test all username lengths/devices.

2026-12-04 result: harness build plus both native routes passed on the first round. Raw bundles and three images live under ignored `output/long-username-preview/`. Four-player capture `6B18F215-F01A-432F-AB34-6E1F2EEA8F38.png` shows Lon…/Defi…/bric…; six-player `2040741B-A3E2-4C2F-9082-1303F7CFA7FC.png` shows Lon…/Def…/bri…. Tapped `A3E3E6D4-6F5E-4C65-9CFD-31EA3C83A82A.png` reveals the sample full username but wraps it awkwardly with a system line-end hyphen. These are observed design limitations, not approved polish. Recommendation for next owner-directed round: increase the share of the tag available to the username and improve full-name heading layout; no production edits made here.

Doc freshness: QA owns the new reusable catalog; this plan owns findings/selection. DESIGN, product flows, architecture and rules intentionally unchanged because this is fixture-only evidence of existing behavior. Diff/doc-freshness passed. No broad tests, final review or completion gate while owner selection is pending. Task simulator shut down and Simulator closed; no booted devices remain. Unrelated build-guide files preserved.
