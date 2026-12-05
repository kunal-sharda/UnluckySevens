# Player details and compact crowded seats

## Purpose and Outcome
Owner approved the corner-seat direction, requested smaller wooden tags with five/six players, and asked to implement the agreed tap details. Move the existing details model/view/avatar into shared production code, connect actual Game Information player rows and preview wooden tabs to that same read-only sheet, and add the missing public resource/held-Dev counts. Keep private VP breakdown owner-only; show avatar/name, public score, held Longest Road/Largest Army titles only, all public played Dev categories and an honest device-saved win rate.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: owner explicitly selected this information and interaction; implementation touches production navigation and private-score presentation. The surrounding board/hand layout remains its separate visual preview, not blanket approval to promote its entire DEBUG dependency chain.

## Context and Boundaries
Use Core/query/public summaries as source of truth. Resolve selected identity from the current game and actual local actor, not caller-supplied local flags; missing/stale IDs fall back to the roster. Closing a sheet opened from the roster returns there; closing one opened from a wooden tab returns to the table. No action publication. No fabricated live stats or invented global win rate. Five/six extra seats remain DEBUG layout fixtures; they do not implement expansion gameplay. Smaller tags use 96×30 visuals and >=44pt touch height when at least five summaries are present; retain typography and full accessible names. Preserve unrelated build-guide edits.

## Plan of Work
1. Promote the shared detail model/view/avatar; wire current-player identity and both entry/return paths.
2. Compact crowded tabs and add readable held counts and semantic score/card accessibility.
3. Validate the frozen proof set, run fresh scoped constraint/product-UX review, record docs/evidence, commit/push and report any independent repository gate blockers.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| PLAYER-001 | mechanical | user; privacy boundary | Shared production model uses actual viewer, current roster, local-only hidden VP, public played counts/road length and saved decided-game win rate | Focused GamePlayerDetailsTests; source review; make build | report:player-details-integration-unit; command:make-build; report:player-details-audit | pass | Four focused tests passed; no Core/protocol changes |
| PLAYER-002 | observable | user | Production Players rows and wooden tabs open the same readable details, correct return target, held counts and all five played categories, stable board/mount/no publication | Two-route native catalog with three captures total | report:player-details-integrated-wood-tabs; report:player-details-roster-corrected | pass | Both native journeys pass; three inspected tab/detail captures, production roster assertions include correct returns, 44pt rows, privacy, board mount and no publication |
| PLAYER-003 | observable | user | Five/six tags shrink while retaining >=44pt touch targets and readable names/VP | Same six-seat native capture and width/target assertions; five-seat metric source review | report:player-details-integrated-wood-tabs; report:player-details-audit | pass | Native width/44pt-target checks and image inspected; same threshold for both crowded layouts |
| PLAYER-004 | judgment | owner approval; selected visual language | Detail hierarchy and smaller tags remain coherent with selected design | Native inspection and scoped fresh product-UX review | report:player-details-integrated-three-captures; report:player-details-audit | pass | All three native images inspected by implementer and fresh reviewer; no new visual direction |
| PLAYER-005 | observable | owner correction | Only held award titles appear; no road/knight count or bonus text under them | Source review of canonical awardLabels and one existing production-roster native route | report:player-award-titles-native; source:GameScreenModelBuilder-public-award-owners | pass | Canonical owner equality feeds the filtered titles; native no-holder local/opponent assertions and one image pass; played Knights remain in Cards played |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:player-details-awards-review |
| product-ux | yes | pass | report:player-details-awards-review |
| behavioral | yes | pass | report:player-details-audit |
<!-- fresh-review:end -->

## Validation and Outcome
Locked before implementation: `make build`; focused GamePlayerDetailsTests (privacy, public counts/history, saved results and stale/unknown member selection); `ui-screenshot-catalog-player-details-integrated.txt` with one compact six-seat/local/opponent journey and one preview-flags-absent production roster journey. Maximum three representative captures per round. Initial attempt plus one diagnosed correction per affected unit/native lane, then stop on repeated harness instability. No retry of the old blocked privateScore AX selector: semantic score groups own the new observable contract. Existing pure Core road query tests are reused unchanged. Run layout/diff/doc-freshness, fresh scoped review, and this plan's completion gate. Known unrelated old-plan/workbench gate blockers must be reported, not silently repaired or deleted.

## Living Record
Shared production model/view/avatar and both entry paths implemented; five/six tags compacted. `make build` passed, GamePlayerDetailsTests passed 4/4, diff check and scoped layout scan passed. Both native routes now pass in clean independent result bundles; fresh constraint-auditor, behavioral and product-UX reviews passed with no blocking findings. Parent visual history: [persistent-hand-build-preview.md](persistent-hand-build-preview.md). The pinned task simulator was shut down and Simulator closed after the contracted native lane; cleanup verified.

2026-12-04 native diagnosis: wooden-tab route passed with three inspected captures. Production roster failed at the first per-player identifier: raw AX hierarchy showed the parent `uls.gameInfo.playerList` identifier inherited by all row buttons. Make the list an explicit containing accessibility element, preserving individual button IDs, and retain 44pt row hit areas. Use the one bounded correction run for the production route only; keep the clean wooden-tab bundle as independent proof. No change to the shared detail sheet/model.

