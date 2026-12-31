# Playable UX consistency audit

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: Inspect beta-1.2 at 85db395 across screen families. Audit only, no product changes or release acceptance.

## Locked proof
Map production routing and controls to DESIGN and UI flows. Run canonical iPhone and iPad visual catalogs, stop each on first failure, diagnose without blind retries. Independently sample seven, trading recipients/bank/incoming, dev-live and mixed purchases at accessibility-medium (mixed only). Use retained captures with provenance and source checks for gaps, including utilities, help, recovery, variants and results. Inspect composition, labels, legibility, targets, action continuity and dismissal. Distinguish fresh, historical, source-only and unverified evidence. No physical, delivery, exhaustive permutation or motion claims. Fresh constraint and UX review, doc freshness, standard gate and simulator cleanup.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| UX-001 | mechanical | UI flows | Map reachable families and coverage gaps | Source and route inventory | report:inventory | pass | Include nested screens |
| UX-002 | observable | QA | Record actual capture outcomes and limitations | Manifests, activities and attachments | report:runs | pass | Separate test drift |
| UX-003 | judgment | DESIGN | Prioritize actionable inconsistencies | Compare screens and implementation | report:findings | pass | Audit only |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:review |
| product-ux | yes | pass | report:review |
<!-- fresh-review:end -->

## Living record
Inventory started. Related prior proof in [verification sprint](beta-1.2-verification-sprint.md) and [footer](table-costs-pickup.md).
Simulator discovery was denied inside sandbox before any XCTest or build. Use approved host access for the first actual catalog.

## Findings

**Blocker — two legal pre-roll choices strand the player.** On iPhone 17, open Dev Cards before rolling. Select Monopoly or Year of Plenty. Both leave only a dimmed table and Bank display. There is no resource picker, Play, Cancel or Roll. The state remains at revision 8, needsRoll, hash ceaa707f… in both tests. Prioritize this before the visual polish. GameShellView.swift:385–387 exempts Knight and Road Building from the pre-roll layer. The resource modes instead suppress the chooser at 1377 while the start-turn guard at 969 hides the picker at 1083. The veil at 1172 remains. Make the resource chooser own the screen in both timing windows. Verify cancel restores pre-roll choices without a change and successful play consumes one card and returns to Roll. Preserve the original rule timing.

**Triage order.** Resolve the blocked turn first. Next address confirmation and missed results (1, 2, 7), then information visibility (4, 8, 9, 11) and visual consistency (3, 5, 6, 10).

