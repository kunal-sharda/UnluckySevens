# QA

This is a living document. Update it whenever UI scope, Messages behavior, validation lanes, or device expectations change. Do not rely on chat memory for what needs to be tested.

## Guide Map

- [Constraint verification](constraint-verification.md): completion contracts, evidence classes, reviewer routing, and completion language.
- [Messages host and gameplay lessons](messages-host.md): durable platform, transport, state, layout, and interaction knowledge.
- [Single-device UX Lab](ux-lab.md): fixture coverage, screenshot controls, limitations, and simulator capture workflow.
- [Device and simulator runbooks](device-runbooks.md): real-device checklists, manual simulator lanes, and host-stability regression checks.

## One-Device and Two-Device Routing

For streaming patches, distinguish existing package/simulator tests (`make test-quick`, `make test-full`, `make practical-gate`) from physical hardware testing. The [device runbook](device-runbooks.md#executable-route-commands) documents the physical probe/invite driver with passing development-device evidence, a remote-human joined-bubble continuation with passing host-reopen hardware evidence, and an explicitly manual evidence recorder. The redundant `test-one-device` wrapper was removed; no gameplay coverage was lost. The remote phone still responds manually; fully unattended second-device automation is deferred beyond Beta 1.1. #49 targets automated home-side steps with explicit remote-human checkpoints.

Select only the evidence required by the change and its locked plan; these routes do not add both lanes to every patch or waive a required lane. Three-account concurrency, exact-build provenance, installed-TestFlight evidence, existing completion gates, and retry budgets remain unchanged. Both streams are evidence routes, not scheduled background tasks.

## Issue closure and visible evidence status

Owner-approved policy, 2026-12-07: before public launch, close implemented product tickets after extensive, issue-scoped simulator verification. Lock proof covering the acceptance criteria, production-control journeys, relevant negative/boundary states, regression and accessibility/layout risks; a build or screenshot alone is insufficient. Require two-device evidence before closure only where the particular acceptance risk cannot be established locally (for example an unresolved recipient-only failure or actual delivery behavior). Record why that exception is needed. Beta testers may supply the remaining candidate/real-world evidence.

Separate implementation closure from field validation. Before closing a simulator-verified ticket with deferred device checks, add an explicit linked row in the milestone’s verification ticket identifying the source ticket, scenario, candidate/build when known, and pending result. Closing the source ticket does not close that validation work or certify release readiness. An unexplained original failure remains investigating unless its reproduction/fix is established; related passing tests are insufficient. Amend older ticket-specific device closure wording explicitly when applying this policy, preserving its evidence/history.

After public launch, product-fix closure requires two-device verification of the applicable gameplay/Messages flow in addition to scoped automated/simulator proof. Manual second-phone or beta-tester runs qualify with build identity, steps and observed results; full two-device automation is not required. Documentation-only tracking changes need no device run. Release packaging, privacy and release-critical gates remain separate.

Use one `implementation:` label and one `validation:` label on each triaged product issue:

- `implementation: needed`: accepted scope is not integrated; draft branches do not count.
- `implementation: partial`: some accepted scope is integrated, with remaining work.
- `implementation: implemented`: accepted scope is integrated; verification can still be pending.
- `implementation: investigating`: the reported failure or remaining cause is unresolved, even if a related fix landed.
- `validation: pending`: no applicable passing proof recorded for the accepted implementation.
- `validation: scoped tests passed`: some applicable tests/journeys pass, but the full closure proof is unfinished.
- `validation: simulator verified`: all contracted simulator acceptance passes, with linked evidence and any deferred device row in the milestone’s verification ticket.
- `validation: two-device verified`: the contracted two-device flow also passes; this does not imply unrelated multiplayer cases passed.

Pure verification, decision-document and release-coordination tickets may omit implementation labels when they have no coding deliverable; use validation status against their own acceptance. Closed consolidation records must not receive implemented/verified labels merely because they are closed. Type labels describe the work: `bug` for incorrect behavior, `enhancement` for added capability, `tech debt` for internal maintenance, `test gap` for missing coverage, `documentation` for document deliverables, `accessibility` for explicit inclusive-design work, and `epic` for coordinated child work. Do not add `test gap` to every untested feature. Unused triage/contributor defaults remain available without mandatory use.

Labels summarize evidence, not release membership; milestones still own release scope. Put a short current implementation/evidence/next-check block at the top of the issue. Retain exact evidence and limitations below. Use one verification ticket per milestone for deferred device and beta checks. [#8](https://github.com/kunal-sharda/UnluckySevens/issues/8) covers Beta 1.1 and [#63](https://github.com/kunal-sharda/UnluckySevens/issues/63) covers Beta 1.2. Link the verification ticket from each source issue. Record failures there and reopen the source defect or link a new distinct defect as appropriate.

## Diagnostic TestFlight candidate versus milestone release

Owner-approved revision, 2026-09-28: a diagnostic beta may be distributed to collect evidence for open bugs. It does not need every milestone ticket, three-/four-account scenario, completed match or second automated device to pass before testers can install it. Use the shared [Beta 1.1 testing and delivery plan](../exec-plans/active/testing-streams-implementation.md).

**Before a diagnostic candidate upload**, lock the candidate scope and use a standard/direct candidate contract containing:

1. Exact frozen source and unique app build, included fixes, known failures, affected test list and candidate-specific test instructions. Do not label a dirty build as a clean commit; later milestone work is excluded unless deliberately included.
2. Passing focused tests for changed behavior and the standard completion gate. Reuse applicable evidence; do not rerun unrelated catalogs or every child plan. A demonstrated regression affecting safe installation, data integrity, privacy or the intended diagnostic journey remains a blocker.
3. Explicit Release archive/package inspection: app/extension identities, version/build/candidate metadata, signing/provisioning, required privacy manifest, encryption declaration and absence of DEBUG fixture controls. An unsigned build alone is not distribution proof.
4. A local launch/open smoke for the candidate's intended entry and changed diagnostics path, plus reviewed export contents/error behavior when diagnostics changed. Existing unchanged-path evidence can be reused with an applicability rationale. Actual installed-TestFlight receipt/export checks occur after distribution.
5. Accurate privacy disclosures/policy link, explicit user-initiated diagnostic sharing, known-issue/test notes, intended tester group, and a recorded recovery plan (retain prior build, stop further distribution if the candidate breaks the smoke). Do not promise an automatic downgrade or restored iMessage identity after reinstall.

Finish this candidate contract before claiming ready to upload. Unrelated blocked child contracts remain notices; they do not block a diagnostic candidate. App Store processing/review and tester installation still need observed confirmation after upload. A diagnostic candidate can include the join/trade fixes with physical acceptance explicitly pending.

**After distribution**, verify phone update/install and run the shared two-device smoke and independent report comparison. Friends supply the three-/four-account and full-match evidence. Failed product checks remain open and drive fixes in another candidate. Candidate distribution alone does not close implementation or validation tickets; apply the issue-closure policy above.

**Before milestone completion or public release**, retain release-critical validation, candidate coverage and issue-specific acceptance. Select the required device matrix by the pre-launch risk policy above rather than treating every deferred beta check as a release blocker. Run `make release-gate PLAN=<release-critical-plan>` and that contracted matrix. No required final product/privacy check is deleted by distributing an earlier diagnostic build.

## Practical Gate

The practical gate is the exhaustive release-sized lane for the current MVP engine baseline:

```bash
make practical-gate
```

Expanded gate:

```bash
bash ./scripts/check-doc-freshness.sh
bash ./scripts/gen.sh
swift test --package-path Packages/ULS_CoreGame --skip ULS_CoreGameEvals
swift test --package-path Packages/ULS_CoreGame --filter ULS_CoreGameEvals
swift test --package-path Packages/ULS_Transport
xcodebuild -workspace UnluckySevens.xcworkspace -scheme UnluckySevens -configuration Debug -destination 'generic/platform=iOS' -derivedDataPath DerivedData/MessagesOnlyValidation CODE_SIGNING_ALLOWED=NO build
xcodebuild -workspace UnluckySevens.xcworkspace -scheme MessagesExtension -destination 'generic/platform=iOS Simulator' build
xcodebuild -workspace UnluckySevens.xcworkspace -scheme UnluckySevens-Workspace -destination 'platform=iOS Simulator,name=iPhone 17,OS=latest' -skip-testing:UnluckySevensUITests test
```

Normal ExecPlan completion uses its declared validation profile:

```bash
make completion-gate PLAN=docs/exec-plans/active/<plan>.md
```

Use `make release-gate PLAN=<release-critical-plan>` for milestone-ready or public release/handoff claims. Diagnostic TestFlight candidates use the bounded route below. GitHub Actions runs the doc-freshness gate against the PR base, Swift package tests, and the `make build` MessagesExtension lane in `.github/workflows/ci.yml`. The full local practical gate remains `make practical-gate`.

Before freezing a TestFlight candidate, build the explicit Release configuration for `generic/platform=iOS` and inspect the packaged app and extension rather than inferring distribution readiness from Debug. Record the marketing version/build, bundle IDs, minimum OS, SDK/Xcode, team, signing disposition, and exact commit. The packaged product must contain every required `PrivacyInfo.xcprivacy` entry, an accurate `ITSAppUsesNonExemptEncryption` value, and no DEBUG UX Lab identifiers. Privacy-policy metadata and an easily accessible in-app policy link remain release blockers even when the binary builds successfully.

For Messages entry-routing changes, run the focused `scripts/ui-screenshot-catalog-launch-routing.txt` catalog through `scripts/run-ui-screenshot-catalog.sh`. It seeds local records, relaunches Messages, proves the fresh lobby has no active canonical game, and then proves those records remain read-only in Player Record. Automatic expansion is host-controlled and must not be asserted by this routing lane; final release proof records drawer, transcript-bubble, and Player Record presentation style and bounds on real devices.

For Messages resize or gesture changes, begin with Apple’s current Messages framework contract: on iOS 17 and later, Messages owns interactive vertical resizing and mediates conflicts with custom gestures. Use a physical-device matrix for lobby controls, SpriteKit taps/pan/pinch, scrollable utilities, and host resize/collapse before adding or changing a controller-wide recognizer. Do not lock a top-only resize promise unless the platform behavior is proven enforceable without breaking local input.

`ULS_CoreGameEvals` is the deterministic engine eval harness. `ULS_CoreGameTests` remains the normal core test suite.

Run these validation commands serially. Do not run `swift test` or `xcodebuild` in parallel on this repo; the Messages/simulator lane is prone to lock contention and misleading failures when multiple test or build processes overlap.

## Validation Circuit Breaker

Lock the exact commands, journeys, screenshots, and reviewers in the active verification contract before implementation. Validation proves that contract; it does not silently broaden it.

- A failed check may trigger implementation work only when it demonstrates a production defect or a constraint gap traceable to the user request or an authoritative owner doc.
- A newly discovered legitimate constraint requires a dated plan amendment with its source, acceptance boundary, and proof method. Update the user before beginning the expanded work.
- Treat simulator launch failures, stale accessibility references, nondeterministic taps, result-bundle corruption, and other non-product failures as harness instability unless reproduced as a product defect.
- For the same failing command or journey, allow the initial attempt plus at most ten focused reruns. This is a ceiling, not an instruction to retry automatically. After every failure, inspect the xcresult, exported hierarchy/screenshots, simulator still, and runner log; classify the failure as product, harness, assertion/contract, or infrastructure; record the diagnosis and correction in the active plan before another attempt. An unchanged rerun is allowed only for a specifically evidenced infrastructure failure. A rerun after a code or test fix counts toward the ten-rerun budget. When the budget is exhausted, stop, retain the last diagnostic evidence, and report the work as implemented but not verified or blocked as appropriate.
- Do not add adjacent journeys, new assertions, or reviewer-requested proof after implementation unless they close a predeclared constraint or a formally amended contract gap.
- Keep exploratory and failed diagnostic bundles out of final proof. Produce one clean final bundle containing only the contracted tests, or cite independent clean per-test results when bundling is not supported.
- Run the completion gate once after contracted evidence is green. Retry it only after a relevant source/evidence correction or a documented transient infrastructure cause; unrelated failures are reported rather than chased inside the current slice.

For player-facing visual work, show the user the representative inspected results as soon as the contracted observable proof is green. Administrative review and completion checks may continue afterward, but they must not delay the result update or start another visual iteration without authorization.

`make practical-gate` defaults its simulator unit-test lane to `platform=iOS Simulator,name=iPhone 17,OS=latest`. Override `TEST_SIMULATOR_DESTINATION` when that device family is unavailable; keep the destination explicit so Xcode does not silently request an uninstalled newest runtime for an older simulator model. This lane skips `UnluckySevensUITests` because Messages UI tests require an explicit standalone-app install and controlled app-drawer state; run those through the XCUITest/UX Lab lanes below and attach their verdicts to the completion contract.

Before any canonical Messages screenshot lane, shut down every simulator, boot only the target device, uninstall `me.ksharda.games.unluckysevens`, install the freshly built `UnluckySevensApp.app`, and restart Messages before `test-without-building`. Installing over a running prior host is not valid evidence because Messages and XCTest can retain extension or accessibility state. The test action refreshes the runner but does not guarantee replacement of the installed host app; record and compare the built and installed `MessagesExtension` executable hashes.

For Dev Card purchase, play and read-only inspection, run `bash ./scripts/run-ui-screenshot-catalog.sh iphone scripts/ui-screenshot-catalog-dev-live.txt` with `UI_SCREENSHOT_CONTENT_SIZE=large` and `accessibility-medium`. The boundary journey uses Next card scenario in UX Lab to advance through short, empty, spent, off-turn, robber, discard and pre-roll states. Inspect the open attachments, including the first private lesson, and the canonical action evidence.

For the repeatable full UI catalog, run `bash ./scripts/run-ui-screenshot-catalog.sh iphone`, then `bash ./scripts/run-ui-screenshot-catalog.sh ipad`. The runner canonically regenerates, builds the app and UI-test runner into one pinned DerivedData root, installs that exact app, restarts Messages so the host discovers the extension, verifies the built and installed extension hashes, and runs each catalog route in its own XCTest process. Its timestamped local evidence directory contains the run manifest, per-route result bundles, exported attachments, and direct simulator stills. Drawer selection must use the current extension’s full accessibility identifier, not the display name: obsolete and current bundle identifiers can coexist under “Unlucky Sevens.” A matching installed binary hash does not prove the harness opened that bundle. A failed route stops the lane; follow the retry budget and circuit breaker below rather than silently continuing.

Catalog launch fixtures must survive the first fresh-lobby host activation. The DEBUG-only launch-default guard preserves an explicitly configured fixture; ordinary drawer launches without that default still clear game context.

The screenshot catalog shuts down the target simulator between routes and edits the extension-container preferences plist while stopped, verifies fixture/actor values, then boots. Do not use `simctl spawn ... killall`: iOS runtimes do not provide that executable, and ignoring its failure leaves the previous extension alive. Each route retains its injected preferences alongside its test log for diagnosis.

Recovery journeys that terminate and relaunch Messages must hide DEBUG UX Lab chrome before persistence assertions without reseeding canonical fixtures. The DEBUG hidden-state preference survives extension-process reconstruction, and the existing 44-point Show UX Lab control restores authoring chrome when needed. Do not tap production controls through an expanded UX Lab panel or treat post-relaunch overlay discovery as product recovery proof.

High-coverage catalog routes must load their baseline fixture through a direct clean UX Lab control when one exists. In particular, ordinary-turn coverage uses `uls.uxLab.cleanShot.header.turnAfterRoll`; do not fall back to the SwiftUI States menu for that route.

Stable-host layout checkpoints use `scripts/ui-screenshot-catalog-stable-host.txt` with the same cold lifecycle. `testCaptureNarrowShortResponsiveCheckpoint` attaches the live host diagnostic string; the runner copies it into `run-manifest.txt`. Evidence is invalid if that manifest lacks actual bounds, safe-area insets, usable size, profile, presentation style, settled revision, or matching built/installed hashes. Use the shared tabletop layout assertion for containment, ordering, canonical board aspect/centering, 12-point total bottom clearance, minimum targets, overlay clearance, stable revision, and mounted-board identity.

Use `ipad` for the paired tablet lane. The manifest records the selected catalog alongside the device, reset sequence, and built/installed hashes.

For a representative installed-host Dynamic Type check, select the accessibility catalog and an accessibility category explicitly:

```bash
UI_SCREENSHOT_CONTENT_SIZE=accessibility-medium \
  bash ./scripts/run-ui-screenshot-catalog.sh iphone \
  "$PWD/scripts/ui-screenshot-catalog-accessibility-size.txt"
```

The runner asks the target simulator for its current content-size category, applies the requested category only after the clean boot, records both values in the manifest, and restores the original category on exit. The route must prove the fixed lobby composition remains operable, and a representative terminal surface and primary target remain contained. Do not infer Dynamic Type coverage from default-size screenshots.

For mixed purchase availability and four-player score tabs, run `scripts/ui-screenshot-catalog-mixed-purchases.txt` through the same iPhone runner with `UI_SCREENSHOT_CONTENT_SIZE=large` and `accessibility-medium` in separate runs. Inspect the attachments as well as the assertions. The long-name fixture can build a road or city but lacks sheep for a settlement or Dev Card. Use the production pile and owned stack for this check. A design preview cannot establish purchase eligibility.

Run `scripts/ui-screenshot-catalog-costs-help.txt` at Large for the private blocker and reference journeys. Check the synthetic four-city example for both an empty piece supply and an unavailable location. Inspect the text and the accessibility values. Use the mixed-purchases catalog above for the larger-text comparison. In the help journeys, verify the invoking control remains available, the board stays mounted, and selections and action evidence survive dismissal. A simulator hierarchy cannot verify spoken output on a phone.

Before multi-device gameplay testing, run the deterministic single-device action lane:

```bash
bash ./scripts/run-ui-gameplay-action-catalog.sh
```

This iPhone 17 lane uses the same cold lifecycle and one-XCTest-process-per-journey isolation as the visual catalog. Its catalog covers roll, discard, end turn, maritime trade, player trade offer, player trade acceptance, development-card purchase, setup settlement/road, normal road/settlement/city construction, robber move/victim selection, and the four playable development-card kinds. Victory Point remains passive rather than a playable action. DEBUG fixtures establish secrecy-safe canonical starting states; the test then operates player-facing production controls and attaches before/after evidence containing the canonical revision, phase, turn step, current player, state hash, visible local hand and Dev Cards, remaining pieces, discard submission, robber/victim state, Trade, response, status, and raw-error summaries.

Board-target journeys read the current legal target's normalized coordinate from the DEBUG-only diagnostic value on the already-discoverable `uls.tabletop.boardHost`, then tap that coordinate through the live SpriteKit surface and production gesture/publisher path. Do not create transparent target views, depend on nested SpriteKit accessibility descendants, or replace missing board proof with a DEBUG-only direct action. A newly added route is not part of the pre-multidevice proof until its isolated xcresult and canonical diagnostic pass under the required lifecycle.

This lane covers local wiring only. It does not replace multi-device transport convergence, simultaneous Trade responses, stale transcript ordering, hidden-information checks across Apple Accounts, a complete standard match, or real Messages-host proof.

The action runner records one H.264 simulator video per journey under its ignored timestamped evidence directory. A video is review evidence, not a pass signal: pair it with the journey's passing xcresult and attached canonical before/after diagnostic.

For focused single-iPhone follow-ups, select one of the bounded catalogs rather than appending routes to an already running lane:

```bash
UI_GAMEPLAY_ACTION_CATALOG="$PWD/scripts/ui-gameplay-guardrail-catalog-iphone.txt" bash ./scripts/run-ui-gameplay-action-catalog.sh
UI_GAMEPLAY_ACTION_CATALOG="$PWD/scripts/ui-gameplay-recovery-catalog-iphone.txt" bash ./scripts/run-ui-gameplay-action-catalog.sh
UI_GAMEPLAY_ACTION_CATALOG="$PWD/scripts/ui-gameplay-complete-match-catalog-iphone.txt" bash ./scripts/run-ui-gameplay-action-catalog.sh
```

For the normal human-facing entrypoints, use the Make targets instead of remembering catalog paths:

```sh
make test-features
make test-quick FEATURE=trade
make test-full
```

`make test-quick FEATURE=beta-repairs` runs the focused victory/legacy-claim/resend catalog. It includes terminal Settings access and verifies that resending preserves the canonical snapshot. It is local fixture proof, not delivery proof; the active plan owns the current retry budget.

`test-quick` defaults to the three-route `smoke` slice and accepts `trade`, `build`, `robber`, `dev-cards`, `guardrails`, `recovery`, `match`, `trade-previews`, `host`, `roll`, or `gameplay`. `trade-previews` is the bounded visual lane for the integrated pending strip, incoming offer variants, and outgoing pending offer. Every feature still uses the canonical cold lifecycle, isolated XCTest processes, matching build/install hashes, and retained evidence. `test-full` is the complete single-iPhone lane: all production-control gameplay actions, guardrails, recovery, complete-match bookends, and the full visual catalog. It intentionally does not claim iPad, physical-device, multiplayer, signing, archive, or TestFlight proof; those remain release-gate work.

Each selection still inherits the cold lifecycle, isolated-process rule, and diagnostic-first initial-plus-ten retry ceiling. For attempt 2 or later, set `UI_SCREENSHOT_ATTEMPT_NUMBER`, `UI_SCREENSHOT_RETRY_DIAGNOSIS`, and `UI_SCREENSHOT_RETRY_CORRECTION`; the runner rejects undocumented or out-of-budget reruns. If an XCTest navigation surface such as Player Record is not observable, inspect the retained failure bundle and fix its state transition before rerunning; do not use repeated taps or a prior passing catalog as fresh proof.

When shell environment prefixes are unavailable, the same focused retry metadata may be passed positionally as `bash ./scripts/run-ui-screenshot-catalog.sh <profile> <catalog-path> <attempt-number> <diagnosis> <correction>`. Environment variables remain the preferred form for scripted catalogs; positional and environment forms enforce the same ceiling and manifest fields.

Review movies are derived evidence, never a replacement for xcresults and canonical diagnostics. Use `scripts/stitch-ui-evidence.swift` with a tab-separated title, source recording, and retained-tail duration to create accelerated action movies with rasterized headings. When motion footage cannot be trimmed without exposing DEBUG setup, use `scripts/stills-to-ui-video.swift` with headed final production screenshots instead. Use `scripts/pdf-to-ui-video.swift` for a paced headed catalog movie, then sample the final files with `scripts/extract-ui-video-frames.swift`. Reject an export that cannot be decoded, exposes DEBUG fixture-selection chrome in a production-facing cut, or is dated differently from a claimed same-source run.

For a full live-action review movie, choose the retained tail independently for every journey; a single uniform duration can leak DEBUG fixture setup from shorter routes. Decode and inspect at least one post-heading frame from every stitched segment before delivery, with explicit checks on setup/build geometry, robber/victim targeting, and the final action result. Hand-authored board maps are prohibited for gameplay evidence: derive fixture piece positions through `ULS_CoreGame` and keep the fixture-wide distance/connectivity regression test green.

UX Lab action authoring must prefer its explicitly loaded fixture over transcript or local-ledger states with the same game ID. This isolation is DEBUG-only; production actions continue from the newest canonical state associated with the selected or bound Messages game. Player Record ledger snapshots remain read-only.

## Canonical Generation and Tooling Boundaries

For agent validation, `bash ./scripts/gen.sh` is the only canonical project-generation entrypoint. It always runs Tuist with no-open settings and applies the generated-project patching required for the standalone Messages package.

Do not use direct `tuist generate` as a validation substitute. A raw generated workspace can look plausible while missing the repo-specific patch that keeps `UnluckySevensApp` resource-only for standalone Messages packaging.

Do not open Xcode for agent validation or screenshot review. Use command-line builds, simulator commands, XCUITest harnesses, and DEBUG-only UX Lab controls.

`python3 scripts/check-harness.py` recursively checks every production interface Swift source under `App/Sources` and `MessagesExtension/Sources` for the SF Pro family contract. The geometry-bound board number token in `GameBoardScene.swift` and exact approved title treatment in `LobbyBrandTitle.swift` are the only serif exceptions; stable numeric widths may use `monospacedDigit()` without changing type family.

## Documentation Freshness Gate

Treat documentation freshness as part of validation for non-trivial changes. Each fact should have one owner doc; update that owner when the fact changes and link to it elsewhere.

Doc freshness tiers:

- Tier 1, always-current owner docs: `README.md`, `ARCHITECTURE.md`, `docs/decisions.md`, `docs/product-specs/mvp-contract.md`, `docs/product-specs/ui-flows.md`, and this QA document. Update these in the same slice when their owned facts change.
- Tier 2, active execution docs: `docs/exec-plans/active/` and current design READMEs. Update when active scope, implementation findings, validation deltas, or current design direction changes.
- Tier 3, periodic summary docs: `docs/exec-plans/roadmap.md`, `docs/exec-plans/tech-debt-tracker.md`, and `docs/exec-plans/CHANGELOG.md`. Update only when sequencing changes, durable debt changes, or a major slice lands.
- Tier 4, historical/reference docs: completed ExecPlans, dated audits, old design pass notes, and `docs/product-specs/prd-verbatim.md`. Do not rewrite these for normal changes; add supersession notes or promote durable lessons into owner docs.
- Tier 5, local scratch: ignored files and machine-local notes. Tracked docs should not depend on these.

Before finalizing non-trivial work, run `make doc-freshness` and report the doc-freshness result: owner docs updated, owner docs intentionally unaffected, and any deferred historical/reference cleanup. CI and PR checks pass `DOC_FRESHNESS_BASE=<base-ref>` through Make so the same gate compares against the PR base. If an affected Tier 1 or Tier 2 owner doc is stale, the work is not complete.

The script is a guardrail, not a semantic proof. It classifies changed paths and checks whether Tier 1/2 docs were touched when source/design surfaces changed. If the script flags missing owner-doc changes but the owner docs are intentionally unaffected, rerun with `--allow-no-docs` and explain that decision in the final response.

## When To Run What

Validation profile controls the breadth of the final mechanical gate. Delivery posture controls when implementation is allowed to proceed. They are independent: a checkpointed UI task can still be `standard`, and a direct release task can still be `release-critical`.

- `lightweight`: run the targeted check named by the contract plus doc freshness. Use only for narrow, low-risk work.
- `standard`: run `make build` as the baseline, then the focused package, simulator, XCUITest, or device checks required by the changed surface. Core and transport changes need their affected Swift package tests. Messages UI changes need the relevant UX Lab/XCUITest journey and actual artifact inspection; a build alone does not prove them.
- `release-critical`: run `make release-gate PLAN=<plan>`, the relevant real-device checklists, and at least one two-device end-to-end smoke pass before milestone-ready or public release/handoff claims. Diagnostic TestFlight distribution follows the scoped candidate route above; it does not claim milestone readiness.

For visual work, use the [Single-Device UX Lab](ux-lab.md) and repeatable `MessagesExtensionDesignSliceUITests` captures. For lobby, transcript, recovery, turn-taking, and shell changes, select the matching simulator and real-device runbooks in [device runbooks](device-runbooks.md). Record the exact commands, journeys, and inspected artifacts in the plan contract.

Before each grouped UI critique, read the current beta milestone’s relevant open tickets. Check adjacent milestones for directly related existing UX/correctness constraints, without importing full feature requests into the pass. Map implemented and verified criteria separately from remaining acceptance; identify issue wording superseded by later owner decisions. Record the mapping in the active review plan. A polished screenshot or local simulator pass does not by itself justify closing a ticket.

For checkpointed visual work, build only the minimum honest DEBUG comparison needed for the declared approval gate. Use real components and fixture data, show at most three representative states per round, and default to two screenshot-feedback rounds. While approval is pending, do not productionize nested states, run automatic fresh reviews, or run the completion gate. A rejected baseline or pre-existing production screenshot does not count as an approved comparison round. After approval, productionize once, run focused observable evidence, and route the final product/UX review once unless the user asks for advisory input earlier.

The lobby visual checkpoint is now integrated; use the focused integration catalogs below. Earlier preview evidence remains historical in the lobby ExecPlan.

The approved lobby integration uses `scripts/ui-screenshot-catalog-lobby-integration.txt` for ready layout/name-save/start, join/invite actions through DEBUG transport interception, and fresh compact entry/Open Lobby. `scripts/ui-screenshot-catalog-lobby-tablet.txt` repeats ready layout/actions on iPad. Preview flags remain absent. Title branding is scoped to the exact `LobbyBrandTitle` typography exception; other UI font rules remain enforced. The isolated ornament consumes Skip Animations, Reduce Motion and visibility; native tests exercise the preference, while source review verifies policy/lifecycle wiring.

`scripts/ui-screenshot-catalog-setup-chooser-preview.txt` opts into a DEBUG comparison of setup settlement, setup road and normal Build. It checks active/queued selection, dock toggle, stable setup board and shared chooser slot positions. It makes no placement/publication claim and stops for visual judgment before integration.

`scripts/ui-screenshot-catalog-build-supply-preview.txt` opts into the DEBUG grouped Build supply. Its resting/open captures check the Build target, unchanged board/Hand frames and no publication on open/close. It is a visual checkpoint, not production acceptance or an unfolding-animation proof.

The three-agent supply comparison uses `scripts/ui-screenshot-catalog-supply-variants-resting.txt`, then `scripts/ui-screenshot-catalog-supply-variants-open.txt` after advisory design refinement. Each route captures A/B/C in the same native End turn fixture and verifies the existing Build toggle, 44pt target, stable board/Hand and unchanged publication evidence. Variant selection is DEBUG-only and reset by the runner; this remains an owner-selection checkpoint.

After owner rejection of A/B/C, `scripts/ui-screenshot-catalog-gathered-supply.txt` demonstrates full-size pieces gathered and spread in the action well above a three-control rail. It checks gather/close targets, stable board/Hand, no publication and returning from Hand. With `UI_SCREENSHOT_RECORD_VIDEO=1`, the same route records the native transition; a recording start timestamp enables attachment-aligned review clips. This default-off DEBUG comparison is not production or broad motion acceptance.

The subsequent `scripts/ui-screenshot-catalog-supply-rack.txt` keeps a shallow chip-style rack in the original Build slot. It captures Hand with a full rack and Build with an empty rack, then verifies close/return-to-Hand, the original slot width, 44pt target, stable board/Hand frames and no publication. The gathered-supply flag stays absent; this remains a visual checkpoint.

`scripts/ui-screenshot-catalog-shared-prop-tray.txt` previews one shallow holder for Hand/Build/Trade, with End outside. Its three captures show all tools stored, Hand open and Build open. Checks cover all four original 79pt slots and 44pt targets, stable board/Hand/End frames, explicit return labels and open/close for Hand/Build/Trade, return to Hand and no publication. The current refinement uses arrow-only selected slots and a standalone End flag without a wood tag. Only `uls.debug.sharedPropTray` is enabled; this default-off DEBUG composition remains a visual checkpoint.

`scripts/ui-screenshot-catalog-player-tool-mat.txt` previews the player strip, top End action and flat collapsible tool mat under `uls.debug.playerToolMat`. Three captures cover stored tools, open Hand and open Build. Checks cover 44pt controls, show/tuck/put-away, recovered action-area height, fixed board/End frames, player details, End confirmation/cancel and no publication. This is an owner visual checkpoint on one iPhone; Trade retains its current chooser with the mat expanded.

`scripts/ui-screenshot-catalog-player-seats.txt` enables the default-off `uls.debug.playerSeats` comparison and exercises its current three/four-player composition. Older captures of distributed seats and the unboxed row are historical evidence, not the current implementation. The legacy `ui-screenshot-catalog-amber-end-turn.txt` entry point now runs the current four-player candidate; it does not reproduce the old amber styling. `scripts/ui-screenshot-catalog-turn-header.txt` checks the filled red End/centered dice checkpoint, balanced status bounds, no visible total, a 44pt End target and confirmation/cancel without publication. Native board bounds prove the pinned iPhone midpoint/dimensions with zero extra scene offset. Do not use a transparent background accessibility marker as frame evidence: the previous marker exposed an empty frame. The fixture-specific 28pt public-rail/4pt upper-stack corrections still require adaptive integration and owner selection before production. These lanes do not establish other device sizes or expansion support. The current panel's compact stress contract is described below.

`scripts/ui-screenshot-catalog-floating-roster.txt` uses default-off `uls.debug.floatingRoster` with the action-row preview. After rejection of upper-ocean placement, the current candidate puts the public roster on bare felt in the gap below the board. Resting/chooser/reference captures verify no roster overlap with board or hand, reference clearance, three lower tools, red-outline End confirmation/cancel, stable geometry, detail/chooser/placement return and no publication. Board/camera/gesture behavior is untouched; visual selection is pending.

`scripts/ui-screenshot-catalog-player-action-row.txt` adds default-off `uls.debug.playerActionRow` to the persistent-hand candidate. Three native captures cover below-hand avatar/actions, the full roster and the expanded awards/original-deck reference. Checks cover roster access/restoration, header End confirmation/cancel, Build cancel, disclosure/scrolling, canonical deck totals, visible hand and stable board with no publication. This remains a visual checkpoint; no production selection is implied.

`scripts/ui-screenshot-catalog-persistent-hand-build.txt` uses the `build-bowl-affordable` fixture and default-off `uls.debug.buildBowl` composition. The independent reference retains all costs/VP above a visible hand; the chooser filters only Core-enabled builds and displays costs without VP. Three captures cover reference, chooser and Road placement. Checks cover omitted unaffordable Settlement, canonical cost labels, legal edge targets, fixed bottom Cancel Build, cancel/hand restoration, stable board and no publication. This remains a native visual checkpoint.



`scripts/ui-screenshot-catalog-next-critique.txt` captures the existing settlement, connected-road and first-turn handoff states for grouped review. Capturing these states does not authorize gameplay changes.

`scripts/ui-screenshot-catalog-trading-review.txt` captures the chooser, a populated Give/Get draft, and an incoming offer with the selected corner-table composition. Both routes assert unchanged action-publication evidence; they do not send or respond. This is a three-screen owner critique checkpoint, not trade integration or delivery acceptance.

`scripts/ui-screenshot-catalog-trading-recipients.txt` covers the outgoing DEBUG comparison with a persistent hand behind the same dimming veil as the table. It captures the composer and Choose Players, checks hand/panel separation, multiple selections, Edit preservation, cancel, stable board/mount and no publication. Incoming and maritime integration are outside this preview checkpoint.

`scripts/ui-screenshot-catalog-trading-bank-review.txt` captures the first/next canonical bank-or-port exchanges in the same dimmed-table/hand composition. It checks paging in both directions, panel/hand separation, accessible confirmation, close, stable board/mount and no publication. It never confirms an exchange and does not establish all port ratios, bank shortages or incoming-offer integration.

`scripts/ui-screenshot-catalog-trading-incoming-review.txt` captures the incoming panel, counter editor and original-sender review. It checks recipient-perspective resource amounts, existing responder controls, hand/panel separation, fixed counter recipient, edited Give/Get recap and refresh after Edit, close/reopen/cancel, stable board/mount and no publication. The waiting-player table underneath uses the same shared layout; this is not full table integration, actual response delivery or multi-resource/accessibility acceptance.

`scripts/ui-screenshot-catalog-seven-review.txt` captures discard, robber movement and the shared Build Costs reference with the shared table layout. It checks exact discard selection/correction, card/tab and footer clearance, >=44pt targets, full Road/Settlement/City reference content, reference open/close on discard/move/victim without losing selections, current prompts, stable board geometry/mount and no publication. Separately seeded fixtures provide a visual review, not an end-to-end seven or forced-phase table integration proof.

`scripts/ui-screenshot-catalog-shared-table-review.txt` checks the shared table across forced-seven, ordinary waiting, incoming trade, discard waiting, pre-roll inspection, setup and game over. Only the seven route captures three images (discard, move and reference); other phases check roster/rack/hand presence where appropriate, phase-specific action availability and nonpublishing inspection. Discard selection uses card badges with separate minus/confirmation controls; the route checks card/tab and footer clearance. This remains a visual comparison, not production integration or device-matrix acceptance.

The integrated Settings/Rules/Help flow uses `scripts/ui-screenshot-catalog-utility-integration.txt` for ordinary ready-lobby navigation and live-game overlay preservation. The runner leaves lobby and utility preview flags absent. It checks the tutorial preference round trip, individual tips, Rules expansion without standalone Strategy, Help/report/back navigation, and revised resend copy/availability without sending/exporting/clearing. `scripts/ui-screenshot-catalog-utility-accessibility.txt` with `UI_SCREENSHOT_CONTENT_SIZE=accessibility-medium` checks scroll reachability and captures Settings, Rules and recovery. These scoped simulator checks do not establish physical multiplayer or distribution acceptance.

Use `scripts/ui-screenshot-catalog-reference-copy.txt` at `large` and `accessibility-medium` to check the ready lobby, the Settings target below Start Game, both Setup and Development cards in Rules, and the return to the lobby. Inspect the visible paragraphs as well as the accessibility labels.

Durable lessons and detailed runbooks continue in the linked guides above; keep this file as the short validation index.

## Reliability diagnostic model tests

The #44 in-memory foundation is covered by `MessagesExtensionTests/ReliabilityDiagnosticBufferTests` (schema allowlist, per-game export isolation, count/age/size limits, clock rollback, coalescing and clear). Run through the generated workspace's focused extension-test lane. The companion `MessagesExtensionTests/ReliabilityDiagnosticStoreTests` exercises real temporary-directory persistence, reopen, single-game export, backup exclusion, expiry/rollback, malformed/oversized input, count/size bounds, clear and write failure. Run both focused suites for storage changes. Those suites prove buffer/storage behavior only. `ReliabilityReportTests` additionally covers immutable export bytes, candidate-bound persistence, state correlation, whole-report bounds and storage failure. Production collection, report UI and real sender-to-recipient evidence have distinct checks under #44; none is implied by a storage-test pass.

Reliability collection/report proof uses the focused suites and single UI route in [reliability reports](reliability-reports.md). Report comparison is offline evidence checking, not device control or delivery attestation; unknown candidate metadata and synthetic/missing selection evidence cannot pass.

For previews on an isolated simulator while other simulators remain in use, set `UI_SCREENSHOT_TARGET_ONLY=1` with `UI_SCREENSHOT_DEVICE_ID` to the dedicated device. This limits the catalog runner shutdown to its selected target; use distinct DerivedData/result roots for concurrent runs and serialize project generation. Never run the default shutdown-all mode alongside another active simulator session.

The Beta 1.2 revision preview catalog (`scripts/ui-screenshot-catalog-beta12-revision.txt`) exercises Build/Dev tutorial panels and compact lifecycle panels. For `preview-cost-*` fixtures only, the runner seeds the DEBUG-only `uls.preview.tutorialPopupsEnabled` preference to true before each cold route; each route then checks disabling and Settings re-enable. This setup reset is not proof of cross-launch preference persistence, which remains a separate production acceptance check.

The same Beta 1.2 revision catalog also contains new-card timing (Knight and passive Victory Point) and the local two-road draft preview. The focused `MessagesExtensionTests/TranscriptBubbleImageRendererTests/testSharedGameOverDesignComparison` route exports the production long-name result plus proposed victory/draw artwork; these are approval candidates, not published Messages proof. `GameDevTimingPreviewFixtureTests` and `GameRoadBuildingPreviewDraftTests` cover private fixture inputs and Core-backed local draft behavior. For host-framing diagnostics, `UI_SCREENSHOT_HOST_LAYOUT_PROBE=1` substitutes fixed markers for game content in DEBUG and `testPreviewHostLayoutProbe` compares SwiftUI placement with an independent UIKit marker before/after expansion. This flag is reset by the catalog runner and must be absent from ordinary preview runs.

The approved Beta 1.2 integration uses `scripts/ui-screenshot-catalog-beta12-production.txt`: real purchase confirmation/timing, tutorial preference inspection, reversible Road Building and three lifecycle journeys. Run on an isolated target with `UI_SCREENSHOT_TARGET_ONLY=1`. Model suites include `GamePurchaseTutorialTests`, `AppPreferencesTests`, `GameRoadBuildingProductionTests`, `GameRoadBuildingPreviewDraftTests` (shared production draft), `GameLifecycleActionPresentationTests`, and the transcript copy/render/privacy suites. These lanes prove local wiring, not real-account delivery or uncoached new-player discoverability.

Use `scripts/ui-screenshot-catalog-contextual-tips.txt` for the gameplay tips pass. The Messages harness sets manual-help routes to the ordinary tips-off preference and resets lesson history for explicit teaching journeys. Use `scripts/ui-screenshot-catalog-tips-compact.txt` on a compact iPhone and `scripts/ui-screenshot-catalog-score-help-large-text.txt` with `UI_SCREENSHOT_CONTENT_SIZE=extra-extra-extra-large`. The Beta 1.2 tutorial-controls catalog covers individual settings and the purchase sequence. The table-learning catalog covers read-only costs and automatic Bank discovery. Its accessibility variant uses accessibility-medium on an isolated target with system Reduce Motion enabled. It checks the motion marker and reference navigation. Restore the original setting after that run. AppPreferencesTests covers persistence across preference instances.

The superseding `scripts/ui-screenshot-catalog-player-panel.txt` checkpoint uses the same default-off comparison flag for an opaque player panel with avatar initials, public VP, resource/dev totals and canonical Knights played. Three players use one row, four use 2×2, and `uls.debug.sixPlayerRoster` appends two presentation-only summaries to the four-player fixture for a 3×2 panel constrained to 320pt. The runner resets this stress flag on every route. Three captures cover the compact stress panel, unchanged Build chooser behavior with a plain piece entry button, and a compact read-only cost reference retaining awards/deck disclosure. This is not six-player rules/transport or whole-small-device evidence; adaptive host centering remains separate.

`scripts/ui-screenshot-catalog-player-details.txt` layers default-off `uls.debug.playerDetails` onto the panel comparison. It captures a four-player table (opponents only, personal total/shown/hidden VP above the hand), local player details, and a five-opponent single-row stress fixture at 320pt. It checks nonoverlapping >=44pt targets, unchanged pinned ocean/hand frames, local-only private-score disclosure, public played-card counts, details dismissal, Build cancellation, reference clearance and no publication. The runner resets the flag every route. `GamePlayerDetailsPreviewTests` supplies secrecy/history/win-rate evidence; `TurnAwardsV1Tests` covers the Core-owned road-length query. Win rate uses only decided games saved on the device; six-player fixture data does not establish expansion gameplay or whole-small-device responsiveness. Stop at owner visual selection before integration.

`ui-screenshot-catalog-compact-personal-score.txt` is a narrow resting-only follow-up for the compact single-line score and avatar turn highlight. It reuses the four-player geometry, counters, 44pt target, clearance and no-publication checks; it does not claim to resolve the prior player-details selector failure or validate the five-opponent fixture.

`ui-screenshot-catalog-collapsible-roster.txt` now supersedes the names/avatar-strip checkpoint: it captures the whole roster hidden, all players expanded, and the existing first Trade chooser for critique. Its four-player route checks a labeled >=44pt Players control, compact local total, local-only private breakdown, larger Bank toggle/targets, unchanged personal/control/hand/ocean/Bank frames, repeated toggling and no publication. Earlier compact-score/player-details catalogs describe superseded layouts and are not current acceptance routes. This lane does not resolve the detailed-player selector failure or claim expansion/general device responsiveness.

`ui-screenshot-catalog-corner-tabs.txt` opts into `uls.debug.cornerPlayerTabs` on the existing details comparison. Three native captures cover four actual players and five/six presentation-only seat arrangements. `uls.debug.cornerSeatCount` is reset on every route; it adds no engine/transport membership. Checks cover compact >=44pt seat targets, nonoverlap, corner/center placement, local total/public opponent points, removal of the old score/disclosure line, and a real viewport extended 48pt downward without moving the hand. Four-player tap checks open/dismiss local/opponent details using the close control (not the previously blocked private-score identifier), retain board mount/frames and publish nothing. Pan/pinch are gesture smoke only, not quantitative camera-motion/performance proof. No whole-small-device/expansion acceptance is implied.

`ui-screenshot-catalog-corner-tabs-refined.txt` covers the corner-attached shape refinement with actual three-player seating (local bottom-center), four players and six presentation seats. It retains the prior scoped tab/viewport/tap checks. The four-player capture includes the red-pair/blue-road junction. `GameBoardSceneTests` verifies local same-owner pair selection in all branch orientations and reverse insertion order, opposite priorities at adjacent vertices, no false mixed-owner joins, local path bounds, below-structure layering and ownership cache invalidation. Road drawing changes do not establish connectivity legality; Core remains authoritative.

Run `scripts/ui-screenshot-catalog-dice.txt` on an isolated iPhone 17 at Large with `UI_SCREENSHOT_RECORD_VIDEO=1`. Check that the normal roll fixture opens expanded and the forced compact route expands before the bowl appears. Inspect the fall, bounces and settle for a continuous visible gap. Both routes expect 3 and 2 and one advance from revision 8 to 9 after continuation. Only the compact playback and compact Inspect Board tests set `uls.debug.compactLaunchFixture`. The harness clears it between routes.

Run `scripts/ui-screenshot-catalog-reset-roll.txt` on an isolated iPhone 17 at Large with `UI_SCREENSHOT_RECORD_VIDEO=1` using the screenshot harness. Inspect compact Roll Dice, expansion, motion, the settled result and continuation. The fixture rolls 3 and 2 and advances from revision 8 to 9. The second route checks current saved games after a drawer relaunch. For beta-reset regression, run the Transport, CanonicalStatePreferenceV1Tests, TranscriptGameLedgerTests, LobbyReconciliationHandoffTests and TranscriptTransportSupportTests suites. Confirm that previous envelopes and local records cannot repopulate the table or Player Record.

For the extended #22 check, use `scripts/run-ui-screenshot-catalog.sh iphone` with `scripts/ui-screenshot-catalog-accessibility-ownership.txt` at Large. The target-contrast fixture forces the target presentation input only. Verify the actual iOS Differentiate Without Color switch separately on device. Run `scripts/ui-screenshot-catalog-accessibility-compact.txt` on iPhone 13 mini at accessibility-medium with Increase Contrast enabled. Use clean isolated devices and UI_SCREENSHOT_TARGET_ONLY=1.

Export the TranscriptBubbleImageRendererTests gallery with xcresulttool. Run `swift scripts/audit-accessibility-colors.swift output/sheets input.png ...` using distinct filenames. Inspect original, grayscale, protan, deutan and tritan columns for matching symbols, legal outlines versus selection checks, recipient marks, resource stamps, score and receipt text. Shared images stay clean. Verify public counts separately in TranscriptBubbleCopyTests. AccessibilityAuditTests measures opaque token pairs against [4.5 for ordinary text](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html) and [3 for essential graphical indicators](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html). Review real VoiceOver, system settings, received bubbles and color perception with people on devices before release.

Run `scripts/ui-screenshot-catalog-ownership.txt` on a clean install at Large to verify Color Blind Mode. Check the default off state, matching symbols on two same-name players and their pieces, and removal after switching off. The same board stays mounted throughout. The second route checks that lobby Settings still exposes the other controls.

For the compact roll prompt, run `scripts/ui-screenshot-catalog-compact-roll.txt` at `large`. Inspect both dice, the Roll Dice tile and the gap above Inspect Board. For the End turn label above Build Costs, run `scripts/ui-screenshot-catalog-score-help-large-text.txt` at `extra-extra-extra-large`. At `accessibility-medium`, use `scripts/ui-screenshot-catalog-played-cards-accessibility.txt` to compare the Knight and Monopoly labels and `scripts/ui-screenshot-catalog-beta12-map-accessibility.txt` to inspect the public rail. Check actual rendered text in the attachments because accessibility labels can stay intact when text truncates.

`ui-screenshot-catalog-player-details-integrated.txt` verifies shared player details. The six-seat comparison captures resting compact tabs, local sheet and opponent sheet; its two extra seats remain presentation-only and are not selectable live members. The second route runs with preview layout flags absent and checks production Players row → details → roster → table. Both verify semantic score/held counts, all played-card categories, absent unearned award titles, win-rate visibility, correct return behavior, stable board mount/frames and no publication. For the held-title-only correction, run only `testPlayerDetailsProductionRoster` via `UI_SCREENSHOT_START_AT`; it captures one local sheet. Award titles use canonical public ownership labels, with no count or bonus copy. `GamePlayerDetailsTests` covers owner-only hidden score, actual-viewer/current-membership selection, public history counts and saved decided-game rates. This supersedes the blocked old privateScore-child selector; the new score accessibility group owns its label/value.

`ui-screenshot-catalog-long-usernames.txt` exercises long usernames in the current owner-selected B treatment: four-seat table, compact six-seat table, and tapped long-username sheet (three captures). It uses real components with medium/long public usernames and retains actual membership, VP and touch targets. No first-name extraction, production truncation policy change, unrestricted-name guarantee or broad device claim. The original narrow-tab captures are superseded by selected B; this catalog follows the current component.

`ui-screenshot-catalog-score-badges.txt` covers four/six seats in the owner-selected B treatment: wooden usernames and muted gold score circles. No extra style flag is needed; obsolete score/avatar preference keys are cleared by the runner. Candidate widths are up to 140pt for three/four seats and 112pt for five/six, geometry-clamped, with unchanged type/wood height and >=44pt targets. The surrounding corner-board composition is production code; five/six-seat synthetic stress data remains DEBUG-only.

`ui-screenshot-catalog-player-identity.txt` now runs the selected six-seat B route only; the rejected avatar-only route is retired. It checks full accessible username/VP values, target geometry, actual-player detail opening/return, stable board mount and no publication. The extra Omar fixture displays 10 points for two-digit score inspection. Earlier avatar/star captures are historical comparisons, not the current default.

### Approved table wiring

`scripts/ui-screenshot-catalog-approved-table-wiring.txt` verifies the selected table with design flags absent. The ApprovedTable aliases reuse the bounded review journeys without triggering the runner's old preview preference chains. Run each catalog row through a fresh canonical runner invocation (single-row temporary catalog) so publication fixtures do not share stored revisions. It covers ordinary entry/settings, table/build/details, trade recipient/counter, forced phases and accepted local action publications. This proves local canonical wiring with DEBUG transport interception, not network delivery or expansion rules. Compile Release separately to verify the selected components exist without DEBUG.
