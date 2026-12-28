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

## Earlier Candidate Map — Superseded by December 9 Proposal Below

### Inline explanations
Short facts inside existing panels or instruction areas. Do not resize the board. If text cannot fit, move elaboration to optional help; do not shrink controls.

| # | Exact moment | Useful lesson / optional strategy | Placement |
| --- | --- | --- | --- |
| 4 | First production result the local player views | Production can benefit you on another player's roll. | One short line near the observed production result/hand; no separate overlay. |
| 5 | First highlighted placement targets | Highlighted locations are legal choices, not recommended moves. | Short legend within the existing placement instruction area; no board-covering bubble. |
| 7 | First city selection | Upgrades an existing settlement: double production, one additional point. | One sentence inside city selection; no additional card. |
| 9 | First Bank/Port exchange | Explain the displayed rate and why your port improves it. | One factual line beneath the quoted rate; longer port strategy belongs in optional help. |
| 12 | First victim selection | Choose the player; the stolen resource is random. | One line beside victim choices; nothing additional during the card-fan animation. |
| 15 | First Year of Plenty selection | Two resources may match. Consider completing a planned purchase. | Inside the resource picker; optional strategy only if it fits without crowding controls. |
| 16 | First Monopoly selection | It takes opponents' resources, not Bank stock. | Inside the resource picker; no hidden-hand recommendation. |
| 17 | First Road Building play | Free roads still follow placement rules. Plan the route before placing the first. | One short line in the first-road instruction area; detailed route advice in ⓘ help. |
| 20 | First Bank supply inspection | Resource and Dev supply are approximate; distinguish these dots from number-token probability dots. | Beside revealed Bank supply, with fitting/large-text fallback to optional help. |
| 21 | An actual blocked action / missing production event | Explain the real cause: unavailable stock, no legal location, wrong phase, or robber suppression. | Persistent feedback inside the relevant action/result surface, never an optional tutorial-only error. |

### Expandable ⓘ help
Opened by the player beside the relevant instruction, then dismissed back to the same state. Rules and optional strategy stay together by topic. No auto-opening just because the topic is new.

| # | Exact moment | Useful lesson / optional strategy | Placement |
| --- | --- | --- | --- |
| 1 | First starting settlement, before placement | More dots mean more likely production. Favor productive locations, not just attractive resource types. | Tap ⓘ beside the setup instruction; explain probability while the board stays available after dismissal. |
| 2 | Second starting settlement, before placement | This settlement determines starting resources. Consider resources your first settlement lacks. | Tap ⓘ beside the second-settlement instruction; explain starting resources before commitment. |
| 3 | First setup road | Point toward a useful future settlement location. | Include as optional advice inside setup ⓘ help; no separate automatic interruption. |
| 6 | First post-setup settlement placement, or an unavailable location | Explain spacing and connection to your road network. | Tap ⓘ beside settlement placement; individual invalid-action reasons remain inline when known. |
| 8 | First player-trade composer | Consider what your next build needs before choosing an exchange. | Optional planning advice in trade ⓘ help; no automatic Give/Get tutorial. |
| 10 | First required seven-discard | More than seven resource cards means discarding half, rounded down; Dev Cards do not count. Consider keeping resources for a planned build. | Keep the required count inline; ⓘ explains the rule and optional keep-for-next-build advice. |
| 11 | First robber move | The chosen tile stops producing. Consider avoiding your own productive tiles. | Tap ⓘ beside Move Robber for blocking and strategy; no popup during placement. |
| 14 | First useful pre-roll Knight opportunity | A ready Knight can move the robber before rolling. Knights do not cause discards. | Relevant, unobtrusive ⓘ help by the pre-roll instruction/ready Knight; do not auto-open. |
| 19 | Opening awards, or first award acquisition/loss | Explain five continuous roads / three played Knights, two-point awards, and overtaking the current holder; show why ownership changed. | Expandable reference in Build Costs/player details; actual transfer feedback stays inline. |

### First-time teaching cards
Reserve deliberate modal teaching for existing Dev/VP reveals. New first-open opt-in is the separate entry card below, not a new gameplay lesson.