1. **High — setup loses its confirmation cue.** Select a glowing corner, then try the first connected road. The board marks the target but the title still asks for placement. The second tap commits. Compare ordinary Road, which changes to “Tap Again to Build”. GameShellView.swift:614–624, 1840–1861 and 2663–2687 send the draft hint to BoardContainerView, which suppresses setup hints. The first-pair guidance reaches placeholder copy only. GameHelpTopic covers both first pieces and the second settlement, leaving the second road to GamePhysicalSetupTopBarView and its always-on road instruction. This reverses the intended teaching cadence. Drive one setup heading from selection, keep help adjacent, and show first-pair guidance only before selection. Verify both pairs, changing the target and a tips-off first game, with no publication before confirmation.
2. **Medium — the Dev purchase prompt asks for an extra tap.** With a legal purchase, tap the public pile once. “Double-tap to buy” appears, but one further tap within two seconds already buys the card. See GameShellView.swift:565, handlePublicDevDeckPurchase and GameDevCardDraw.swift:13–19. Prefer “Tap Again to Buy” while armed. Keep the existing two-tap policy. Check timeout, blocked purchases and unchanged revision after one tap.
3. **Medium — help replaces the gameplay heading style.** Compare Choose a Piece with Place a Road, Tap Again to Build, Upgrade to a City, Move the Robber and victim selection. The shared 22 × 2 amber line disappears where GameHelpHeader replaces GamePhysicalTurnPromptView. The replacement also has no End Turn slot. Preserve the common prompt and add help alongside it, forwarding End Turn only where eligible. Keep setup and active discard outside the amber treatment. See GameShellView.swift:625–641, GameContextualHelp.swift:193 and GamePhysicalTurnTopBarView.swift:141. Retained ownership captures show both road prompts. Check short widths and larger text for the victim heading.
4. **Medium — trade replaces accessible hand counts with position copy.** The persistent trade hand ignores its children and reports “Shown in the normal turn position” (GameShellView.swift:1359–1366). Compare the individual owned counts in GamePhysicalTurnActionSpreadView.swift:44–53. Give controls separately expose availability, so this is most relevant when comparing a recipient review, incoming offer or bank trade. Give the read-only hand a local count summary, with no public inventory disclosure. Verify focus on device before claiming a spoken result.
5. **Low — inconsistent labels and counts.** Player details show “1 dev cards held” in the retained standings capture. GamePlayerDetailsView.swift:51–57 and 79–82 always pluralize resources, cards, wins and games, including the accessibility value. Use count-aware strings. Align “End turn” in GamePhysicalTurnTopBarView.swift:68 with “End Turn” in GameTurnEndConfirmationView.swift:21. Test zero, one and multiple items.
6. **Low — missing stable identifiers.** The icon-only Settings buttons in GameHelpHeader, GamePhysicalSetupTopBarView and GamePhysicalTurnTopBarView have a name but only their parents have explicit identifiers. Assign a stable identifier to the control across phases and exercise it through the existing UI tests. This is a DESIGN contract gap, not proof that the button is unreachable.

7. **High — Skip Animations also skips the dice acknowledgment.** UI flows line 131 requires deliberate continuation. GamePhysicalDiceRollOverlayView.swift:56–76 settles the result for both motion preferences, but GameShellView.swift:1997–2014 clears it after successful publication when Skip Animations is on. A player can miss the result, particularly on a seven. Keep a settled result until the same explicit tap as Reduce Motion. Test both preferences separately and together, checking exactly one roll. Source finding, no claim about frame duration.
8. **Medium — results confuse cards played with cards owned.** For a player who bought and held only an unplayed card, the accessibility label says “You had no development cards this game”. GameEndScreenModelBuilder.swift:78–112 counts plays and revealed VP only. GameEndDevelopmentCardSpreadView.swift:10–16,71–76 labels these as ownership. Name the section “Played or revealed” and use the same scope for empty and spoken copy. Test a held-only card without revealing it.
9. **Medium — lobby warning is easy to miss.** On iPhone 17 Large, join and ready screenshots show only the start of the newer-update warning below Settings, while Join Game or Start Game is fully visible. LobbyTabletopView.swift:82–124 places the warning after both controls in a scroll view. The message can be scrolled into view. Put the warning immediately above the affected action and verify at short heights. The fixture sequence may account for the stale state. These images do not establish that a stale action could succeed.

10. **Low — discard copy omits the explicit target.** UI flows line 234 calls for “Choose exactly [N] cards”. GameShellView.swift:985 selects GameDiscardSelectionView, which shows a fraction and “selected” and places the exact requirement in the disabled confirmation hint. Keep the live fraction and state the target visibly before the first pick. The count gate itself is present.

11. **Medium — Dev inspection shrinks unrelated header controls at larger text.** In the fresh accessibility-medium sequence compare 03 Choose a Piece with 04 Need 1 Sheep and 05 Choose a Dev Card. The End turn text and red background get smaller. GameShellView.swift:578 caps the entire bar at Large when focusPrompt is non-nil. Limit any fitting treatment to the center content and keep the action stable. Compare label size, button frame and spacing across all three states.

## Inventory

The scope is player-visible screen families and their meaningfully different states. DEBUG selectors, retired alternatives and arbitrary combinations of score, hand, names and board positions are excluded. Retained captures below are historical comparisons only. The screen names are searchable in the UI-test attachments. Source references use 85db395.

