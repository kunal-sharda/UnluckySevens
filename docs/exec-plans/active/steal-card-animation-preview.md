# Steal-card animation integration

## Purpose and Outcome
Owner approved the dimmed native card fan/reveal on December 7 and asked to continue with real seven/Knight wiring and consider contextual tutorial placement. Promote the approved composition; preserve Core RNG, private reveal and accepted-only publication. Related Dev issue #14, tutorial issue #55 and event idea #61; public transcript secrecy remains #17. No broader event choreography or issue closure.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: approved presentation now needs publication, retry and privacy integration with bounded native proof.

## Context and Boundaries
Prior DEBUG preview passed both routes initially; final brightness correction passed Knight, seven recapture blocked by host expansion. Owner approved inspected native video. Production must stage a choice before send, ignore visual card index for RNG, publish once, and reveal only after accepted handoff. Rejected sends allow retry; changed game/actor/state invalidates stale choices. No protocol/Core changes, opponent resource reads or public face-up reveal. Reduced Motion avoids spatial transforms; Skip Animations avoids delay. Zero-victim Knight remains immediate existing action. One-card victim uses one back; large hands use up to five representative backs.

## Plan and Locked Proof
1. Add pending steal presentation and accepted receipt at existing publication boundary, use shared native component in shell, remove duplicate DEBUG artwork implementation.
2. Review existing tutorial coverage and record proposed placements/copy in this plan and shipped behavior in owner flow docs. New tutorial surfaces are not implicitly approved: retain existing standalone lessons, propose first-use contextual triggers without adding a competing popup during steal animation.
3. Run GameStealPresentationTests, StatePublicationHandoffTests and GameMotionPolicyTests. Run two native production journeys: seven victim pick/publication and Knight pick/publication, including fan/reveal captures (maximum three screenshots), canonical revision and resource evidence. Initial plus one diagnosed retry per route, no unrelated harness repair. Source review covers stale/context/failure/zero/single/capped-hand behavior and accessible labels; focused tests must cover failure/exact-once/private accepted receipt.
4. Fresh constraint/security/product review, doc/diff checks, completion gate once, scoped commit/push and simulator cleanup. Preserve unrelated build-guide edits.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| STEAL-001 | mechanical | owner; architecture | Core randomness, accepted-only private receipt, exact-once submission, failure/stale safety | Focused transaction/model tests and source review | report:16-focused-tests-pass; file:MessagesExtension/Tests/GameStealPresentationTests.swift | pass | Fresh privacy review passed |
| STEAL-002 | observable | owner | Real seven and Knight pick/reveal/transfer with one canonical publication | Two production harness journeys and native images/video | report:output/steal-production-final-two-native-passes | pass | Seven rev13 to14 and Knight rev9 to10; private resource transfer and one Knight consumed |
| STEAL-003 | judgment | owner | Approved dimmed tabletop composition preserved with motion policy and accessible controls | Owner preview approval plus fresh integrated visual review | report:owner-approved-preview-2026-12-07; report:steal_fresh_review-pass | pass | Three native captures independently inspected |
| STEAL-004 | mechanical | repo workflow | Flow/design docs current; tutorial placement findings recorded | doc-freshness and diff check | file:DESIGN.md; file:docs/product-specs/ui-flows.md; report:doc-freshness-pass | pass | Production guidance current; proposed tips recorded without adding categories |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:steal_fresh_review |
| product-ux | yes | pass | report:steal_fresh_review |
<!-- fresh-review:end -->

## Living Record
Owner visual gate cleared. Existing discard submission and robber continuation are already production-integrated with native proof in approved-table-ui-integration.md. Existing standalone tutorial has discard, robber move and victim lessons; contextual tip category coverage currently stops at building/dev purchase/timing/VP. Production flow/design owner docs will change; architecture/rules remain unchanged. No historical cleanup.

Implementation: shared production card view, ephemeral VM pending draft, accepted-only own-hand delta receipt, failure retry and context invalidation. DEBUG fixture wrapper reuses real component. Native Knight test targets a Core-selected eligible tile through DEBUG coordinates, never bypassing actual board/card controls.

Tutorial placement proposal (not new shipped categories): standalone discard/move/victim lessons already exist. First actionable discard can teach “Choose half your resource cards to return to the bank.” beside the existing exact-count composer. First robber movement can teach “Move the robber to a glowing tile. It stops that tile producing.” before selection. First victim selection can teach “Choose a neighboring player to steal from.” The fan itself needs only Choose a card / From [name]; no competing popup during reveal. Proposed first-use local learning and existing global/topic controls need an explicitly reviewed cadence before implementation, per ui-flows. Do not conflate these proposals with existing contextual categories (Build Costs, Dev purchase, action timing, VP).