| # | Exact moment | Useful lesson / optional strategy | Placement |
| --- | --- | --- | --- |
| 13 | First Dev purchase / first card of each type | Preserve the existing timing/effect teaching and private ownership explanation. | Keep existing first/general and first-type Dev teaching card; no duplicate effect popup at play. |
| 18 | First hidden VP card / first personal-score inspection | Your hidden point already counts; there is nothing to play manually. | Keep existing first VP teaching card; subsequent explanation is available in score details. |

### First-open opt-in preview
Owner requests one opt-in card on first lobby opening that also explains the ⓘ convention. Proposed copy: “Want tips as you play?” / “Get help with unfamiliar rules and a little strategy when it’s useful.” / “Tap ⓘ beside an instruction for rules and advice—even with tips off.” Actions: Show tips and No thanks. Quiet settings reminder. No second introductory popup during gameplay. Parent owns this content map; tutorial_opt_in_preview agent owns a checkpointed native preview and its plan. Real persistence/migration and actual contextual ⓘ controls remain outside this preview; do not claim they are delivered.

## Presentation and Cadence Proposal
One topic system combining a necessary rule with at most one directly useful strategic implication. No mandatory rule/strategy tabs or separate switch proposed. First occurrence means per learner/device, not every game, subject to topic/global settings and explicit reset; exact semantics require approval. At most one teaching surface at a time; do not stack deferred tips after a forced action. Never obstruct the legal targets, hand or decision controls. Explain choices before commitment, accepted outcomes afterward. Existing Dev first-type behavior is preserved unless explicitly revised.

Do not add automatic tips for Open Lobby, Build, Give/Get basics, Cancel, End Turn or opening Build Costs. Improve disclosure of awards/deck content within the reference rather than teach scrolling. No generic 8+ hand warning every turn, automatic late-game tactical coaching, personalised hidden-hand analysis, or unsolicited full Longest Road explanation. Rare shortages/unavailable actions need truthful state feedback, not lengthy preemptive lessons.

## Living Record and Validation
The owner approved production wiring of the reviewed topics. [Gameplay tips integration](gameplay-tips-integration.md) owns implementation and evidence, superseding the preview gates and earlier cadence proposals below.

December 7: owner clarified that obvious controls need no narration; useful confusing rules and beginner strategic implications belong together by topic. This map supersedes the previous first-group suggestions “Check costs and points here” and “Choose a piece you can build now” recorded in steal-card-animation-preview.md. No screenshots were generated or UI changed. Product/design/QA owners intentionally unchanged until a direction is selected. Scope remains research awaiting owner review; no feature or ticket closure.


Documentation validation: doc-freshness and diff checks pass. No app tests or new simulator proof were needed for this research-only map. Approval remains pending, so the implementation completion gate is intentionally not run.

December 7 follow-up: owner approves splitting display treatments and requests an agent-built opt-in preview with the ⓘ explanation included. All 21 topic IDs are preserved across three groups (10 inline, 9 expandable help, 2 existing teaching cards); wording and individual placements still await review. This supersedes automatic-popup proposals for setup/discard/robber. Inline factual/status text must remain useful when optional automatic teaching is off; No thanks never removes manually requested help. The opt-in controls future automatic teaching rather than essential action feedback. Agent preview plan separately locks visual proof and approval gate.

