# 5896 Edition

## Purpose and Outcome

Give friends the option to play their apartment rule in a new match. [Issue #45](https://github.com/kunal-sharda/UnluckySevens/issues/45) belongs to Pre-public — Expanded player experience. The earlier [intake](variant-feature-request-intake.md) covered tracking only.

## Execution Settings

- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: Timing changes the economy and steal eligibility. Agree on the rule before changing canonical game state.
- Approval gate: Owner approved compact B, stats and Rules. Integrate and deliver video.

## Context and Boundaries

Keep Standard as the default and preserve existing matches. The host selects 5896 Edition before inviting. Every participant sees the edition and rule before joining. Freeze the selection for the match. Core owns payouts and validation. Transport must reject unsupported editions on older clients. Messages presents Core results without exposing private hands.

## Approval Gate

Round one resolved the timing and quantity. The example below records the proposal reviewed. See the production lock for implementation defaults.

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
| ED-001 | judgment | User and #45 | Trigger and cap confirmed, recipients and ordering documented as defaults | User review of worked example | report:owner-confirmed-immediate-single-card | pass | Rules gate |
| ED-002 | mechanical | #45 | Each resource, desert, cities, multiple owners, shortages, seven and Knight conserve cards | Core reducer and transition tests | report:four-Edition5896Tests | pass | Immediate payout then theft |
| ED-003 | mechanical | #45 | Immutable opt-in, legacy standard, unsupported clients and duplicate replay safe | Codec and session reconciliation tests | report:transport-nine-and-known-state-guard | pass | Two board strategies and skipped revisions |
| ED-004 | observable | #45 | Participants see edition and accurate public feedback | Messages simulator catalog and multiplayer replay | report:catalog-4fe57ef7-and-27-extension-tests | pass | DEBUG publication only |
| ED-005 | judgment | Owner lobby feedback | Approve sparkle position and readable rim names at default text | Owner review of native previews | report:owner-approved-compact-B-with-rules | pass | Lobby approval gate |
| ED-006 | observable | #65 | Regular lobby centers compact shimmering edition between aligned utilities and board, with stable seats, reversible draft and locked match | Messages catalog, frame assertions, video and production source | report:bce0dad1-testLobbySparklePreview-Large-video | pass | Approved B |
| ED-007 | observable | #65 | Lobby Rules show the bonus only for 5896 and return unchanged, guest and host publication retain edition | Both Messages routes, screenshots, binding inspection and ED-003 evidence | report:bce0dad1-both-catalog-routes-and-invite-binding | pass | No live send |
<!-- verification-contract:end -->

<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:ED-001-through-007-source-logs-xcresults-and-recordings |
| architecture | yes | pass | report:review-of-legacy-decoder-core-replay-and-receipt |
| behavioral | yes | pass | report:known-state-guard-recheck-and-ED-006-007-guest-lock-and-draft |
| product-ux | yes | pass | report:guest-host-attachments-and-public-copy-and-compact-B-review-bce0dad1 |
<!-- fresh-review:end -->

## Living Record

2026-12-30. Checked #45, the intake, decisions, MVP exclusions, settings summary and robber reducer. The reducer currently calculates eligible victims at movement. Paying first could make a previously empty adjacent hand stealable. The issue's live milestone supersedes the historical unscheduled intake.

## Validation and Outcome

Checkpoint proof limited to issue readback, comparison with the reducer and settings, worked example, scoped whitespace and doc freshness. No runtime change or simulator work before rules approval.

Scoped whitespace and make doc-freshness passed. Knight resolves theft inside the same action, while seven uses a separate victim selection. Both paths need the agreed ordering.

## Production lock

2026-12-30. Owner confirmed immediate destination resource, one per player regardless of cities or multiple settlements. Adopt proposed ordering and edge cases above as implementation defaults. Keep standard/checkpointed. Use the existing lobby controls and settings styling. Add optional BoardRules edition to canonical state, reserved compact strategy codes for fail-closed older readers, and preserve standard bytes. Include post-bonus Knight victim counts and steal reveal baseline.

Proof: swift test for ULS_CoreGame including Edition5896Tests and evals, ULS_Transport including compact fixture and three-player replay, GameSettingsSummaryTests and TranscriptBubbleCopyTests on iPhone 17, Messages catalog testEdition5896Invite using lobby-invite and clean invitation DEBUG publication. Inspect attachment and installed hash. Initial plus two diagnosed harness retries. Fresh behavioral, product-ux and constraint reviews, diff check, doc freshness and selected completion gate. No live sends or public release. Keep unrelated local work intact.

Behavioral review found an ED-003 gap for received states without an immediate parent. Added known-edition comparison at canonical receipt before ledger writes and a regression in Edition5896Tests. Recheck with fresh behavioral and architecture review. Public feedback uses the Core preview for connected revisions and the original message summary for a detached receipt.

Four focused Core tests passed, including a city as the sole qualifying structure and a nine-revision gap. Nine transport tests passed including the legacy compact fixture, reserved codes, three-player hands after repeated decoding and rejection of a duplicate transition. Architecture review passed after checking the old decoder and the new boundary. Behavioral re-review passed after the receipt guard. Full match evals and simulator work in progress.

Catalog attempt one was an assertion error at line 1439. The host attachment showed the enabled edition and rule, and the failure hierarchy, still, log and xcresult showed normal Messages dismissal after the DEBUG invite. Replace the post-dismissal rule check with a 5896 guest fixture before and after joining. Keep the clean host toggle and verify normal dismissal. Use target-only reset for the retry. Initial Core run passed 188 including match evals. Core and transport commit 44b6a54 pushed to beta-1.2.

Final clean Core run passed 189 tests including all scripted match evals. Four focused edition tests also passed with the strengthened city and revision fixtures. Both board strategies passed the transport replay. The second Messages catalog passed on an isolated iPhone 17 with installed and built hash 4fe57ef7. Checked host and guest attachments, driver, manifest and final dismissal still. The switch defaults off, the rule fits above Send Invite and Join Game, and the guest retains the edition after joining. All 27 settings and transcript tests passed. Fresh UX review passed on the two attachments and public copy. No live delivery tested. Removed the temporary device, restored the initially booted unrelated device after the first catalog reset and verified Simulator was closed.

Fresh constraint audit passed ED-001 through ED-004 against the implementation, legacy decoder, logs and screenshots. Doc freshness and scoped whitespace passed. The main checkout passed the selected contract but its harness audit stopped on four unrelated iPad files under docs/design/workbench. Leave local design work intact and run the same gate on the committed tree in isolation. Owner changes cover architecture, decisions, product context, MVP scope, UI flows and QA. No new visual language, setup instructions or historical corrections.

The standard completion gate passed on pushed implementation 2968f33 in a clean detached worktree. The first isolated audit lacked the ignored beta12-production-models-final result required by a prior plan. Linking the existing checkout’s output directory supplied the original evidence. No audit exemptions or design file changes were needed. Contract, harness audit, whitespace, doc freshness, generation and generic simulator build all passed. No live multiplayer or release claim. Final gate note retained locally after automatic review declined separate external publication of the plan update.

## Lobby design checkpoint

2026-12-30. Owner rejected the inline switch and the resulting board shrink. Retain standard / checkpointed, with the visual decision pending independently of the settled game rule. Round one of two in the DEBUG fixture only. Restore the original board dimensions, rest the names on the rim, and try a selectable sparkle at the lower right. Preserve the edition binding, selectable local name, real roster, and invite action. A short rule explanation should stay available when choosing the edition. Owner requests previews at default text with an explicit note.

Lock three native iPhone 17 attachments through one Messages catalog route at verified Large (default): four occupied seats, fresh invite, selected invite. Check restored geometry, collisions, 44-point targets, the rule prompt and switching back, built/installed hashes, size readback and cleanup. Initial plus two diagnosed harness retries. Scope whitespace and doc freshness. No real sends. Pause for owner selection before changing ordinary app behavior, fresh reviews or gate. QA owns the preview-size convention. Current production design and flow contracts remain in effect.

Round one passed on attempt one using `UI_SCREENSHOT_TARGET_ONLY=1 bash ./scripts/run-ui-screenshot-catalog.sh iphone scripts/ui-screenshot-catalog-lobby-sparkle.txt` with the isolated device ID supplied. Built and installed extension hashes matched at 069d316c. The live post-boot content size was large, the default. The ordinary tabletop already fixes its typography at Large. The inline edition block caused the earlier reduction in available board space. QA now requires the size label and the runner defaults to Large with post-boot verification and explicit overrides. Existing catch-up settings remain intact.

Inspected the new game, selected and four-name attachments plus the returned Standard still. The rim carries vertical side names and centered upper and lower tags. The lower-right sparkle opens the rule and selects 5896 or returns to Standard. Four names stayed apart, star and editor reached 44 points and invite and name frames stayed fixed. No send. Temporary device removed and Simulator verified closed. Whitespace, shell syntax and doc freshness passed. Ordinary lobby, product docs and rules remain unchanged pending owner review. No fresh review or completion gate during this checkpoint.

### Lobby round two

Owner rejected vertical names and the round sparkle badge. Keep standard / checkpointed, DEBUG only. Use horizontal side names in the upper corner space and original slanted, yellow, gently pulsing 5896 lettering at the lower right inspired by the requested title-screen splash. Keep the same three native states, route, size and geometry checks plus horizontal name bounds and a motion-preference source check. Same initial plus two diagnosed retry limit. Stop for owner selection, no third round or production changes without direction.

Round two attempt one produced all three states. The final XCTest queried the splash while the native Use Standard alert still covered the app. The test failure, runner log, hierarchy and still show a missing background element at dismissal. Harness correction mirrors the enable path by waiting for alert dismissal and the control to reappear. No visual change. Rerun the same route.

Round two passed on attempt two at verified default Large. Identical installed and built extension hash prefix 4620c0bb on both attempts. Reviewed all three clean attachments and the final Standard still. Horizontal nameplates are separated and clear of land. The lower-right splash opens the rule, confirms selection with a check and returns to Standard. Name and invite frames remained fixed. Source checks confirmed Reduce Motion and Skip Animations suppress the pulse. Temporary simulator removed, Simulator closed. Doc freshness and diff whitespace passed. The two-round budget is exhausted. Await owner approval or further direction before production, reviews or gate. Gameplay, production flow, design and QA contracts are unchanged in this round.

### Owner-directed title sparkle and solo table

Owner requested a new sparkle location and asked about the one-person layout. Retain standard / checkpointed for one additional DEBUG round. Keep the board clear and move the sparkle into the header opposite Player Record. Use a slanted yellow edition label with the sparkle when selected. Keep horizontal names and plus signs centered on the same seats, with no changes to real membership. Proof lock: one isolated iPhone 17 catalog at verified default Large, three attachments (full 5896, fresh Standard, reopened host alone in 5896), switch both ways, compare open/filled frames, tap sizes, name separation, board clearance and roster count. Inspect installed hash, stills and motion preference source. Initial plus two diagnosed reruns. Diff, doc freshness, simulator cleanup and owner review before production or gate. No send.

Attempt one captured the full and fresh states, then the lab could not find Solo 5896. The xcresult at line 8395, exported hierarchy, runner log and simulator still show the Lobby menu without that action. Move the shortcut from the conditional chip row to the actual nested Lobby menu and rerun the same test. No product change.

Attempt two passed the navigation, switching and seat geometry assertions. Visual inspection of the solo attachment and direct still caught a stale-state warning. Both fixture states shared ux-5896 despite representing separate matches. The driver retained the full table's rev 3 ahead of the solo rev 0. Assign the full fixture its own ID, assert the warning absent and use the final allowed capture for these same three states. No changes to receipt logic or the design.

Final isolated catalog passed at default Large with matching build and installation hash prefix 29ef7eb8. Inspected fresh, full and reopened solo attachments and final still. The host sees their editable name below the board, three plus signs, Waiting for Players and no stale warning. All three open centers matched the corresponding horizontal guest tags within one point. The header sparkle toggled the edition via the rule prompt without shifting the name or invite. Motion respects Reduce Motion and Skip Animations. Temporary device removed and Simulator closed. Doc freshness and whitespace passed. Await owner decision. DEBUG-only checkpoint, no live sends or production changes. Current design, QA, architecture and product docs unaffected.

### Edition placement above the primary action

Owner accepted the horizontal fixed-seat lobby and rejected the title treatment. One new standard / checkpointed DEBUG round for the proposed placement between the name and Send Invite or Start Game. Preserve board, title, seat anchors and actions. Try a centered, restrained sparkle and level edition name with a selection mark. Keep the rule prompt and lock after inviting. Lock the isolated iPhone 17 lobby-sparkle catalog at verified default Large. Three states: new game, selected invite and full Start Game. Also assert solo waiting, 44-point tap area, clearance from the name and action, stable frames and on/off round trip. Inspect attachments, live size, installed hash, final still and motion gates. Initial plus two diagnosed retries. Whitespace, doc freshness and device cleanup. Stop for placement approval before integrating or running fresh reviews and final gate. No sends.

Attempt one failed before loading the extension. The xcresult reported a non-hittable Messages conversation label at a transient 6.8-point height, while the exported hierarchy showed 20.3 points and the final still showed the regular conversation list. No lobby attachments. Classify as simulator startup instability and retry unchanged on the initialized device within the locked budget.

Attempt two reached all three captures and the solo waiting state. The xcresult compared the edition row with the header at y=134 because the header exposes the same waiting value. The still showed the real status below the row. Use a distinct accessibility identifier for the footer and assert its label. Separately the attachments showed the flexible dividers squeezing the label onto two lines. Fix the one-line label at intrinsic width and reserve matching icon widths. Keep the 252 by 44 target shown in the hierarchy. Final allowed retry on the same route.

Final attempt passed. Ended a hung optional pre-launch simctl terminate command on the isolated device. The same catalog then performed the required cold launch and verified default Large, matching installed and built hash e586885d. The three XCTest attachments and final waiting still show a centered, single-line edition row between name and action with no title decoration. Selection preserved all three frames. The full, fresh and waiting layouts cleared the 44-point target, and Reduce Motion and Skip Animations still pause the sparkle. Temporary device removed, Simulator app closed, unrelated sessions preserved. Scoped diff and doc freshness passed. Only the active plan changes for documentation. Production and QA contracts remain unchanged pending owner approval. No fresh reviews or final gate at this checkpoint.

### Shimmer choice checkpoint

Standard, checkpointed. Owner requested three splash lettering options without a star. Keep the approved seats and the existing gap. Lock proof to one DEBUG full lobby fixture with three treatments, three clean attachments, recorded motion, default Large and build identity, 44-point target and name/action clearance assertions, motion suppression source inspection, diff and doc freshness. One isolated iPhone catalog attempt plus at most two diagnosed retries. Stop for lettering selection before production, reviews or completion gate.

First attempt passed on iPhone 17 with verified Large and matching built and installed extension hash 20b425ed. Reviewed Pixel, Bounce and Gilt attachments, final still and sampled recording frames. The highlight travels across each title and each keeps the same hit frame with clearance above Start Game and below the editable name. Source inspection confirms Reduce Motion, skipped animations and rule presentation hold the effect still. Temporary device removed and Simulator closed. Await owner selection. Only this plan changes for documentation, with production design, behavior and QA contracts unchanged. Reviews and completion gate deferred at checkpoint.

### Pixel title checkpoint

Standard, checkpointed. Pixel lettering chosen. Try it at the lower right of the title with one-tap Base Edition ↔ 5896 Edition before inviting. Preserve locked games. Lock evidence to the sparkle catalog on isolated iPhone 17, default Large and hash match, three captures (full, base invitation, switched invitation), recording, target and seat clearance, reverse switch and waiting state assertions, motion guard inspection, scoped diff and doc freshness. One attempt plus two diagnosed retries. Await placement choice before production, reviews and final gate.

Attempt one stalled before fixture installation. The optional Messages termination and required launch both hung. Shut down the isolated device after two minutes in launch, producing simulator error 405. Retry after a cold boot with the same build and fixture.

Attempt two passed after ending the stalled optional termination and allowing the required Messages launch to proceed. Verified Large and matching extension hashes 0de1ddf3. Reviewed three screenshots, waiting still and video showing cream Base Edition switching to shimmering yellow 5896 Edition and back. The title placement clears names, robber and action. UI tests confirmed 44-point target, fixed name, edition and invite frames, reversible selection and consistent waiting seats. Source retains motion suppression and locks edits after invitation. Temporary device deleted, Simulator closed and unrelated session preserved. Only this plan changes for documentation. Product, design and QA remain unchanged awaiting placement approval. Reviews and final gate deferred.

### Pixel spacing refinement

Standard, checkpointed. Keep the chosen angled title placement and one-tap interaction. Tighten title spacing, optically center the two lines with the splash and redistribute the excess space above the board. Lock proof to the same isolated iPhone sparkle catalog, verified Large, matching binaries, full and both invite captures, final waiting still, recorded motion clearance, existing seat, hit target and toggle assertions, diff and doc freshness. One run plus at most two diagnosed retries. Stop for visual approval before production, reviews and final gate.

First attempt passed on iPhone 17 at verified Large with matching b009d115 extension hashes. The splash sits 11 points closer vertically and 22 points farther inward, with the title counterbalanced 14 points left. Raising the board 16 points leaves more space above the action. Reviewed full, Base, 5896 and waiting layouts plus recording samples for robber clearance. Hit targets, seat positions and both switch directions passed. Temporary simulator removed. Only this plan changes for documentation pending approval. Reviews and completion gate deferred.

### Header composition comparison

Standard, checkpointed. Spacing alone did not settle the header. Compare a centered stacked title and straight subtitle against a single-line title with an angled splash. Keep the same board, roster, fixture and selected rule. Lock proof to two clean full-lobby captures in one isolated iPhone catalog run with Large verification, hash match, frame and hit assertions, motion samples, scoped diff and doc freshness. One attempt plus two diagnosed retries. Stop for selection before production, reviews or final gate.

First attempt passed on iPhone 17 at verified Large, matching build and installed hash 8faa758d. Reviewed both clean captures and motion samples. The single-line title keeps the angled pulse and the centered subtitle shimmers without scaling. The header button cleared 44 points, the top seat, local name and main action retained their frames, and the simulator was removed. Only the plan changes for documentation pending selection. Reviews and final gate deferred.

### Compact centered edition checkpoint

Standard, checkpointed. Owner prefers B. Preview a 106 × 12 point shimmering subtitle under the unchanged stacked title, preserving the hit target. Leave Settings and the hopping robber unchanged while explaining their history. Lock to the isolated iPhone sparkle catalog, Large and hash check, full, Base and switched captures, final waiting still, motion sample, center alignment, hit and toggle assertions, scoped diff and doc freshness. Initial run plus at most two diagnosed retries. Stop for sizing approval before production, reviews and final gate.

Owner added stats alignment while the size comparison was running. Keep standard/checkpointed. Align Player Record and the stacked title in one centered row above the edition. For the new alignment run repeat the same proof set and budget with an explicit vertical midpoint and 44-point Player Record check in the same fixture.

Compact attempt one timed out during the expanded canvas wait before any named attachments. Failure hierarchy and simulator still show the expanded lobby. Retry on initialized simulator including the requested stats alignment without changing readiness checks.

### Rules shortcut comparison

Owner asks whether to mirror stats with Rules. Standard, checkpointed. Use the compact centered preview before and after a matching info.circle. Reuse the existing edition-aware Rules view with direct return to lobby. Keep Settings intact. For this added direction lock to one isolated Large iPhone sparkle run, hash match, three captures, motion sample, mirrored 44-point buttons, Base and 5896 Rules contents and return, toggle and seat checks, scoped diff and doc freshness. One run plus at most two diagnosed retries. Await owner decision before production, reviews or final gate.

Owner confirms a short, immediately visible 5896 description and ordinary rules for Base. Capture the full lobby and both Rules screens. Assert description presence and absence plus back navigation and retained selection.

Compact attempt two passed including stats alignment at verified Large and matched hash 6c6083a9. Reviewed all three captures, waiting still and switch recording. Follow-up [Beta 1.2 #65](https://github.com/kunal-sharda/UnluckySevens/issues/65) tracks the lobby rollout separately from #45.

Rules shortcut passed on attempt one in Messages on iPhone 17 with verified Large and matched installed and built hash 63fa05d6. Reviewed full roster, both Rules pages, motion and final waiting still. Stats and Rules align with title within one point. The regular objective and topics appear in Base. The 5896 bonus appears above the objective with expandable details. Both return to the same edition. Solo, full and reversible pre-invite assertions passed. Temporary device removed. Owner decision pending on moving #65 out of DEBUG. Only this active plan changes for documentation at the preview checkpoint. Production docs, reviews and completion gate await approval.


### Approved integration and video

Owner explicitly approved integrating compact B with Rules and requested video. Standard, checkpointed approval passed. Freeze ED-006/007 to production source readback, testLobbySparklePreview plus testEdition5896Invite through Messages at default Large, matched binaries, screenshot and recording inspection, scoped diff, doc freshness and standard completion gate. One initial attempt plus at most two diagnosed retries per route. Use isolated build worktree if unrelated workbench files still block audit. Reuse ED-001–004 evidence for unchanged engine and transport. Fresh product UX, behavioral and constraint audits for this UI delta. No change to architecture or game logic. Close #65 only after verification.

Both integrated catalog routes passed on attempt one on iPhone 17 at verified default Large with matched hash bce0dad1. Reviewed full, solo, guest, draft, Rules and dismissal frames, plus the recording. UI assertions cover symmetry, 44-point targets, fixed frames, two-way selection, bonus visibility, returns and locked guest subtitle before and after joining. Host invitation dismissal used the DEBUG fixture. LobbyDriverViewModel passes draft5896 into the outgoing BoardRulesV1. No external message. Delivered video combines the clean edition and Rules sequence with a separate full lobby shot. Simulator removed. Product UX reviewer passed ED-005 through ED-007 after inspecting the captures, source and recordings.

Fresh behavioral review passed ED-006 and ED-007 against both result bundles, binding, serialization and receipt. The fresh constraint auditor passed ED-001 through ED-007 with no blockers. Updated DESIGN, UI flows and QA. No engine, protocol, architectural, product scope or historical doc changes. Primary checkout harness audit reported the same four unrelated iPad workbench files as before. Preserve those files and run the full gate on a clean detached copy of the integration commit with the existing ignored output evidence linked.

Standard completion gate passed on integration commit d2a8718 in the clean detached checkout, including contract, harness audit, whitespace, documentation and simulator build. Delivered a 26-second recording. Verified Beta 1.2 issue #65 closed as completed. Removed the temporary worktree and preserved the original evidence and unrelated scratch files.
