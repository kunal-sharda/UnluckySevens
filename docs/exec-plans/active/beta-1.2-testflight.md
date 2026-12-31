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
| TF-001 | mechanical | QA candidate | Signed Release identities, build, diagnostics tag, provisioning, privacy and debug exclusion | Inspect archive and source | artifact:`output/release/UnluckySevens-1.0-9-17e9c46.xcarchive` | blocked | Development signature verified, distribution export blocked |
| TF-002 | observable | QA candidate | Local Messages opens and focused behavior passes | Hosted smoke and extension tests | report:20261231T072327Z-iphone; command:uls-tf9-focus-30-of-30 | pass | Debug host smoke and six focused suites |
| TF-003 | mechanical | Owner | Unique candidate for previous testers only with accurate notes | Live Apple record and privacy checks | report:Apple-sign-in-required | blocked | Verify audience and build number before upload |
<!-- verification-contract:end -->

<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | report:initial-audit-guest-fixture-confirmed-release-clearance-pending |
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