## First In-game Review Group — Setup
Owner authorizes production opt-in integration on December 7; opt-in implementation/proof now belongs to tutorial-opt-in-integration.md. The next content review group is actual setup (#1/#2/#3 plus the short legal-highlight legend #5), not the standalone tutorial. No setup help UI is implemented by this content entry.

| Instruction context | Proposed on-demand help content | Intended presentation |
| --- | --- | --- |
| First settlement | Settlements collect from neighboring tiles when their numbers roll. More dots mean more likely production; consider productive numbers and useful resources. | ⓘ directly beside setup heading; a dismissible explanation, preserving placement/camera state. |
| Second settlement | This placement gives starting resources from each neighboring producing tile. Consider resources your first settlement lacks. | Same help control with context-specific copy, available before committing. |
| Setup road | Consider which future settlement location this road leads toward. | Optional advice in the same help surface, no automatic pop-up. |

A short placement legend clarifies that highlighted corners/edges are legal choices, not ranked recommendations. It belongs in existing instruction space only if it fits without changing the board frame; detailed rules remain behind ⓘ. Proposed copy, help presentation and placement still require screen review. The current GameSetupPlacementModel already distinguishes first/second settlement and road titles; reuse that context without a new rules implementation. Early automatic teaching is not expanded by this step. Source/history records are unchanged; no new rules or strategy claims are shipped.

## December 9 — Two-format Proposal for Whole-game Review

Owner rejects floating/inline tutorial additions because of visual clutter and device-layout fragility. Use full dimmed overlay tips for selected first-time teaching and intentionally opened info boxes for contextual reference. Remove the proposed glowing-corners legend: obvious controls need no narration. Existing action instructions, exact required counts, quotes and truthful unavailable-action feedback remain normal UI, not optional tips. This supersedes the earlier three-format map and setup-only on-demand recommendation. The first-lobby opt-in is integrated separately in tutorial-opt-in-integration.md; gameplay help/cadence below is still proposed.

Proposed automatic topics, only with tips enabled: (1) first settlement probability/resource variety, (2) second settlement starting resources/resource gaps, (3) Bank/Dev interaction discovery at the first eligible local post-roll opportunity if still undiscovered, (4) first required discard rule and keeping a planned build, (5) first robber move blocking/random stealing/avoiding own tiles, (6) first Dev purchase general timing plus received effect, then a brief explanation for each unseen type. VP is part of that last family, not a separate extra popup. Knight teaching can cover robber basics without a duplicate lesson. Bank/Dev introduction is once per learner, replacing the currently recurring eligible-turn teaching only after approval.

Overlay budget: generally 25–40 words, up to 50 for the combined first Dev explanation; later new-type explanations 15–25 words. One idea and at most one strategic implication per panel. No automatic teaching for setup roads, routine building/trading, obvious controls, awards or standard turn transitions. A player's first game need not encounter every topic.

On-demand coverage: setup and production; roads and settlement distance/connection; city production/score benefit; player versus Bank/Port trading; discard/robber details; each Dev effect and timing; Bank supply marks; scoring/hidden VP; awards and development-deck composition. Build Costs remains the central costs/VP/awards/deck reference, with build advice such as productive city upgrades and purposeful road expansion in relevant info boxes. Do not create a second costs sheet or a standalone strategy section.

Info-box budget: 40–90 words for a topic, shorter where sufficient; optional disclosure for uncommon award/timing exceptions rather than one long initial explanation. Use the same topic content for reopening an automatic tip, with extra detail disclosed as needed. All help remains available with tips off.

Cadence proposed: per learner/device rather than per game; never on opponents' turns or during animations; no back-to-back tutorial queue; preserve the current action after dismissal. If a prior explanation already taught a topic, avoid an immediate duplicate. These are proposal constraints, not implemented guarantees. Timing/copy still require owner review and native layout proof before integration.

Documentation-only validation: official CATAN rules reread; no product code or runtime tests changed. ui-flows/DESIGN intentionally await approval. Prior historical/reference text retained under supersession; no ticket closure or implementation claim.

## December 9 — Full Copy Draft Before Implementation

Owner authorizes implementing the direction but explicitly requests all copy first. This remains the copy-review checkpoint; no production edits yet. Proposed wording below uses plain, conversational language. Reopen the same topic wording through info rather than maintain separate conflicting versions. Additional details are optional disclosures in that box. Do not pad short topics to a word-count minimum.

Owner-approved direction also includes one gentle first-unseen-topic amber info cue per learner, suppressed for an already taught topic, with a static Reduce Motion equivalent. Keep help available with automatic tips off. Current task/action prominence depends on actionability: readable heading and adjacent info, strong available action button, quieter waiting state. Do not pulse task and help together. Exact visual proof and persistence semantics must be locked in an implementation plan after this copy checkpoint. Existing action wording remains unless a concrete issue emerges.

### Automatic overlays, also reopenable through info

**Your first settlement**
The dots under each number show how likely it is to roll. Each dot represents one of the 36 possible dice outcomes, so more dots mean a higher chance. If this is new to you, consider both the roll probability and the value of the resource when choosing where to settle.

**Your second settlement**
You get one starting resource from each resource tile touching this settlement. Look for resources your first settlement is missing, and think about what you'd like to build first.

**The Bank and Development Cards**
Tap the Bank to check resource and Dev supply. Each dot represents roughly a third of the starting cards. Tap the Dev deck to buy a card. You can find all build costs and Dev card types in Build Costs.

**Discarding on a seven**
If a seven rolls and you have more than seven resource cards, you discard half, rounded down.

**Moving the robber**
The robber stops its tile from producing. You can steal one random resource from a player with resource cards and a settlement or city beside its new tile.

**Development Cards**
You can play one action Dev Card per turn, before or after rolling. New action cards wait until your next turn. VP cards count immediately.

Show that introduction on the first purchase with the received card's effect in one panel. Later unseen types get only their effect. Do not repeat on play or previously seen purchases. Card name supplies the heading:
- Knight: Move the robber and steal one random resource from a neighboring player with resource cards. Playing a Knight doesn't make anyone discard.
- Year of Plenty: Take any two resources available in the Bank. They can be the same type.
- Monopoly: Pick a resource. Every other player gives you all their cards of that type.
- Road Building: Build up to two roads without paying resources. The usual placement rules still apply.
- Victory Point: VP cards count immediately and don't need to be played. They stay hidden until you reach the required victory points on your turn, then reveal automatically.

### Contextual info and optional detail copy

The owner selected the December 13 conversational pass for all 20 entries. Each bold topic below is the exact visible title. The first-settlement, second-settlement, Bank/Development introduction, discard and robber explanations remain reopenable with their existing titles. Setup is optional additional detail for settlement help. Use no em dashes in player-facing copy. Keep concrete strategy where it explains a useful choice, without appending generic advice to every topic.

**Setup**
Each player gets to place two settlements and two roads. Once everyone has placed their first settlement and road, the order reverses, so the last player gets to go twice in a row!

**Collecting resources**
Every time someone rolls the dice, you have a chance to collect resources, even if it isn’t your turn. If one of your numbers rolls, you get one resource per settlement and two per city. The robber prevents that tile from producing anything.

**Your first road**
Your first road has to connect to your first settlement. If you’re new to the game, consider where you’d like to place your next settlement before deciding which direction to go.

**Building roads**
You can build a road anywhere that connects to one of your existing roads, settlements or cities. Another player’s settlement or city will block you from continuing your road.

**Building settlements**
There needs to be at least one empty corner between any two settlements or cities, even if you own both! After setup, you’ll also need a road connecting to your new settlement.

**Building cities**
Upgrading a settlement to a city doubles the amount of resources you collect from that settlement. Cities are worth two victory points, so each upgrade gives you one additional point.

**Trading with players**
During your turn, you can trade with any combination of players. During another player’s turn, you can only trade with the person whose turn it is.

**Trading with the Bank**
By default, you can trade four of the same resource for any one resource. Building a settlement or city on a port gives you a better exchange rate. A 3:1 port applies to any resource, while a 2:1 port only applies to the resource shown.

**Development Cards**
You can buy as many Dev Cards as you can afford, but you can only play one action card per turn. You can play it before or after rolling, as long as you didn’t buy it that turn. VP cards are counted automatically. You can find all the different Dev Cards and their cost in Build Costs.

**Knight**
A Knight allows you to move the robber and steal one random resource from another player. Unlike rolling a seven, playing a Knight doesn’t cause anyone to discard. If the robber is blocking one of your resources, you can actually move it before you roll!

**Year of Plenty**
Year of Plenty allows you to take any two available resources from the Bank. You can choose the same resource twice if you’d like.

**Monopoly**
Monopoly allows you to choose one resource and collect every card of that resource from all other players. The amount remaining in the Bank doesn’t matter.

**Road Building**
Road Building allows you to build up to two roads for free. They don’t have to connect to each other, but they still have to follow the normal road placement rules.

**Stealing a resource**
You can steal from any player who has a settlement or city touching the robber’s new tile, provided they have at least one resource card. You get to choose the player, but the resource is random.

**Bank supply**
Tapping the Bank shows you approximately how many resource and Dev Cards are left. Each dot represents about a third of the original supply.

**Your score**
Your total score includes both your visible and hidden victory points. Other players can only see your visible points. VP cards don’t need to be played and will automatically reveal once you reach 10 victory points on your turn.

### Build Costs reference copy

Keep existing visual resource costs, not duplicate paragraphs. Reference labels/values: Road: 1 wood, 1 brick. Settlement: 1 wood, 1 brick, 1 sheep, 1 wheat. City: 3 ore, 2 wheat. Dev Card: 1 sheep, 1 wheat, 1 ore. Settlement: 1 point. City: 2 points total. Roads carry no direct VP award. Build advice lives in the info topics above.

**Longest Road**
The first player to build five continuous roads earns Longest Road and two additional victory points. To take Longest Road from another player, you’ll need to build a longer continuous road. Branches don’t count toward the same route, and another player’s settlement or city can break your road.

**Largest Army**
The first player to play three Knights earns Largest Army and two additional victory points. To take Largest Army from another player, you’ll need to play more Knights than they have. Knights you haven’t played yet don’t count.

**Development Cards**
There are 25 Dev Cards in a standard game. 14 Knights, 5 Victory Points, 2 Monopolies, 2 Year of Plenty and 2 Road Building.

**Award ties**
If two players tie for Longest Road or Largest Army, whoever already has the award gets to keep it, assuming they still qualify.

### Shared controls and accessibility wording

Owner naming rule: spell out Development Cards in headings; Dev remains the abbreviation in body copy and other non-heading references. This copy-only change does not approve the remaining info-box wording or change runtime UI.

Automatic overlay primary: Got it. Secondary: Turn off tips. Manual box close: Done. Optional disclosure: More details. Once-only delivery makes a separate Hide this tip checkbox unnecessary on these new surfaces; keep topic preferences in Settings. Do not silently alter existing preference behavior before implementation review.

Info accessibility label: Rules and tips for [topic]. Unseen-topic accessibility value: New tip available. Visual glow itself needs no extra text or badge. Existing contextual action headings (Place Your First Settlement, Choose Any Two Resources, etc.) stay concise; importance is conveyed by hierarchy, not extra instructional sentences. No new copy for obvious controls or highlights. Show actual unavailability/error reasons as normal required feedback, not optional help.

Copy is proposed, not applied. Local UI-flow/reference/card sources checked; official CATAN FAQ consulted for timing, Knight/discard and award tie details. No app tests or screenshots needed for this text-only checkpoint. Product/DESIGN owners intentionally await wording/layout approval.

Owner's first-copy revisions: explain settlement dots using the 36 equally likely dice outcomes and resource value; explicitly locate costs in Build Costs; shorten discard copy without the Dev-card exclusion; remove generic robber strategy and avoid tacked-on advice/qualifiers; state that VP cards need no play and automatically reveal at the winning threshold. Winning remains on the player's own turn per the existing app contract. The longer first-settlement copy is intentional owner direction, superseding the suggested word budget. These edits apply to the first-time copy only; info boxes remain untouched for the owner's next pass. No runtime implementation in this copy checkpoint.

Subsequent info-box revision requested by owner: topic names are visible titles with no drafting suffixes or em dashes. Full Development Cards wording remains in headings and Dev in body text. Revised contextual copy applies the prior automatic-copy decisions, removes generic appended advice, keeps concrete rule-linked help, and restores each Dev effect within its self-contained info box. Owner will review these revised boxes next. No app changes or new visual proof claimed.

December 13. The latest conversational wording above supersedes the earlier drafts. The owner requested native examples. [Setup help preview](contextual-help-setup-preview.md) owns that visual checkpoint. The separate automatic tips retain their earlier wording. Production UI and design docs await visual approval.
