# 5896 Edition

## Purpose and Outcome

Give friends the option to play their apartment rule in a new match. [Issue #45](https://github.com/kunal-sharda/UnluckySevens/issues/45) belongs to Pre-public — Expanded player experience. The earlier [intake](variant-feature-request-intake.md) covered tracking only.

## Execution Settings

- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: Timing changes the economy and steal eligibility. Agree on the rule before changing canonical game state.
- Approval gate: pending user rules decision.

## Context and Boundaries

Keep Standard as the default and preserve existing matches. The host selects 5896 Edition before inviting. Every participant sees the edition and rule before joining. Freeze the selection for the match. Core owns payouts and validation. Transport must reject unsupported editions on older clients. Messages presents Core results without exposing private hands.

## Approval Gate

Round one of two. User reviews this example and the edge cases before production, fresh review or the final gate.

Maya has a city and a settlement touching the desert. Sam has one desert settlement. Jo has none. Sam moves the robber to ore. Under the proposed immediate rule Maya and Sam each take one ore from the bank and Jo gets none. Rolling that hex later pays no desert bonus. Under the alternative, neither gets anything on movement and both take one ore each time that number rolls while the robber stays there.

Proposed immediate ordering: finish any discards, move on a seven or Knight, pay all eligible active players if the bank can cover everyone, then resolve normal stealing using the resulting hands. No initial payout, back pay for later builds, or bonus on a move to desert. Ordinary blocking and victory rules continue. No combinations with other house rules.

## Milestones / Plan of Work

1. Confirm payout and ordering with the owner. Update decisions and MVP scope for the opt-in exception after approval.
2. Lock the implementation proof set, including named tests and simulator routes. Implement immutable match selection, compatibility, Core transition and replay checks. Update architecture.
3. Add lobby, reference, gameplay and public transcript feedback. Update UI flows and QA. Verify and review.

## Verification Contract and Fresh Review

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| ED-001 | judgment | User and #45 | Trigger, cap, recipients and ordering agreed | User review of worked example | pending | pending | Rules gate |
| ED-002 | mechanical | #45 | Each resource, desert, cities, multiple owners, shortages, seven and Knight conserve cards | Core reducer and transition tests | pending | pending | After approval |
| ED-003 | mechanical | #45 | Immutable opt-in, legacy standard, unsupported clients and duplicate replay safe | Codec and session reconciliation tests | pending | pending | After approval |
| ED-004 | observable | #45 | Participants see edition and accurate public feedback | Messages simulator catalog and multiplayer replay | pending | pending | After approval |
<!-- verification-contract:end -->

<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | After approval |
| behavioral | yes | pending | After approval |
| product-ux | yes | pending | After approval |
<!-- fresh-review:end -->

## Living Record

2026-12-30. Checked #45, the intake, decisions, MVP exclusions, settings summary and robber reducer. The reducer currently calculates eligible victims at movement. Paying first could make a previously empty adjacent hand stealable. The issue's live milestone supersedes the historical unscheduled intake.

## Validation and Outcome

Checkpoint proof limited to issue readback, comparison with the reducer and settings, worked example, scoped whitespace and doc freshness. No runtime change or simulator work before rules approval.

Scoped whitespace and make doc-freshness passed. Knight resolves theft inside the same action, while seven uses a separate victim selection. Both paths need the agreed ordering.