| Family | States and comparison | Evidence beyond fresh runs |
| --- | --- | --- |
| Entry and lobby | Open Game vs Open Lobby, invite, join, waiting, ready, name edit, Base and 5896, beginner opt-in | LobbyTabletopView, LobbyScreenModelBuilder, drawer relaunch, ready lobby and beginner captures. Transcript presentation and edition variants need host checks. |
| Setup | Both pairs, active vs waiting, order, selected corner and road, first turn | SetupInteractionResolver, GameSetupPlacementModel, BoardContainerView, first settlement and road lessons. See 1. |
| Turn start | Catch-up, missing history, no gains, lesson, Roll alone or with Dev, Inspect Board and return, dice and continue | GamePreRollInspectionView and GamePhysicalStartTurnView, compact roll, settled dice, returned chooser and recap captures. Compact Roll and expanded choice intentionally differ. |
| Ordinary turn | Production, supply hidden and revealed, three and four seats, duplicate names, long names, ownership symbols, end confirmation and passive waiting | GameShellView, GameCornerPlayerTabsView, GamePhysicalNotPrimaryPlayerContext and ownership comparisons. Public supply stays qualitative. |
| Build and reference | Enabled pieces only, selected road, settlement, city, cancel, blocked costs, awards, deck and help | Mixed purchase captures 01–05 from 20261231T050550Z-iphone, ownership, expanded awards and deck. The board stayed fixed. Dice were visible in idle states and replaced by action prompts during selection. See 3. |
| Trade | Chooser, Give/Get, recipients, edit, sent, pending, incoming single and multiple, counter, maritime paging | GamePhysicalTradeSurfaceView, GameTradeOverlayView, prompt resolver, retained composer, recipient, incoming, counter and bank captures. See 4. |
| Seven | Discard, waiting, move, victim, steal fan and reveal, costs access | GameDiscardComposerView, GameStealCardView, seven and steal captures. Compare Knight. |
| Dev Cards | Public draw, blocked, ready, new, spent, passive VP, Knight, Monopoly, Year of Plenty, Road Building and Undo | GameOwnedDevCardsView, GameDevCardPanelModelBuilder and header resolver, mixed purchase and effect captures. Earlier Done and Buy panels are superseded. See 2. |
| Utilities | Settings, Rules, tips, Help, recovery, reliability, privacy, player details, score, record, game actions | AppSettingsView, UtilityHelpView, GamePlayerDetailsView, settings, recovery, score and played-card captures. External links and actual resend excluded. See 5–6. |
| Lifecycle and results | Draw offer and vote, resign, host end, own and opponent wins, draw, ended game, New game | GameTurnGameInfoView, GameEndTopTableauView, GameEndResultRailView, retained confirmations and outcomes. Older opponent victory clipped “Your cards” to “You…”. Current horizontal fixed sizing needs a new long-winner and single-card check before treating this as current. |

### Evidence amendment
Fresh UX review identified a pre-roll contract gap. UI flows require all playable Dev Cards before or after rolling. GameShellView.swift:385–387, 969–972, 1083–1105, 1172 and 1377 exclude the resource picker during pre-roll while hiding the chooser. Add isolated test-only probes of both resource cards using the existing expanded pre-roll control. Capture before/after and record picker, Play, Cancel and Roll availability, unchanged action evidence and no publication. No application edits. Run separately from the main checkout due to concurrent feature work.

### Runs
At 05:18 UTC the iPad (051246) and integration (051407) launches stalled before manifest creation on simctl terminate MobileSMS. Concurrent local work also booted other devices. Host load exceeded 480. No XCTest, hierarchy or screenshot existed for either lane. Stopped these two infrastructure attempts and switched to serial runs on a pinned checkout with target-only reset. iPhone 17 051146 began from the audited sources before concurrent edits. Retain first-lane failures and use focused runs for independent journeys.

