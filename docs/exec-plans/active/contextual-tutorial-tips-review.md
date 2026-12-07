# Contextual tutorial tips content review

## Purpose and Outcome
Review the useful moments for rules and optional beginner strategy together before changing UI. This is the contextual tips pass, not standalone tutorial implementation. Owner wants a single full-map discussion before screen-by-screen changes. Related #55 (tips), #13/#14 (building/Dev), #22 (accessibility).

## Execution Settings
- Validation profile: `lightweight`
- Delivery posture: `checkpointed`
- Rationale: research and a proposed content/trigger map only; no runtime, rules, protocol or persisted preference changes.

## Plan of Work and Locked Proof
Read official CATAN rules/FAQ/playing tips, contextual-help research, existing tip categories/preferences/views and product flow ownership. Produce one review table distinguishing first-use candidates, inline guidance, optional strategy and persistent feedback. Lock this as documentation-only proof: source attribution, honest existing/proposed status, diff and doc-freshness. No new native captures or app tests. Do not implement or change cadence before approval.

## Approval Gate
Owner reviews the entire map first, including omissions and overload. All triggers, wording and presentation remain proposals. Stop at this content-review checkpoint; no productionization, fresh implementation review or completion-gate claim while approval is pending.

## Verification Contract and Fresh Review
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| TIPS-R-001 | mechanical | owner | Sources and current implementation distinguished from proposals | Read external sources and local implementation | Sources and baseline below | pass | Research, not observed novice testing |
| TIPS-R-002 | judgment | owner | Approve candidate moments before UI changes | Owner review of whole map | Current chat | pending | Stop at content checkpoint |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | no | not-applicable | Lightweight research; no implementation |
<!-- fresh-review:end -->

