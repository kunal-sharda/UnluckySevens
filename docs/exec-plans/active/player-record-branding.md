# Player Record branding

## Execution Settings
- Validation profile: `lightweight`
- Delivery posture: `direct`
- Rationale: remove one third-party name from an existing heading for [public release preparation](https://github.com/kunal-sharda/UnluckySevens/issues/48). Preserve layout, gameplay, card names and scoring.

## Locked proof
Scan tracked App, MessagesExtension and Packages sources and resource names. Update the heading and UI flow wording. Run testRecoveryGamesLibraryUsesDedicatedSurface through the iPhone catalog at Large and inspect the Player Record capture. Up to two diagnosed retries. Run doc freshness and the lightweight gate.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| BRAND-001 | observable | owner | Overall Stats visible in Player Record | Messages catalog and screenshot | report:record-20261231T214056Z | pass | Existing heading only |
| BRAND-002 | mechanical | owner | No CATAN name in tracked product strings or filenames | Source and filename scan | report:tracked-name-scan | pass | Excludes artwork contents and external listings |
| BRAND-003 | observable | owner | Both credited icons and license appear under Help with support preserved | Installed Messages route and source readback | report:help-20261231T214804Z | pass | Additive footer |
| BRAND-004 | mechanical | owner | Inventory and public wording review with limits recorded | Dated audit and source comparison | report:artwork-audit-20261231 | pass | Report only |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | no | not-applicable | Narrow copy and attribution changes |
<!-- fresh-review:end -->

## Living record
Build 9 includes the old heading. This change is for a future build. No determination of asset rights or legal clearance.

Tracked product text and filenames have no matches for CATAN, Teuber, Kosmos or Colonist after the substitution. Internal specifications and history still identify the ruleset. [Artwork credits](../../design/README.md#artwork-credits) identify two Noun Project assets and credit remaining artwork to the owner. The tracked app sources contain no corresponding creator credits. Before listing publicly, verify which licenses apply to Factory and Ship and provide attribution if required. The [license options](https://help.thenounproject.com/hc/en-us/articles/200509798-What-licenses-do-you-offer-for-icons) vary by download. External metadata, embedded artwork, and rulebook wording comparisons remain outside this text check.

Attempt one showed the new heading legibly on the installed simulator but the added nested static-text query failed. Use the Messages-level label query as for the adjacent title, with a bounded wait. No production change.

Attempt two passed in 20261231T214056Z-iphone at verified Large with matched extension hash c81382cf. Inspected Overall Stats and confirmed the full heading fits. Exact label, honors and recent games checks passed. Temporary device removed. Updated UI flows only. No change to design language, QA policy, rules or architecture.

The primary checkout audit flagged four pre-existing ignored iPad workbench files. Preserve them and validate the committed tree in a detached checkout.

## Artwork credits and public copy audit
- Validation profile for this continuation is lightweight and delivery is direct. Add only a credit footer to the existing scrollable Help page using its current typography and link style. The owner confirmed free downloads. Preserve every asset, name, action, rule and existing string. Review other surfaces without editing them.
- Locked proof before edits: one dedicated iPhone Messages catalog journey at Large using the ready lobby. Check both creators, source links, license and existing support actions, inspect Help, verify link targets in source. At most two diagnosed retries. Audit tracked asset inventory, branding and instructional text against accessible official material, plus public links. Record gaps in a dated audit. Run doc freshness and lightweight gate in a clean checkout if the same scratch files remain. No store edits or publication.

The first credit build needed @ViewBuilder for the two sibling sections. Attempt two passed testHelpArtworkCredits at Large on iPhone 17 in 20261231T214804Z-iphone, matching extension hash f47e7370. Inspected Help. Both names, source links, modification note, license and the two existing support controls fit. Back returned to Settings. Verified destinations independently over HTTPS without tapping out of Messages. Temporary simulator removed. See the [audit](../../quality/audits/2026-12-31-artwork-and-public-copy.md) for source attribution, public copy, observed similarities and scope limits. The owner confirmed the downloads were free. No assets or rules changed. As in the earlier slice, use a clean checkout to preserve unrelated ignored iPad scratch.
