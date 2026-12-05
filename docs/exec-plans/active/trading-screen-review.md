# Trading screen review

## Purpose and Outcome
Show the owner the next logical screen group using real native trade components in the current corner-player table comparison: trade chooser, Give/Get composer, and incoming offer. This slice captures the current design for critique; it does not change trade behavior.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: visual review of meaningful UI needs native evidence and owner judgment, while the requested work is capture only.

## Context and Boundaries
Use existing four-player and incoming-offer fixtures. Keep the selected wooden usernames/score circles via the existing DEBUG corner-table flag chain. Preserve unrelated build-guide edits. No publication, protocol, Core, production layout or trade semantics changes. Bank/port trading is the subsequent review group. Owner flow: [Trade](../../product-specs/ui-flows.md#trade).

## Plan of Work
1. Add two focused capture routes and a catalog using existing fixture/components.
2. Capture at most three states, inspect them, and present concise critique.
3. Record evidence, commit/push the capture harness, clean up the simulator and pause for feedback.

## Approval Gate
Owner feedback determines the next design change. Three representative screenshots maximum per round, two rounds before reconsidering scope. No productionization, fresh review or completion gate while the visual decision is pending.

## Verification Contract and Fresh Review
Frozen proof: two-route native catalog `scripts/ui-screenshot-catalog-trading-review.txt`, `git diff --check`, `make doc-freshness`, screenshot inspection and simulator cleanup. Initial capture attempt plus one diagnosed corrective retry; no adjacent behavioral suites or full build duplication beyond the runner's build-for-testing.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| TRADE-REVIEW-001 | observable | user request | Show actual chooser, populated composer, incoming offer with current comparison flags | Two-route native catalog; inspect three captures | report:trading-screen-review-native | pass | Three captures inspected; incoming waiting phase retains older layout despite flags |
| TRADE-REVIEW-002 | observable | capture-only scope | Capture taps do not publish a move or trade | Before/after action evidence in both routes | report:trading-screen-review-native | pass | Both routes passed unchanged action evidence |
| TRADE-REVIEW-003 | judgment | user request | Owner critiques this group before redesign or next group | Owner feedback | report:pending | pending | Explicit review checkpoint |
<!-- verification-contract:end -->

<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | Deferred until an approved integration slice |
| product-ux | yes | pending | Owner visual checkpoint first |
| architecture | no | not-applicable | No runtime boundary changes |
| behavioral | no | not-applicable | Capture-only; no gameplay changes |
<!-- fresh-review:end -->

## Living Record
### Progress
- 2026-12-04: Read current Trade flow, fixture registry, capture harness and preview flag setup. Locked capture-only proof before editing.
- 2026-12-04: Initial native run passed both routes, exported exactly three screenshots; inspected each. No rerun required. `make doc-freshness` and `git diff --check` passed.
- Task simulator shut down and Simulator quit; cleanup check reported no booted devices.
### Decisions
- Start with chooser/composer/response; defer bank/port flow to the next group.
### Discoveries
- Existing trade capture routes use older table composition or tutorial navigation. New focused routes reuse production trade components with the current DEBUG table layout.
- Native review exposes a phase inconsistency: outgoing chooser/composer use corner-player layout, but incoming response uses the existing waiting-player shell (large bank, no corner tabs, Hand/Pending below). Do not imply the preview flags integrate that phase.
- Opening Trade replaces the persistent hand; the Give/Get panel covers most of the board and repeats selected totals alongside owned/selected card counts. Incoming exchange cards are comparatively small and lack explicit local Give/Get wording. These are critique findings, not permission to redesign in this capture slice.

## Validation and Outcome
Native proof: `output/trading-screen-review/run-manifest.txt` records both routes passed and matching built/installed extension hashes. Local ignored attachments: chooser `F6A4024C-58AF-4C8F-B47D-D52506BADB03.png`, composer `A5CE29BE-A2F3-4891-8E92-77607273A192.png`, incoming `90CEFAA7-8264-47FA-9D32-367A2A4AFC06.png` under their route directories. These binaries are scratch evidence, not durable tracked design dependencies. Build-for-testing and two capture journeys passed; no trade publication or acceptance was exercised. Owner critique pending; fresh review and completion gate intentionally deferred at the visual checkpoint. QA and this plan updated; product/design/architecture owner docs intentionally unchanged because behavior was not changed. No historical cleanup needed.
