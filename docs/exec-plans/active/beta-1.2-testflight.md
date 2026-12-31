# Beta 1.2 TestFlight candidate

## Execution Settings

- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: Owner requested another friends TestFlight build to gather real-device feedback under the scoped QA candidate route.

## Purpose and Outcome

Package the owner's repeat friends beta from clean beta-1.2 commit 17e9c460143f44dd569c2b626616ef20c3bf646d. Override CURRENT_PROJECT_VERSION=9 and ULS_RELIABILITY_CANDIDATE=beta-1.2-17e9c46 at archive time. Keep 1.0. Verify uniqueness and prior audience live before upload. No new invites, public link changes, milestone acceptance or production submission.

## Verification Contract and Fresh Review

Lock QA diagnostic candidate route. Run extension unit tests and Messages opening smoke, reuse prior diagnostics export review if unchanged, inspect signed Release archive and privacy URL, request fresh audit and run standard gate before upload. Check processing and previous group delivery separately. Retain build 8 archive, stop distribution for broken entry, state divergence or private data exposure. Do not promise downgrade. Installed updates and multi-account play need real testers.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| TF-001 | mechanical | QA candidate | Signed Release identities, build, diagnostics tag, provisioning, privacy and debug exclusion | Inspect archive and source | artifact:`output/release/UnluckySevens-1.0-9-17e9c46.xcarchive` | pass | Strict archive and distribution IPA checks passed |
| TF-002 | observable | QA candidate | Local Messages opens and focused behavior passes | Hosted smoke and extension tests | report:20261231T072327Z-iphone; command:uls-tf9-focus-30-of-30 | pass | Debug host smoke and six focused suites |
| TF-003 | mechanical | Owner | Unique candidate for previous testers only with accurate notes | Live Apple record and privacy checks | report:Apple-live-build8-manual-distribution-and-policy | pass | Unassigned preparation only. Resolve roster before distribution |
<!-- verification-contract:end -->

<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:independent-22-file-IPA-and-focused-smoke-review-unassigned-only |
<!-- fresh-review:end -->

## What to Test

Update together, then open Unlucky Sevens from + in Messages. Start a new game, join from the invite, place your first roads and settlements, and try the tutorial tips. Check that dice results stay up until dismissed. Try a pre-roll development card, trade with a friend, check remaining pieces in Build and reopen the newest bubble after switching conversations. If turns disagree, note the last action and build number. Review any diagnostic report before choosing to share it.

Known issues under test include simultaneous joins and trade handoffs across phones. Independent-device acceptance is pending.

## Progress

Build 8 is the prior local archive. Live Apple status pending.

Generation required access to Tuist cache. Initial archive command stopped at scheme lookup, before compilation. Generated workspace lists UnluckySevens, so use that scheme. Run the reliability report catalog for opening and export cancellation, plus extension unit suite.

The extension suite covers GameDiceRollCompletionGateTests, GamePreRollInspectionTests, GamePublicPileLevelTests, GameTradePanelModelBuilderTests, LobbyScreenModelBuilderTests and ReliabilityReportTests. The diagnostic source is unchanged from fb55281, so the inspected preview, cancellation and confirmed clear in reliability-diagnostics-delivery.md remain applicable to export semantics. AppSettingsView links to the policy through AppWebLinks. Both the in-app URL and its Spinup destination returned HTTP 200 and the published local-storage and Messages policy was inspected.

Release archive output/release/UnluckySevens-1.0-9-17e9c46.xcarchive succeeded. Xcode 26.6 (17F113), iphoneos26.5, iOS 17.0 minimum, team 8B83G5AZ22. Strict nested signatures passed for me.ksharda.games.unluckysevens and its .messagesextension, both 1.0 (9). Apple Development wildcard provisioning expires 2027-08-07 and requires distribution re-signing. Candidate beta-1.2-17e9c46 present, non-exempt encryption false, extension UserDefaults CA92.1 with no tracking or collection. No UXTestFixtures, uls.uxLab, cleanShot.lobby or UXLabPanel markers in executables. Archive executable SHA256 app 2584295d95f344889dccde91f8b57ad776975e22a5f0e0719fbd291f7e99c9fe and extension ccac85836a7d2d837f624b388c8215f1532da32df64301134427cd7f96d9c5dc.

Extension suite 544/545. Raw log and xcresult identify only UXTestingFixturesTests.testFixturesCoverSingleDeviceAuditSurfaces line 92. DEBUG lobby-5896 intentionally lists Alice as a guest outside the roster (UXTestFixture.swift, editionInvite). The test assumes every default actor has joined. This is an unrelated fixture assertion, excluded from Release. Preserve source and run the six named candidate suites independently for clean evidence.