Focused GameStealPresentationTests, StatePublicationHandoffTests and GameMotionPolicyTests passed in DerivedData/StealIntegration/Logs/Test/Test-UnluckySevens-Workspace-2026.12.07_00-02-29--0800.xcresult. Before native build, preserve existing Knight publication status string and suppress automatic purchase teaching while steal modal is active. These are source-review integration corrections, no scope growth.

Fresh source review found pending private presentation was not cleared by host willResignActive or conversation identity invalidation. Correct those lifecycle boundaries and add two focused tests under the already locked stale/reopen constraint. Current native run uses the prior frozen binary; it cannot prove those new branches. Live ticket read confirms #15 is lifecycle-menu receipt acceptance and unrelated to this steal slice; no update/closure of #15.

Initial seven native run failed its reveal assertion (output/steal-production). Inspected raw activities, failure hierarchy/still and recording frames70.8–73.5: fan appears, selection applies one resource but disappears immediately. Diagnosed DEBUG local handoff ordering: sendEnvelope without completion installs successor via applyUXTestingEnvelope before onAccepted, prematurely clearing pending receipt. Production async tests use accepted-before-install. Correct local fixture acceptance ordering and add synchronous UX regression. This is a harness-semantics correction to existing receipt proof; one bounded seven retry remains, Knight initial still pending.

All 16 final focused tests pass (10 steal,2 handoff,4 motion) in /tmp/steal-model-tests-final.log. Existing standalone Choose a Victim lesson copy now names the face-down-card step; no new tutorial popup/category or cadence implemented. This copy-only edit postdates frozen native build, does not alter either captured flow, and will be covered by final standard build.

Final native seven and Knight journeys passed in output/steal-production-final with matching built/installed executable hashes. All three images inspected by parent and fresh reviewer; accepted resource remains opaque. Canonical evidence proves seven rev13→14 and Knight rev9→10, each own sheep5→6/victim8→7, Knight1→0 and robber17→0 for Knight. Fresh constraint/privacy and product-UX review steal_fresh_review passes. Focused final result: DerivedData/StealIntegration/Logs/Test/Test-UnluckySevens-Workspace-2026.12.07_00-08-35--0800.xcresult (16/0). No physical/network or full AX matrix claimed. Issue55 placement proposal updated and exact body/state read back, remaining open; no new cadence implemented.

Final standard simulator build passed (/tmp/steal-final-build.log), including tutorial wording. Doc-freshness and diff checks pass. Final native recording reveal/finished frames inspected. Task simulator DECD82B7-69B6-4343-B201-01797C544C6A shut down and Simulator process absent. Owner docs updated: DESIGN and ui-flows; architecture/rules/README intentionally unaffected, no historical cleanup. Issue61 now records the approved scoped integration, staying open for broader event candidates; issue55 holds tutorial proposals.

Completion gate run once: selected standard verification contract passes, repository harness audit fails on pre-existing unrelated plan metadata (missing rationale, invalid profile, standard auditor not required) and four unowned docs/design/workbench/ipad files. Full log /tmp/steal-completion-gate.log. No unrelated edits/deletion or repeated gate run. Scoped implementation is verified; repository-wide completion is not claimed. Final source saved on beta-1.2 with unrelated build-guide edits preserved.

Owner correction, December 7: next pass is contextual tutorial tips during real gameplay, not implementing or reviewing the standalone tutorial walkthrough. Mistaken opening-group capture was local diagnostic work only; its new harness method and temporary plan were removed, with no production changes. Review existing four tip categories plus useful gaps in gameplay order, discussing trigger, placement, copy, dismissal and repeat cadence before implementation. No first-use cadence is approved by this correction. PDF title audit confirmed main non-tutorial groups covered at group level, while retired Strategy/Games pages are obsolete; that does not erase outstanding verification gaps.

Contextual tips review, December 7: first discussion group uses the three existing production Build Costs / available-build chooser / road-placement captures from output/approved-table-wiring/build-reference-corrected. These are December 5 native captures, not new renders; their header Players icon predates its subsequent removal. Proposal only: teach the Build Costs entry with a short anchored callout before opening the reference, optionally explain that the chooser contains currently buildable pieces beneath its title, and explain tap-to-select/tap-again-to-confirm immediately above Cancel Build during placement. Keep the reference itself free of redundant explanatory overlays. Candidate copy: “Check costs and points here.” / “Choose a piece you can build now.” / “Tap a highlighted spot, then tap again to build.” First-use-only cadence, dismissal, exact placement and whether the chooser needs any tip remain unapproved. No UI edits, new categories, simulator run, or acceptance claim; #55 remains the contextual tips owner, #13 the cost/build behavior owner. Product/design/QA owner docs intentionally unchanged pending user review.