## Sources and Current Baseline
- [CATAN playing tips](https://www.catan.com/catan): probability, varied resources/numbers, ports and trading.
- [CATAN rules and almanac](https://www.catan.com/sites/default/files/2021-06/catan_base_rules_2020_200707.pdf): setup resources, placement, production, building, seven, development and awards.
- [CATAN FAQ](https://www.catan.com/faq/catan): pre-roll development timing, Knight versus seven, Monopoly information boundaries and road continuity.
- [NN/g contextual help](https://www.nngroup.com/articles/onboarding-tutorials/): task-relevant, restrained, retrievable assistance rather than an upfront sequence to memorize.

Recommendations below are design synthesis, not measured confusion rates. App-specific behavior follows the repository, not external variants. Existing contextual categories are buildCosts, devPurchase, actionCardTiming, victoryPointScoring. Dev-type teaching is once per learned type, with general guidance on the first presentation; purchase teaching still has a once-per-eligible-turn gate, so uniform first-time-only cadence is not implemented. The separate standalone tutorial already contains a Strategy lesson, but contextual strategy is not integrated. This corrects any broad impression that strategy content is entirely absent.

## Candidate Map — Unapproved
| # | Exact moment | Useful lesson / optional strategy | Where and how |
| --- | --- | --- | --- |
| 1 | First starting settlement, before placement | More dots mean more likely production. Favor productive locations, not just attractive resource types. | **First-time tip** above the board; keep numbers and legal corners visible. |
| 2 | Second starting settlement, before placement | This settlement determines starting resources. Consider resources your first settlement lacks. | **First-time tip** in the setup prompt, before committing. |
| 3 | First setup road | Point toward a useful future settlement location. | **Optional strategy**, folded into setup help—not another automatic popup immediately after #1. |
| 4 | First production result the local player views | Production can benefit you on another player's roll. | **Brief inline explanation** beside the hand/result; never invent a gain when the receipt cannot establish it. |
| 5 | First highlighted placement targets | Highlighted locations are legal choices, not recommended moves. | **Short legend** beside the placement prompt. Improve the highlight itself if it remains unclear. |
| 6 | First post-setup settlement placement, or an unavailable location | Explain spacing and connection to your road network. | **Contextual rule** near the board; explain a specific unavailable target only if the UI can identify the reason. |
| 7 | First city selection | Upgrades an existing settlement: double production, one additional point. | **One inline sentence** in the city-selection state. No generic Build tip. |
| 8 | First player-trade composer | Consider what your next build needs before choosing an exchange. | **Optional strategy** beside Give/Get; don't narrate the obvious controls. |
| 9 | First Bank/Port exchange | Explain the displayed rate and why your port improves it. | **Inline beneath the exchange rate**, using the actual available quote. A resource-specific port is useful when you produce that resource reliably. |
| 10 | First required seven-discard | More than seven resource cards means discarding half, rounded down; Dev Cards do not count. Consider keeping resources for a planned build. | **First-time tip** beside the exact required count; hand and selections remain visible. |
| 11 | First robber move | The chosen tile stops producing. Consider avoiding your own productive tiles. | **First-time tip** before tile selection; never simultaneously show a discard or steal tip. |
| 12 | First victim selection | Choose the player; the stolen resource is random. | **One line** beside victim choices. No extra popup over the face-down-card animation. |
| 13 | First Dev purchase / first card of each type | Preserve the existing timing/effect teaching and private ownership explanation. | **Keep existing card reveal teaching**, tighten duplication. Do not repeat the same lesson again on play. |
| 14 | First useful pre-roll Knight opportunity | A ready Knight can move the robber before rolling. Knights do not cause discards. | **Conditional hint** by the ready Knight, only when it can actually help clear a tile beside your building. |
| 15 | First Year of Plenty selection | Two resources may match. Consider completing a planned purchase. | **Inline inside the resource picker**; omit an additional effect popup if already learned at purchase. |
| 16 | First Monopoly selection | It takes opponents' resources, not Bank stock. | **Inline inside the picker**. Never suggest a resource using opponents' private hands; no promise of a profitable choice. |
| 17 | First Road Building play | Free roads still follow placement rules. Plan the route before placing the first. | **Brief line** above the first placement prompt; don't repeat before road two. |
| 18 | First hidden VP card / first personal-score inspection | Your hidden point already counts; there is nothing to play manually. | **Keep existing VP teaching**; personal score details provide the lasting explanation. |
| 19 | Opening awards, or first award acquisition/loss | Explain five continuous roads / three played Knights, two-point awards, and overtaking the current holder; show why ownership changed. | **Reference first**, in Build Costs/player details; event feedback should explain the actual change. Avoid unsolicited “chase this award” advice. |
| 20 | First Bank supply inspection | Resource and Dev supply are approximate; distinguish these dots from number-token probability dots. | **Short local explanation** beside the revealed supply. Consolidate with existing purchase guidance. |
| 21 | An actual blocked action / missing production event | Explain the real cause: unavailable stock, no legal location, wrong phase, or robber suppression. | **Persistent contextual feedback**, not a once-only lesson. Only name causes supported by authoritative state. |

## Presentation and Cadence Proposal
One topic system combining a necessary rule with at most one directly useful strategic implication. No mandatory rule/strategy tabs or separate switch proposed. First occurrence means per learner/device, not every game, subject to topic/global settings and explicit reset; exact semantics require approval. At most one teaching surface at a time; do not stack deferred tips after a forced action. Never obstruct the legal targets, hand or decision controls. Explain choices before commitment, accepted outcomes afterward. Existing Dev first-type behavior is preserved unless explicitly revised.

Do not add automatic tips for Open Lobby, Build, Give/Get basics, Cancel, End Turn or opening Build Costs. Improve disclosure of awards/deck content within the reference rather than teach scrolling. No generic 8+ hand warning every turn, automatic late-game tactical coaching, personalised hidden-hand analysis, or unsolicited full Longest Road explanation. Rare shortages/unavailable actions need truthful state feedback, not lengthy preemptive lessons.

## Living Record and Validation
December 7: owner clarified that obvious controls need no narration; useful confusing rules and beginner strategic implications belong together by topic. This map supersedes the previous first-group suggestions “Check costs and points here” and “Choose a piece you can build now” recorded in steal-card-animation-preview.md. No screenshots were generated or UI changed. Product/design/QA owners intentionally unchanged until a direction is selected. Scope remains research awaiting owner review; no feature or ticket closure.


Documentation validation: doc-freshness and diff checks pass. No app tests or new simulator proof were needed for this research-only map. Approval remains pending, so the implementation completion gate is intentionally not run.
