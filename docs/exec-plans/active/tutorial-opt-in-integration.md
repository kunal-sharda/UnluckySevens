# Tutorial opt-in integration

## Purpose and Outcome
Wire the owner-approved first-lobby teaching choice into local preferences, then return to the separate contextual tips visual review. Related #55 and tutorial-opt-in-preview.md. User explicitly approved production wiring on 2026-12-07; approved latest copy and adjacent info icon are retained.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: approved visual composition, bounded local preference and presentation behavior.

## Context and Boundaries
Shared AppPreferences owns decision and global switch. New profiles without a stored global preference or handled marker remain undecided and receive no automatic teaching. Existing explicitly stored global true/false is treated as a prior decision and skips the prompt. Topic choices, learned card types, animation settings and canonical game/transport state are preserved. Only an expanded lobby with no utility sheet can offer the prompt; game/transcript/compact routes do not. DEBUG preview remains isolated and nonpersistent. Header info joke/glasses state remains local.

The copy's contextual info-button guidance is a dependency on the upcoming gameplay-help pass. This integration does not add those controls and is not a standalone release-readiness claim.

## Locked Proof and Plan of Work
1. Implement persistent decision and migration; share the existing preferences instance with lobby, gate eligibility in root; retain isolated DEBUG preview.
2. Focused AppPreferencesTests: fresh undecided/suppressed teaching, accept/decline/recreation, explicit legacy on/off, topic/learned-type preservation, Settings changes after choice; retain existing teaching tests with explicit opted-in baseline.
3. Two canonical native paths without preview flag: accept/reopen/Settings changes and decline/reopen/manual Rules+Help access. Native checks require unchanged canonical diagnostics and one-time dismissal. At most 3 captures total: accepted opt-in composition, declined manual rules, optional existing clean setup state for next review. Use existing fixture route, no new contextual UI. Both routes start with absent global/handled keys; all unrelated screenshot catalogs explicitly seed a decided profile to preserve intended baseline.
4. Canonical scripts/gen.sh and screenshot harness only. Initial plus at most2 diagnosed retries per route. Scoped unit test/build, native paths, diff/doc freshness, simulator shutdown and Simulator exit verification. No full-release tests or claims.
5. Parent supplies fresh independent constraint/behavior review and completion gate after evidence. Scoped commit/push after validation; no completion language before parent gate.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OI-001 | mechanical | owner | Persist choice, migrate explicit legacy setting, preserve topic/learned data | Focused preference tests/source | report:preference-tests-19-pass | pass | Local preferences only |
| OI-002 | observable | owner | Expanded first lobby only, both choices persist, Settings/Rules remain usable, no game mutation | Two native production routes and source | report:production-opt-in-routes | pass | No preview flag |
| OI-003 | judgment | owner | Approved copy/composition retained | Prior owner approval plus integration captures | current chat | pass | No new visual direction |
| OI-004 | mechanical | owner | No new gameplay info controls, documented copy dependency | Diff and owner docs | docs/product-specs/ui-flows.md | pass | Separate next pass |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:opt_in_fresh_review |
<!-- fresh-review:end -->

## Living Record
Plan locked before implementation. Preserve unrelated build-guide edits. ui-flows owns behavior/migration; DESIGN owns approved visual treatment. QA unchanged unless reusable harness policy changes. Preview plan gets supersession note only.

## Validation and Outcome
Scoped unit/native evidence and independent review pass. Completion gate accepted this plan’s contract, then stopped at unrelated repository harness-audit findings; see final gate record below. No full completion or release-ready claim.

Initial focused unit command stopped at compile: observable init read tutorialOptInHandled before skipsAnimations initialized. Product compile issue, not harness. Correction uses the local migration value for init persistence; no runtime behavior or proof expansion. Retry focused unit lane once after canonical regeneration.

Focused AppPreferencesTests retry passes: 19 tests, zero failures/skips, result at DerivedData/TutorialOptInUnit/Logs/Test/Test-UnluckySevens-Workspace-2026.12.07_19-37-09--0800.xcresult. Cases cover fresh suppression without consuming teaching; both choices/recreation; explicit legacy on/off; topic/learned-kind/intro/animation preservation; later Settings edits; existing per-turn/type cadence. Two production native routes running in output/tutorial-opt-in-production. Optional setup capture omitted to keep this integration lane limited to its required journeys. Parent initiated independent read-only review.

Parent requests current clean setup image for the next review because old captures predate the table pass. Existing multi-setup route emits three captures; use its existing loadCleanSetupGameplaySlice helper in one bounded capture-only route after integration (current settlement state, no info controls yet). This consumes the optional third capture, rather than extending product or interaction scope.

Both production routes pass first attempt in output/tutorial-opt-in-production (testTutorialOptInProductionAccept and testTutorialOptInProductionDecline xcresults). Manifest records matching built/installed extension SHA256 a287a89d53813599306137d35d6c9ca4a1baf1825a99742a06bccf3c5d6dddeb. Each launch preference snapshot has fixture/actor only, with no preview/global/handled keys, proving use of the production undecided path. Native paths verify choice dismissal, disabled underlying Start, unchanged canonical diagnostics, one-time behavior after Messages termination/recreation, persisted on/off Settings state, continued Settings edits, and manual Setup rules/Help after decline. Both images inspected: approved copy/adjoining icon retained and expanded Rules readable. Source gates the prompt reactively on expanded lobby without utility; active game and compact/transcript paths do not handle a decision. No real-device or new contextual-control claims. Current setup-only third capture pending.

Fresh independent constraint/behavior review by opt_in_fresh_review passes with no blocking findings. Reviewer inspected source/test diff, raw 19-test unit xcresult, both successful production xcresults, preference seed snapshots, matching executable hashes and both screenshots. OI-001–004 pass; excluded route gating is source-backed. Reviewer confirms no new gameplay help controls or rules/protocol mutation and documented release dependency. Optional setup capture is outside this settled opt-in verdict. Parent completion gate remains pending.

Optional current setup capture passes first attempt in output/tutorial-tip-current-setup. Image inspected: current wooden corner roster/cream avatars, setup order/status, legal corner highlights and existing pieces; no added contextual info UI. Three representative final captures total across this slice. Task simulator DECD82B7-69B6-4343-B201-01797C544C6A shut down, Simulator process absent, booted inventory empty. Owner docs changed: ui-flows for decision/migration and help dependency, DESIGN for approved composition, active integration/preview plans for execution/supersession. Architecture, decisions, PRODUCT and QA intentionally unchanged: no boundary/rules contract or validation-policy change. No historical rewrite beyond preview supersession. Diff/doc freshness passed; parent owns completion gate and final result recording before scoped commit.

Parent ran make completion-gate PLAN=docs/exec-plans/active/tutorial-opt-in-integration.md. The selected plan verification contract PASSED. The gate then stopped at the existing unrelated harness audit: other active plans lack rationale/profile/required-auditor entries, and four iPad workbench artifacts are unowned. No gate build launched. Scoped unit/native builds, tests, review and doc checks above remain valid; these unrelated audit findings were not edited or silently bypassed. Commit/push only this integration’s 12 owned files, preserving all five unrelated build-guide changes. Full completion-gate and release-readiness claims remain withheld.
