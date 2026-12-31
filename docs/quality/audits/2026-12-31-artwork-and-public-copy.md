# Artwork and public copy review · 2026-12-31

The owner requested attribution and an audit without removals. Scope is the Beta 1.2 tree starting at df07b0e, its new credits, and accessible public pages. These findings describe observable similarities and gaps. They do not establish legal clearance or predict App Review.

## Release follow-up

1. The configured [product URL](https://ksharda.me/unluckysevens) redirects to a 404. The only reference to the product constant outside its declaration was a test. Check the actual marketing and support URLs before submitting [#48](https://github.com/kunal-sharda/UnluckySevens/issues/48). The [privacy URL](https://ksharda.me/unluckysevens/privacy) redirected to a [working policy](https://spinup.ksharda.me/unlucky-sevens/privacy) whose support instructions still refer to TestFlight.
2. GitHub reports public visibility. The [README](../../../README.md) on both the working branch and the tracked default branch explicitly describes a standard Catan implementation. [PRODUCT.md](../../../PRODUCT.md) and planning documents also name it. This is public developer copy. Keep that distinction in mind when sharing a repository link.
3. The [recorded beta description and review notes](../../exec-plans/completed/first-friends-testflight-release.md) use Unlucky Sevens and describe Messages play without claiming official affiliation. No matching public App Store listing surfaced in a name and developer search. Live App Store Connect fields, screenshots, keywords and future promotions remain unverified. Check the actual submission separately.

## Artwork and visual comparison

The tracked bundle inventory contains 15 app icon PNG sizes, 12 Messages icon PNGs, six board stamps, 15 mini resource stamp PNGs and two tabletop SVGs. The [credits](../../design/README.md#artwork-credits) name the two external works. The owner confirmed free downloads. The source paths, creator names, license link and adaptation note follow [Noun Project guidance](https://help.thenounproject.com/hc/en-us/articles/200509928-How-do-I-give-creators-credit-in-my-work) and [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/). The three Help destinations returned HTTP 200. Source links use the recommended title browse pages. Original item IDs were not in the tracked credits. Authorship of the remaining artwork relies on the owner's record.

Compared the six stamps, masked seven icon and Beta 1.2 table capture with pages 1–3 of the [2025 rulebook](https://www.catan.com/sites/default/files/2025-03/CN3081%20CATAN%E2%80%93The%20Game%20Rulebook%20secure%20%281%29.pdf). The strongest resemblance is the combined island outline, terrain colors, pale number discs with red sixes and eights, probability dots, coastal ports and house silhouettes. The app uses individual line drawings on flat tiles, a dark felt surround, corner players and a masked seven mark. The reference uses landscape illustrations and a sunset wordmark. No direct reuse was apparent in these samples. This was a visual sample, not a forensic comparison of every asset or third-party digital edition.

## Names and instructional text

A case-insensitive scan of App, MessagesExtension, Packages, Config, Project.swift and the UI test tree found no CATAN, Settlers of, Colonist, Teuber or Kosmos strings. Build 9 predates the Player Record rename and these Help credits.

Compared 476 single-line quoted Swift fragments containing at least five whitespace-separated words in the extension, app and package source trees, including debug material. Lowercased and split on non-ASCII-alphanumeric separators, then compared contiguous words within each fragment against the indexed English [2020 rules and almanac](https://www.catan.com/sites/default/files/2021-06/catan_base_rules_2020_200707.pdf) and 2025 rulebook. This screens for literal overlap. It can miss composed strings, paraphrases, image text and PDF extraction differences.

- The longest match was eight words in the Objective sentence in [GameRulesReferenceView](../../../MessagesExtension/Sources/Features/Utilities/GameRulesReferenceView.swift) against 2025, seven against 2020. Both express the ten-point win condition. No longer matching passage surfaced. Other overlaps concerned turn order, building, stealing or award names. Word counts do not define a legal threshold.
- The 2025 component list calls the two-resource card Invention. The app retains Year of Plenty. Names differ across editions. All existing terminology, rules, artwork and public descriptions were preserved.
