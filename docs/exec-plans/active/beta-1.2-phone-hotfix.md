# Beta 1.2 phone fit and bubble hotfix

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: backport the approved table fit and #17 to c5e3f4f. No distribution or release acceptance. Exclude #66, engine changes and protocol changes.

## Proof
Port f9dddfd, 95ef3f2, 8cf4f3a and 118a063 without branch-specific execution history. Extend the geometry test with 420 and 428. Run testCaptureDefaultTableSpacing through the Messages catalog at Large on iOS 26.5 for SE3, 13 mini, 14, 15, 16 Pro, 11, Air, 13 Pro Max, 15 Pro Max and 16 Pro Max. Verify the ten default portrait sizes, installation hashes, setup, offer and discard visually and all eleven states via assertions. Verify #17 with TranscriptBubbleCopyTests, TranscriptTransportSupportTests and StatePublicationHandoffTests and compare sources to the previously reviewed composer proof. No new sending or composer claim. Run GameShellLayoutMetricsTests and MessagesHostLayoutStoreTests. Up to two diagnosed retries per journey, no blind reruns. Fresh reviews, scoped branch diff, doc freshness and standard gate. Preserve the main checkout.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| HOT-001 | observable | owner | All ten sizes clear controls at default text and preserve table frame | Catalog, captures and recorded dimensions | report:ten-phones | pass | Phone fit |
| HOT-002 | mechanical | #17 | Two-line setup and turn bubbles retain history text and existing payload | Copy, transport and publication tests plus source diff | report:units-and-hot_behavior | pass | Receipt identity |
| HOT-003 | mechanical | owner | Include all nine widths and only intended backport | Unit suites and source comparison | report:units-and-hot_arch | pass | Branch isolation |
| HOT-004 | judgment | DESIGN | Readable setup and controls | Review captures | report:hot_ux | pass | Visual quality |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:hot_audit |
| product-ux | yes | pass | report:hot_ux |
| behavioral | yes | pass | report:hot_behavior |
| architecture | yes | pass | report:hot_arch-refreshed |
<!-- fresh-review:end -->

Superseded pre-clarification architecture review passed. Compared runtime sources to acbcc4d. Only #17 is excluded. Controller owns geometry, residual safe area applies once and local scroll boundaries leave the grabber alone. No engine or transport changes. The temporary shell coordinator failed before launching the harness on an empty argument list. Removed its unbound-variable flag and verified the first build started.

Owner clarified bubbles, not Rules. Discard the initial queue as hotfix evidence and repeat on the corrected source. Retain only the test helper needed for pulls on the table. Refresh all reviews.

Corrected architecture review passed HOT-002 and HOT-003. Runtime matches acbcc4d except for the three #66 files, which match c5e3f4f. Copy, publication path and transport support match f9dddfd exactly. Setup and turns reuse the history summary as subcaption. Engine, payload and session policy are unchanged. Both initial simulator results were moved under output/superseded and excluded.

All 61 tests passed in output/units.xcresult. Fresh behavioral review passed HOT-002 and HOT-003 against the corrected sources, prior composer proof and results. The 34 copy, transport and publication tests cover both native fields, single-caption exceptions and handoffs. The other 27 cover sizing and host behavior, including 1,530 width, height and inset combinations. Original iPhone 17 draft evidence only, no fresh composer or delivery claim.

Corrected matrix passed 16 Pro, 13 mini, 14 and 15. Verify the simulator device profile's default canvas and scale, native still size and XCTest exports separately. Odd widths 1125 and 1179 produce 1124 and 1178 pixel attachments. The mini's native still is 1080×2340 and its default layout canvas is 1125×2436 at 3x. No size overrides.

11 and Air passed. Fresh UX review passed setup, offer controls and discard for 13 mini, 14, 15 and 16 Pro and the prior three bubble drafts. iOS notification obscures the iPhone 14 offer heading only in that activation. The target controls remain visible and tested. Flag in local gallery.

13 Pro Max, 15 Pro Max and SE3 passed. Fresh UX review passed all 12 checks on 11, Air, 13 Pro Max and 15 Pro Max with clear headings and footer separation.

All ten default Large testCaptureDefaultTableSpacing runs passed first attempt on corrected sources in output/{se,13-mini,14,15,pro,11,Air,13-Pro-Max,15-Pro-Max,max}. Each run's installed hash matches its own build. Verified native still, logical canvas, scale, result, 11 attachments per size and all 110 local gallery links. UX reviewer passed all 30 setup, offer and discard inspections including SE and 16 Pro Max. All simulators shut down and Simulator closed. Scope is ten representative portrait sizes on iOS 26.5, not every hardware or OS variant.

Independent audit passed HOT-001 through HOT-004 on corrected sources, all ten result bundles and installed hashes, capture dimensions, selected stills and 61 tests. No blockers. Original Beta 1.2 evidence linked locally for the repository audit.

Standard completion gate passed including contract, harness audit, doc freshness and generic simulator build. Updated architecture, design, UI flows, QA and host guidance. Decisions, historical records and protocol remain unchanged. No archive or distribution.
