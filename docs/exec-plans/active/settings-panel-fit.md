# Settings panel alignment

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: owner requested consistent insets, less footer space and centering in the visible Messages area. Keep the existing controls and navigation.

## Locked proof
Use iPhone 17 at Large with scripts/ui-screenshot-catalog-ownership.txt for game and lobby. Inspect both Settings attachments, measure margins, check Privacy Policy and navigation and preserve board and game state. At Accessibility Medium run scripts/ui-screenshot-catalog-utility-accessibility.txt to retain scrolling and nested destinations. One diagnosed correction per route. Fresh constraint and UX review, diff, doc freshness, completion gate. No game or host lifecycle changes.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| FIT-001 | observable | owner | Center Settings and align rows with less footer space | Measure both root captures and inspect labels | report:normal-settings | pass | Lobby and game |
| FIT-002 | observable | UI flows | Preserve navigation and board | Settings integration and accessibility routes | report:normal-and-ax | pass | Controls reachable |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:fit-review-2026-12-30 |
| product-ux | yes | pass | report:fit-review-2026-12-30 |
<!-- fresh-review:end -->

## Living record
Previous host probe on iPhone 17 places visible Messages at y 72–874 and the usable game canvas at 112–860. Settings was centered on the latter, 13 points too low. See [Settings entry](game-info-settings-entry.md) and [toggle](ownership-cue-preview.md). Preserve unrelated edits.

The previous Large captures measured 93/67 pt top and bottom in game and 117/91 pt in the lobby, with 48 pt after Privacy Policy. The root now supplies a bounded center adjustment derived from the measured host and canvas origins. The menu sums actual title and row heights and retains scrolling, a fixed accessibility-height cap, and nested page height rules. Horizontal insets are 20 pt. No changes to host measurement, settings storage or game state.

Large game and lobby routes passed with matching hashes and stable game evidence. Native screenshot sampling against the 72–874 pt host measured equal margins of 94 pt in game and 118 pt in the lobby. Space below Privacy Policy fell from 48 to 20 pt. The first lobby attachment contains an unrelated system notification above the panel. Use the single allowed lobby correction for a clean capture after that transient banner has cleared, retaining the original separately. No app changes.

Accessibility Medium passed through Settings, Rules and recovery navigation. Its panel retains 91 pt above and below, with the larger list scrollable under the title. Controls and expanded facts display at the requested size.

Independent constraint and product UX review passed both constraints with matching build and installed hashes, aligned header, centered panels and scrollable accessibility layout. DESIGN owns the layout adjustment. No change to game behavior, architecture, QA routes or historical docs.

Clean lobby recapture passed with the same 118 pt margins and 20 pt footer. Simulator removed and cleanup verified. Doc freshness, diff checks and selected verification contract passed. The completion gate stopped at unrelated plan metadata errors and four iPad workbench files before the global build. Scoped native builds passed.