051146 iPhone Large matched 93eaf32f. Lobby lifecycle passed three states. Lobby polish stopped at MessagesExtensionDesignSliceUITests.swift:1821. Failure bundle, hierarchy, screenshot and log show a stale selector. Player Record opened, with uls.playerRecord instead of uls.games.library. GamesLibraryView.swift:37 confirms this. Both default catalogs include this outdated assertion. Use the actual identifier for the isolated iPad audit. Do not infer remaining default routes passed. For the phone use separate targeted journeys after this stop.


052122 iPhone 17 Large, installed and built hashes matched ababf6af. Two temporary XCUITest probes used the clean expanded pre-roll fixture and separate cold launches. Both selected a hittable card and compared canonical action evidence before and after. After five seconds both lacked uls.physicalProps.devResourceSpread, devResourceCancel, devResourceConfirm and uls.startTurn.roll. Screenshots and unchanged action data corroborate the blocker. A passing probe here means the observation succeeded. The UX failed. No app source was edited.

052722 focused attempt 2 stalled again in simulator preflight, first at optional Messages termination, then required launch. Stopped the hung command and shut down the target after eight minutes. Exit 149, no manifest or XCTest. Stop this combined lane after two infrastructure failures. Retained comparisons for trade, seven and owned inspection are not fresh passes. Primary pre-roll diagnostic evidence is independent.


053534 iPhone 17 accessibility-medium passed with ababf6af and verified device category. Inspected all five images. Hand, dice, costs, legal choices and blocked purchase remain distinguishable. End turn shrinks under the inspection cap. The parallel 6860535 discovery change touches Bank/Dev lesson triggers and supply copy, not the resource-picker guard. This report makes no fresh runtime claim for that change.

053959 iPhone setup failed the mounted board ratio assertion before road and handoff. The xcresult, hierarchy and simulator still show a 362.7 × 486.7 pt board host (ratio 0.7452 vs required 0.8269). GameShellView.swift:145–149,718,748 adds 48 pt for corner seats and offsets the surrounding layout. Excluding those 48 pt gives 0.827. This accounts for the mismatch but does not waive the failed contract or demonstrate distorted hexes. Verify the island fit and outer ocean bounds separately before changing either. The unselected first settlement still has the title and info icon but no first-pair guidance. Missing selected-target confirmation is a source finding.

054301 iPad Air 11-inch M4 at Large, matching 780825fe. Invite, join and ready passed. Lobby, Player Record return, Settings, Rules and expanded costs passed after changing the stale Player Record selector only in the temporary test checkout. Inspected all eight attachments. Turn capture stopped at the retired uls.physicalProps.hand control. The failure still and hierarchy show the mounted table, uls.preview.tableHand and all five resource cards. The test assumes a toggled Hand. Replace that journey with assertions for persistent cards before relying on it. The tablet end screen did not run. Similar retired selectors occur in phone waiting and incoming-trade journeys.

## Review and limits
Independent product UX review checked the source, superseded controls and captures and identified the blocker, dice policy, discard and card-history issues. Independent constraint review passed the inventory, findings and core run evidence. It requested explicit separation of accessibility strings from actual speech, and of prompts from idle dice. Setup and tablet outcomes were inspected separately. Verification rows assess the accuracy of this audit only. No universal consistency or release sign-off. Gaps include fresh end-to-end trading and forced phases, lifecycle, results, device VoiceOver, physical host behavior, movement, multiplayer and real delivery.

Only this audit record changes. The design, product, architecture, decisions and QA owners retain their current requirements. No product code, test suite or historical docs changed in this slice.

The standard completion gate passed on the pinned checkout after linking the existing historical output directory required by harness-audit. Doc freshness and diff checks passed. Original phone accessibility-medium setting restored, all three audit simulators verified shut down and Simulator absent. The gate validates the audit record and extension build. It does not override the UI failures above.