Doc ownership: DESIGN.md owns the shared cream detail hierarchy and crowded-tab metrics; ui-flows.md owns contents/privacy/return behavior; qa.md owns the focused harness route. Parent preview execution state records owner approval. PRODUCT.md/README.md remain intentionally unaffected (same product scope and entrypoint), ARCHITECTURE.md/decisions.md remain unaffected (no boundary or locked rule change), and historical plans are retained. `make doc-freshness`, `git diff --check`, and scoped layout detection passed.

Final evidence: `output/player-details-integration-unit.xcresult` (4/4), `output/player-details-integrated/results/testWoodCornerTabsPlayerDetails.xcresult` (1/1), and `output/player-details-roster-corrected/results/testPlayerDetailsProductionRoster.xcresult` (1/1). Initial failed roster bundle is diagnostic only. Final `make build` passed (`output/player-details-roster-corrected/build.log`). Three native captures under `output/player-details-integrated/attachments/testWoodCornerTabsPlayerDetails/` inspected for readable six-seat tags, local shown/hidden score and public-only opponent detail contents. These are ignored local evidence, not durable binary references.

Fresh review (`player_details_audit`, independent context): PASS for constraint-auditor, behavioral and product-UX on PLAYER-001–004. Reviewer opened final build log, focused unit summary/test tree, both clean native summaries/test trees, initial diagnostic hierarchy, all three captures and final source/docs. Verified current actor/roster privacy, public projections and saved-record scope, both return paths/no publication, five/six shared sizing, 44pt targets and readable hierarchy. Limits: iPhone 17/iOS 26.5 fixture evidence; five-seat metric source-reviewed; no generalized device or expansion gameplay claim.

Delivery status: implemented and scoped checks/reviews passed; repository completion remains blocked. `make completion-gate PLAN=docs/exec-plans/active/player-details-integration.md` passed this plan's contract but stopped in the repository harness audit on existing unrelated active-plan schema errors (missing rationale, invalid profile, standard auditor requirement) and four unowned `docs/design/workbench/ipad/` files (`stamp-originals.zip`, `tree-and-road.png`, `tree-and-road.pdf`, `stamps-and-drawing-ideas.zip`). No unrelated plan/artifact cleanup was performed. Standard baseline `make build` was run separately and passed after the roster correction. Final doc freshness and diff checks passed. Simulator cleanup verified no booted devices. Coherent changes delivered on `beta-1.2`; remaining build-guide edits preserved.

## Current correction — held award titles only
2026-12-04 owner correction: Longest Road/Largest Army label denotes ownership, not progress. Keep standard/direct profile. Render only titles present in existing public awardLabels; remove counts, icons and +2 VP copy from that section. No model/Core/privacy/navigation changes. Locked proof: `make build`, source review of holder/title mapping, existing production-roster route with no-holder assertions and one local-sheet capture; fresh constraint/product-UX review, diff/doc-freshness and completion gate. Initial native run plus one diagnosed correction maximum. Prior integration proof remains applicable outside this presentation correction; preserve unrelated dirty files and known gate blockers.

Award correction evidence: `make build` passed (`/tmp/player-award-titles-build.log`); production-roster native route passed first attempt (`output/player-award-titles/results/testPlayerDetailsProductionRoster.xcresult`), including owner-only score, held/played cards, no unearned award titles, return targets, mounted board and no publication. Inspected `826BD2A4-9673-4305-8F3F-DE43BC599882.png` in its exported attachments. Source confirms awardLabels originate from canonical longestRoadOwner/largestArmyOwner equality; held titles render as plain Text only. No model/unit changes, prior model proof retained. Layout/diff/doc-freshness checks passed. Used simulator shut down; Simulator closed; no booted devices. Long-name behavior question answered from current one-line tabs/two-line sheet code; no name-layout changes in this correction.

Fresh award correction review: `player_details_audit` returned constraint-auditor PASS and product-UX PASS for PLAYER-005 after opening final source/owner docs, native result (1 passed/0 failures), the single capture and build log. Held mapping/title-only display source-reviewed; no-holder local/opponent states observed on iPhone 17/iOS 26.5. Prior privacy/navigation review remains applicable; no broader device or long-name proof claimed.

Award correction delivery: selected-plan contract passed; overall completion gate still blocked by the same unrelated active-plan metadata and four unowned workbench files listed above (`/tmp/player-award-titles-gate.log`). Scoped build/native/review checks passed. DESIGN, UI flows and QA owner docs updated; architecture/rules/README unchanged, historical cleanup deferred. No extra model tests or broad release checks run for this presentation-only correction.

Current corner styling follow-up: owner selected B (wooden usernames and muted gold score circles). The canonical 140/112pt default and retirement of alternative style switches are tracked in [long-username-preview.md](long-username-preview.md); prior 96pt crowded-tag evidence above remains historical. Shared detail/privacy behavior is unchanged.