Local App Store Connect export with automatic signing failed for both targets. Xcode reported PLA Update available and no iOS Distribution certificate. Account Holder action and a fresh export are required. No upload attempted. Live Apple sign-in is needed to confirm previous audience, build availability and privacy disclosures. No enrollment changes authorized.

iPhone 17 Messages XCUITest testReliabilityReportPreviewAndCancel passed in output/ui-screenshot-harness/20261231T072327Z-iphone with matching b59433af built and installed hashes. Inspected three attachments for preview JSON and clear state. Picker cancellation and return passed. This is a DEBUG host run with build 8 defaults. The Release archive has the separate verified build 9 override. No installed TestFlight claim.

The six focused suites passed 30/30 in /tmp/uls-tf9-focus.xcresult. Simulator shutdown and app closure verified. Initial gate lacked the profile rationale, corrected and schema checked. Completion remains blocked on Apple export, live record and final audit. Resume by verifying agreement status, signing, build number, previous recipients and automatic distribution settings. Recheck candidate evidence and gate before uploading, then verify processing, beta review and group availability.

Owner hold supersedes the earlier distribution instruction. Prepare only the local build now. No upload, distribution or notification until the owner resumes. Following Apple sign-in, recheck the agreement and certificate failure through an export-only invocation using the same archive and destination export.
App Store Connect shows only expired 1.0 (8), with 28 invitations and 26 installations. The local-only export retry still reports PLA Update available and no distribution certificate. Keep build 9 archived. No send scheduled.

Owner confirmed agreement acceptance. Retry local export after account change and check distribution settings. Prepare for upload only, keep all testing and notifications on hold.

Agreement blocker cleared. Xcode exported output/release/TF9-export/UnluckySevensApp.ipa. Inspected unpacked app and extension with codesign, profile decoding, plist and executable string checks. Both strict signatures valid for Apple Distribution on team 8B83G5AZ22, exact app IDs, beta reporting enabled, debugging disabled, profiles expire 2027-08-24. Same version, candidate, platform, privacy and DEBUG exclusion findings as archive. Current Apple record has only build 8, Internal Smoke uses manual Xcode distribution, First Friends has 30 testers and public link disabled. Prior 28 invitations do not establish identical recipients. No group assignment or review submission in preparation scope. Confirm recipients before future distribution.
Fresh auditor verified the 22 IPA payload files, signatures and test evidence. Local IPA SHA256 71fe976b2d33983dc8a7ca7bc51ea2e931b2b7442b0727a2d6466a8eed9e3a03. Verdict applies to packaging and unassigned upload readiness only.

The standard gate stopped at the harness audit because four ignored iPad design files exist in the local workbench. Preserve them in place and rerun the same gate on a clean detached checkout with this plan.
The detached run requires existing ignored evidence such as beta12-production-models-final.xcresult. Link the original output directory for evidence resolution.
Standard completion gate passed in the detached checkout with original evidence linked (/tmp/uls-tf9-gate-clean2.log). Main checkout retains the four ignored artwork files. Distribution-signed IPA remains local, unassigned and unsubmitted pending owner direction.

Owner authorized upload for processing only. Use the verified archive with automatic version management disabled. Verify Apple processing, no group assignment and no testers. No beta review, Start Testing, notification or distribution authorized.

Xcode upload succeeded and Apple listed 1.0 (9) as Processing. No distribution action. Upload warnings were nonblocking. Apple flagged the April 2027 iOS 27 SDK requirement (warning reported 26.4, local bundle metadata iphoneos26.5) and LSApplicationLaunchProhibited on Mac and Vision Pro, expected for this iMessage-only app as on build 8.
App Store Connect build record 3cbb81dc-6577-4d6d-ac98-5bc0408489f7 reached Ready to Submit. Verified Groups (0), Individual Testers (0) and no invitations. No beta review submission or tester notifications. Distribution stays on hold.

Owner subsequently authorized Beta App Review only, without notifications. Created empty external group Beta Review Only and submitted 1.0 (9) with Automatically notify testers unchecked and build-specific What to Test notes. Apple shows Approved with manual Notify Testers available. Verified the sole assigned group has zero testers and the build has zero individual testers. First Friends and Internal Smoke untouched. Keep distribution on hold until authorized.

Internal email check requested. Saved the owner-provided announcement verbatim in What to Test and verified it after reload. Started 1.0 (9) for Internal Smoke only, verified Testing with one tester. Beta Review Only remains empty and individual assignments remain zero. First Friends is excluded. External distribution remains on hold. Email delivery and contents are unverified.

Owner confirmed the internal test worked and authorized external release. Verified the original announcement unchanged in What to Test and First Friends at 31 testers with public link disabled. Added approved 1.0 (9), selected Notify Testers, and verified First Friends changed from Approved to Testing with one build. No separate invitations or public link changes. Individual delivery, installations and multi-device acceptance remain unverified.
