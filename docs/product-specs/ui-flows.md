# UI Flows

This document owns the player-facing behavior and journey structure for the current product. It describes what the UI must make possible and understandable. Core owns game rules and legality, [Architecture](../../ARCHITECTURE.md) owns runtime boundaries, [Decisions](../decisions.md) owns locked calls, and [Design](../../DESIGN.md) owns visual language.

## How to Read This Contract

Not every sentence has the same weight:

- **Invariant** — release-blocking behavior or trust boundary. Do not violate it silently.
- **Required flow** — the player journey and available actions the current product must support.
- **Presentation direction** — the approved way that flow is currently expressed. It may change only through explicit design approval.
- **Known gap** — the current implementation or proof does not meet the contract. Gaps are listed together near the end.

When code and this document disagree, code/tests establish what the app currently does, but they do not automatically redefine intended product behavior. Surface the conflict and resolve it explicitly.

## End-to-End Journey

| Stage | Player sees | Primary action | Publishes canonical state? |
| --- | --- | --- | --- |
| New game | First-invite surface | Send Invite | Yes |
| Open lobby | Current roster and open seats | Join, rename, or Start Game | Yes |
| Setup | Live numberless board and placement order | Place two settlement-road pairs | Yes, after each confirmed placement |
| Start of turn | Mounted table beneath a focused roll choice | Play an eligible Dev Card or Roll | Yes |
| Action turn | Current board, hand, legal actions, and public table state | Build, trade, buy/play Dev Cards, or End Turn | Yes |
| Seven flow | Blocking discard/robber sequence | Discard, move robber, then choose a victim if required | Yes, one authoritative step at a time |
| Waiting | Current public table and reason for waiting | Inspect, draft a Nudge, or answer a targeted trade/discard prompt | Only when the local player owns the required action |
| Game over | Final board, winner, score summary, and recap | Inspect result | No further gameplay state |
| Reopen | Latest recoverable state for the selected game | Continue from the latest known revision | No, until a new action is taken |

## Cross-Flow Invariants

These are the most important UI requirements:

1. **Core owns rules and legality.** Presentation renders query/engine outputs; it does not invent a second rules engine.
2. **Canonical state remains visible.** The UI must not obscure whose turn it is, what is pending, the next legal action, or the committed result.
3. **The board stays mounted.** Opening Hand, Build, Trade, Dev Cards, End confirmation, Game Information, or another action surface must not resize, remount, or shift the live board.
4. **Private information stays private.** Local hands and owned Dev Cards never leak through public game information, transcript copy, accessibility, or preview art.
5. **One interaction owner at a time.** An overlay or forced flow owns its controls and cannot depend on obscured controls underneath it.
6. **Publishing is deliberate and authoritative.** Local drafts are not canonical state. A confirmed action publishes one validated state transition through the current game session.
7. **Unavailable actions do not masquerade as available.** They are absent or inert, hitless, and accessibility-hidden without moving stable neighboring controls.
8. **Messages remains the host.** After publication, the transcript bubble identifies the next action and the result; richer inspection and actions live in the expanded extension.
9. **Accessibility is behavioral.** Interactive targets are at least 44 by 44 points, icon controls have stable labels, important state is not color-only, and authored motion honors Reduce Motion and the local Skip Animations preference.
10. **Host resizing preserves continuity.** Normal Messages resizing keeps the canonical Physical Props shell live and interactive. The board may manage its own rendered continuity, but the shell must never replace the current header, rails, or action surface with a parallel snapshot composition.

## Lobby and Game Start

### Required Flow

| Moment | UI requirement | Result |
| --- | --- | --- |
| Before first invite | One obvious Send Invite action, preferred-name field and Settings | Sends the initial lobby `STATE`, then dismisses to Messages |
| Guest opens invite | Current roster, open seats, name field, and Join | Join publishes immediately; no second manual send step |
| Joined player reopens | Canonical roster and editable local display name | Rename publishes an updated lobby `STATE` |
| Host reopens lobby | Canonical roster and Start Game at 3–4 players when no observed join is unresolved | Reconciliation publishes first when needed; Start locks the visible roster and publishes setup |
| Host views its just-sent message locally | Informational waiting state | Does not become a second start authority |

Additional requirements:

- Preferred lobby name is device-local prefill convenience. The submitted display name becomes table-local canonical metadata.
- Selecting Unlucky Sevens from the Messages app drawer always starts with one compact fresh-launch entrance: the masked-seven robber lands on the top edge of a raised **Open Lobby** button, the Skip control settles the animation without navigating, and Open Lobby reveals the fresh invitation lobby while requesting expansion. Reduce Motion and the persisted Skip Animations preference start at the settled state. Gameplay resumes only when the player taps that game’s transcript bubble; local ledger records never auto-open or publish on drawer entry.
- Selecting a game bubble requests the expanded extension on both iPhone and iPad. If Apple keeps the iPad entry in transcript presentation, the app shows a compact game summary with **Open Game** instead of compressing the tabletop; that explicit action requests the normal game surface. While the bubble-bound game remains open, a newer valid message for the same game refreshes the visible canonical state; stale/equal state cannot roll it back, and other-game updates are recorded without hijacking the current game.
- If no custom name exists, deterministic per-game aliases are used.
- Reopening a real lobby bubble shows the normal roster/start surface even when only the host has joined.
- New games default to the seeded balanced board strategy that avoids adjacent `6` and `8` tokens.
- Every lobby state has a centered Settings button below its primary action or waiting message. A compact chart control opens the read-only Player Record without crowding the lobby identity bar.
- The canonical publication chain is one invite `STATE`, joined/renamed lobby `STATE` updates, any required host-published reconciliation `STATE`, then one host-published start `STATE`.
- Concurrent sibling joins are retained as validated local evidence until the original inviter publishes one canonical union. Evidence does not appear in the roster or feed Start directly.
- Existing canonical players retain their seats. Remaining seats through the four-player limit use deterministic descending claim-state-hash priority; an excluded guest sees `Lobby Full` and cannot join that lobby again.
- Start requires exactly 3–4 canonical players. It wins over joins the host had not observed when setup was published; setup never rolls back into the lobby.

### Presentation Direction

The lobby uses a centered warm two-line Unlucky Sevens title above the native numberless island and blue ocean. Four matching off-white stations show the actual roster and plus-only open seats; the local name station opens native editing, using the existing draft/save behavior. Invite, Join, Ready and waiting states share this composition. When the lobby has a warning, show it immediately above the affected action so players see it before tapping. Settings sits below the primary action. Player Record at upper left mirrors the Rules info button at upper right. Rules returns directly to the lobby without changing the edition. Full or waiting states show their actual state rather than an enabled placeholder action. Short available hosts scroll without stretching the square table. The decorative robber stays along the straight upper edge, reversing before the corners. After two small hops on the wood it lands on the top name on two passes and jumps over it on the third. The jump follows the measured tag size and always clears an empty plus. Motion pauses for motion preferences or covered/inactive/disappeared presentation.

## Initial Setup

### Required Flow

1. The active player places a settlement.
2. The same player places a connected road.
3. Core shuffles the first placement round once using the new game's seed. The second round goes in reverse, so the last player places twice in a row. Each update carries the setup order. The host, lobby roster and seat colors stay fixed.
4. The second completed placement grants starting resources from adjacent non-desert tiles.
5. The UI advances into the first turn only after Core changes the authoritative phase to `.turn`. The first remaining player in the setup order rolls first. Ordinary turns then follow the existing circular seating order.

Placement is selection-first:

- First tap selects a legal node or edge.
- Tapping a different legal target changes the selection.
- Tapping the selected target again confirms and publishes.
- The UI never predicts legality or the setup-to-turn handoff.

### Presentation Direction

- Setup uses the same full-size live board as normal play, with number tokens withheld from transcript preview art.
- A three-slot placement rail shows the current placement plus the next two.
- The lower rail exposes exactly one settlement and one road for the active placement pair.
- Placement order, active player, legal targets, and “tap again” confirmation remain legible.
- Glowing legal targets remain visible for both placement pairs. The first pair alone adds `Choose a glowing corner.` for the settlement and `Choose a glowing road beside your settlement.` for the connected road; the second pair relies on the learned visual language.

## Turn Lifecycle

### Required Flow

| Phase | Player choice | UI responsibility |
| --- | --- | --- |
| Start of turn | Play an eligible non-VP Dev Card or Roll | Show only currently legal pre-roll choices |
| Dice settled | Continue from the authoritative result | Do not generate or alter the Core-owned roll |
| Production | Inspect payouts and changed state | Keep the board and public state readable |
| Seven | Complete the blocking discard/robber flow | Do not expose ordinary optional actions |
| Action phase | Hand, Build, Trade, Buy/Play Dev Card, Game Information, or End | Show only executable actions and preserve local drafts only while their route stays open |
| End confirmation | Keep Playing or End Turn | Publish the handoff only after confirmation |
| Waiting | Inspect current table and wait reason or prepare a Nudge | Do not show active-player actions |

Turn rules relevant to presentation:

- Eligible non-VP Dev Cards may be played before or after rolling, subject to Core timing.
- A non-VP card bought this turn is not playable this turn.
- Victory Point cards remain private and are revealed only when Core allows an immediate win.
- Rolling is deliberate and never automatic.
- Reaching the win threshold ends the game immediately.

### Start-of-Turn Presentation

- The normal pre-roll state keeps the mounted Physical Props table beneath a focused full-host choice layer.
- If both are legal, the layer shows owned executable Dev Cards and Roll. Otherwise it shows Roll alone.
- Inspect Board temporarily removes the choice layer without rolling, playing, buying, or publishing anything. The exposed Settings gear lets players read Rules during inspection. During inspection, Settings omits Game Information to preserve the Dev chooser. Back to Roll restores the same choices and any open Dev chooser. Compact Messages expands for inspection and stays expanded on return.
- Inspect Board and Back to Roll are accessible controls. Inspection removes the pre-roll accessibility hiding from the mounted board and does not commit board targets; game/revision or shell resets clear inspection.
- Closing the Dev chooser returns without consuming a card.
- Completing a pre-roll Dev action returns to Roll alone.
- In compact Messages, tapping Roll Dice requests expansion. Roll only after Messages expands with the same current game state. A declined transition leaves the turn unplayed and the control available to retry.
- Tap moving dice to show the authoritative result immediately. Tap the settled bowl to dismiss it, with no time limit between taps. Natural completion, Reduce Motion and Skip Animations all leave the same result visible until dismissal. Only accessibility hints describe the taps.

### Normal Post-Roll Presentation

The normal active-player screen has five stable zones:

1. top status and utilities;
2. public Bank and Dev Cards rail;
3. live board;
4. reserved action well;
5. persistent local hand and a Build, Trade, Build Costs row; End Turn sits in the header when legal.

Behavioral requirements:

- The top area exposes Settings, current turn/roll state, and eligible End Turn. Settings → Game Information opens the roster without remounting the board. The shortcut is unavailable in the lobby, during pre-roll board inspection and after the game ends. Player tabs continue to open individual details directly. Game Information keeps the roster visible, links to the read-only Player Record, and owns a progressive-disclosure menu for lifecycle actions on the currently bubble-bound game.
- Bank reveal shows qualitative three-segment supply levels only. Exact public counts remain concealed visually and through accessibility.
- Public Dev Cards and privately owned Dev Cards remain distinct.
- The public Dev pile is the sole Buy Dev affordance; Buy Dev does not appear under Build.
- The persistent hand shows local resource counts and owned Dev Cards. Build opens a chooser over the board. While choosing a piece the hand stays visible for comparing resources against costs, with Dev Card actions disabled. Cancel Build dismisses the chooser or placement without publishing.
- Build shows the local player’s remaining roads, settlements and cities, including unavailable pieces. Only legal builds are tappable. Each committed build consumes its piece, and a city upgrade also returns a settlement. Selecting or canceling a target leaves the counts unchanged. Build Costs is a separate read-only reference with all canonical costs, VP benefits, awards and original Dev-deck totals, including during discard/robber phases.
- During ordinary post-roll planning, Build Costs shows a short note when Core identifies stock or placement as the blocker. Each blocked purchase exposes the local Core reason to accessibility, including resource shortages. Manual help returns to its originating info button if that topic is still active. The reference and contextual help support accessibility escape without a game action.
- Trade is enabled only when a player/maritime route can begin or a live offer can be inspected; the stable action row otherwise keeps it disabled.
- End Turn appears only when ending is legal and opens Keep Playing / End Turn confirmation. On the local post-roll table, highlight it immediately when no build, trade, Dev Card purchase or play remains, or after 60 seconds with the table open. Opening a panel or entering an action pauses the cue and returning starts a fresh interval. The cue never publishes, ends a turn, or contacts another player.
- Selecting the current route closes it and clears its local draft or board selection.
- Selecting another route replaces the current action surface and clears incompatible local state.
- Bank reveal is independent and does not replace the selected action.

## Upper Amber Instruction

The upper instruction is a short action heading centered in the header, with a small amber line beneath it. Settings stays at the leading edge; the trailing edge holds End Turn when eligible or preserves balancing space. It is a shared presentation surface, not general status text.

### Contract

- It appears only when the mounted Physical Props screen is asking for one immediate choice or displaying the status of one live trade.
- It replaces the passive turn/dice content in that center slot; the two utility buttons remain mounted.
- Exactly one upper instruction may appear at a time.
- Copy is concise, forward-looking Title Case with no terminal punctuation.
- The amber line means “this is the current interaction,” not merely emphasis or decoration.
- The instruction is derived from the active presentation route, Core-owned phase, and local draft state. Individual components must not invent competing headings.
- The visible text is also the center slot’s accessibility label. The line is decorative and accessibility-hidden.
- Exact typography, spacing, and keyline dimensions belong to the shared component and [Design](../../DESIGN.md), not to each flow.

City upgrades accept either two separated taps on the same legal settlement or one rapid double tap. A rapid double tap confirms once; a single tap only selects the settlement for confirmation. Core still owns upgrade eligibility.

### Canonical Heading Map

| Interaction state | Upper instruction |
| --- | --- |
| Build chooser | `Choose a Piece` |
| Road placement | `Place a Road` |
| Selected road or settlement target | `Tap Again to Build` |
| Settlement placement | `Place a Settlement` |
| City placement | `Upgrade to a City` |
| Selected city target | `Tap Again to Upgrade` |
| Trade chooser | `Choose How to Trade` |
| Player-trade draft | `Make an Offer` |
| Maritime trade | `Trade with Bank or Port` |
| Sent live offer | `Waiting for Replies` |
| Targeted incoming offer | `Review the Offer` |
| Passive wait for required discards | `Waiting for Other Players` |
| Dev Card chooser | `Choose a Dev Card` |
| Knight robber destination | `Move the Robber` |
| Knight victim selection | `Select a Settlement Beside the Robber` |
| Monopoly resource selection | `Monopolize a Resource` |
| Year of Plenty before a selection | `Choose Any Two Resources` |
| Year of Plenty after one selection | `Choose One More` |
| Road Building first placement | `Place the First Road` |
| Road Building second placement | `Place the Second Road` |
| Road Building pair ready | `Review Both Roads` |

### Current Exclusions

The current UI does not use the upper amber instruction in these states:

- normal idle play, which shows current turn/dice status;
- start of turn, which uses the focused Roll / Dev Card choice layer;
- setup, which uses its setup-specific placement header;
- active seven discard, which uses its blocking hand-card composer; passive players waiting for required discards use the upper amber instruction;
- ordinary waiting, which uses player/turn status;
- Settings, Game Information, Bank reveal, and End confirmation.

This records current behavior, not yet an approved universal boundary. Ordinary robber movement and victim choice use the upper amber instruction; the active discard composer remains the forced-seven exception.

### Manual Nudge

On the waiting screen, Nudge prepares a plain text reminder in the current conversation, such as “🎲 Maya, it’s your turn to roll!” Messages lets the player edit, send or delete the draft. This does not republish a game, consume a turn or change the board. Settings recovery remains separate. A name in the draft does not create a native mention or guarantee an alert.

Use the public next action for another player's roll, ordinary play or next required discard. Hide the button during an open trade or vote and whenever the viewer is ineligible or the next player is unclear. A successful draft insertion starts a 15-minute local cooldown for that game, seat and action, including when the sender later deletes the text. A failed insertion leaves the action available. If Messages has not confirmed insertion after 10 seconds, ask the player to check the draft before retrying. Never retry automatically. Switching games or leaving the extension cancels the pending UI response. A late success still starts the cooldown without closing the new screen.

## Forced Seven, Discard, and Robber

### Required Flow

1. After a `7`, players holding more than seven cards discard half, rounded down.
2. Only the next pending discarder in locked roster order receives an enabled discard action.
3. Each discard publishes canonical state immediately.
4. Robber movement remains blocked until the discard queue is empty.

5. The current player moves the robber to a legal tile.
6. If eligible victims exist, the player selects a neighboring victim, then picks a face-down card to submit the random steal. Without an eligible victim, play continues without a steal.

After choosing an eligible victim for seven or Knight, a private dimmed card fan asks **Choose a card**. Tapping any back submits the same canonical steal; its position never selects a resource. The fan uses up to five representative backs, or one when the victim has one resource. Core owns the random outcome. Only an accepted local handoff reveals the resource, then the card moves toward the local hand. Sending disables repeat picks. A failure retains a retryable choice without revealing or spending anything. A changed canonical context discards stale choices; reopening/remote replay does not recreate the private receipt. No-victim actions retain their existing flow. Reduce Motion uses fades; Skip Animations and VoiceOver show an explicit Continue for the private receipt. Other players receive the existing public game update, never this face-up reveal.

### Presentation Direction

- Forced actions look blocking, not like optional tray actions.
- Discard uses the real hand-card language with attached selection counts and removal controls, shows progress toward the exact required count, and enables Confirm only at the required total. Opening/closing Build Costs preserves the unsent selection.
- Robber movement and victim choice form one continuous Physical Props board interaction. The fixed upper prompt advances from `Move the Robber` to `Select a Settlement Beside the Robber`; the mounted board, compact public rail, corner player tabs and persistent hand keep their positions, and no generic forced-flow card covers the table.
- Legal robber tiles and eligible victim settlements glow on the board. The player chooses whom to steal from by selecting that player's adjacent glowing settlement beside the robber; the selection continues through the existing Core-backed action path rather than a second presentation-owned rules path.
- The active discarder sees `Discard Cards` and `Choose exactly [N] cards`. Passive players see `Waiting for Other Players` without a subtitle or another player’s action controls.

## Trade

While waiting on a live offer, Review opens the pending trade from the footer beside Trade and Build Costs. The hand and scores stay visible.

Trade overlays dim the board and the persistent hand; give controls show the owned resource counts. Counter review shows the current Give/Get exchange and the fixed original sender without a selectable checkbox. Editing preserves that counter draft; closing abandons it.

### Offer Flow

1. The active player opens Trade.
2. The chooser offers Player Trade and Maritime / Bank Trade when legal.
3. Player Trade composes Give and Get quantities from one shared draft.
4. The sender chooses one or more eligible recipients.
5. Send Offer publishes the live canonical offer.
6. The active player sees the pending offer state until it resolves or is replaced.

Player Trade requirements:

- The full composer is self-contained and must not depend on controls underneath it.
- Give/Get cards, badges, and quantity controls mutate the same draft values.
- Recipient selection supports multiple players and exposes a non-color selected state.
- Switching away or closing discards the unsent local draft.
- Counter offers use the same composer but are addressed only to the original proposer.

### Response Flow

- A targeted recipient may Accept, Decline, or Counter.
- Each response publishes immediately from the responder’s device; there is no second “apply response” step.
- The first applied Accept resolves and closes the offer.
- The offer closes after every targeted player declines.
- Non-targeted players may inspect the public offer but cannot respond.
- Accept availability comes from the same Core-owned eligibility query used by execution. If either side can no longer fund the published exchange, Accept is disabled; guidance may identify the local responder's own shortage but must not expose another player's hand or resource counts.

### Maritime / Bank Flow

- The app shows one complete legal exchange at a time.
- Previous/next paging and `N of M` communicate the available options.
- Confirm Trade is required.
- Options use the player’s best legal ratio from bank and owned ports; players do not choose bank versus port as separate destinations.

## Game Information, History Boundary, and Game Over

### Required Flow

- Game Information exposes public player names, scores, public card counts, awards, current-player state, and the viewer’s confirmed production when available. Tapping a player opens a shared read-only detail sheet with avatar/name, shown score, resource/held-Dev totals, Longest Road/Largest Army titles only when held (no progress counts or extra award text), public played Dev counts and a win rate from decided games saved on this device. Only the actual local owner sees total VP with shown/hidden breakdown. Closing returns to the roster; the wooden-tab comparison uses the same sheet and returns directly to the table. Selection resolves against the current roster and current local actor.
- Game over preserves the final board, clearly identifies the winner, and shows a compact final score summary plus the last-turn recap when available. The local Dev Card summary covers only cards played or revealed. An empty summary says nothing about cards still held.
- Private hands and private Dev Card identities never enter these views.

### History Boundary

- The product does not expose a full player-facing audit or dispute-history view.
- Game Information keeps **Your gains** for the round and the current roll result when available. Only the viewer’s verified production is shown. Zero resources, robber suppression, bank shortage and incomplete history have distinct feedback. Seven follows discard and robber play without a production receipt.
- Canonical audit data may continue to support determinism, validation, and internal state interpretation without becoming a browsing surface.
- At the next local turn, automatically replay confirmed public actions since the viewer ended their last turn once. Dice land near the lower shore. Skip immediately restores the live board. Replay is available until rolling or playing a pre-roll Dev. Later lookup shows personal gains only. Reduce Motion and Skip Animations go straight to the readable summary. Missing history disables playback and never implies zero production.

The compact fresh-launch robber entrance replays on each fresh activation, subject to Skip Animations and Reduce Motion. A tap outside the Open Lobby control settles the entrance; Open Lobby immediately consumes the prepared token and opens the lobby even while motion is playing. It never consumes the first button tap solely to skip animation.

## Settings, Rules, and Tutorial Tips

### Settings and Rules

- Settings opens as a centered tabletop overlay over the exact lobby or game surface that invoked it.
- The overlay is one compact paper utility panel: grouping comes from spacing and dividers rather than nested light cards.
- Rules uses expandable text topics with visible scroll indicators; the objective remains visible above the topics.
- Quick strategy notes appear within relevant in-game help topics.
- Each fresh lobby starts in Base Edition. Tap the subtitle below the title to switch between Base and 5896 before inviting. The info button opens ordinary Rules for Base or shows the short desert bonus above the objective for 5896. The invite names the edition. After invitation the subtitle opens Rules and the edition stays fixed. Settings and Rules show the match selection. A robber landing with a bonus shows the public payout or bank shortage in the game and message summary. The private steal reveal excludes the mover’s bonus.
- Settings contains Skip animations, Color Blind Mode, Tutorial pop-ups with subordinate individual-tip choices, read-only edition, board and victory facts, Rules, Help and Privacy Policy. Its paper panel retains the invoking lobby/game beneath a restrained scrim. Help keeps Game not updating? and Reliability Report above the artwork credits. The two source links and CC BY 3.0 license open in the browser. Back navigation stays inside Settings.
- Color Blind Mode starts off. Settings remembers the choice on this device across games and launches. Turning it on adds matching symbols to player tabs and their roads, settlements and cities on the live board. Turning it off restores the original presentation. Neither action changes the game or shared Messages images.
- Color Blind Mode and iOS Differentiate Without Color each enable outlined legal targets and a checked selection. The iOS setting alone leaves owner symbols off. Matching player names use seat numbers during play. The live board describes public piece counts by player, including symbol names when enabled. Shared board and final messages include public ownership counts in the accessible description, independent of the sender’s settings.
- Rules remains inside the same utility context.
- Skip Animations is device-local and never enters canonical state, hashes, or transport.

### Contextual Tutorial Pop-ups and Tabletop Discoverability

Approved behavior (2026-10-27): [#55](https://github.com/kunal-sharda/UnluckySevens/issues/55), coordinated with costs in #13 and Dev guidance in #14.

- On the first expanded lobby, undecided local profiles choose **Show tips** or **No thanks**. The presence of a saved master switch records the decision, including an explicit off choice. Reopening does not repeat the prompt. Compact/transcript/game routes and an open utility do not present or consume it. Until a choice is made, automatic teaching is off. Changing the master switch preserves topic selections, learned Dev-card types and unrelated settings. Rules, manual ⓘ help and required game guidance remain accessible with tips off.
- The opt-in’s adjacent info control expands the example joke and gives the mascot glasses for that presentation. During play, ⓘ opens help even with automatic tips off. Find it beside setup and placement prompts, the dice after a roll, discard and robber prompts, the active trade panel, your own score and Starting deck. Tapping Bank switches the dice help to supply. **Done** returns to the same board, selection, quote or draft. An incoming state change dismisses stale help.
- Build Costs opens a read-only reference independent of Tutorial Tips. From the turn footer it expands from the scroll icon and returns there on dismissal. Road, Settlement, City and Dev Card rows show canonical costs and VP effects. A city replaces a settlement. Use Build to place pieces and the Dev pile to buy cards.
- Expanding **Awards & development cards** scrolls to that heading within the reference. Longest Road and Largest Army each show their requirements and 2 VP. A shared rule explains how to take either award and who keeps it on a tie. Starting deck lists original totals by type. Its ⓘ opens action timing and the five effects on request. No award popup interrupts the reference. Closing it preserves the board and current action.
- With tips enabled, the first full recap with verified gains from someone else’s roll opens **Your gains** after playback and includes **Collecting resources**. Static recaps include it directly. **Back to the table** closes both. Skip, missing history, zero production, replay and manual gains lookup leave the lesson unread. Opening production help beside **Your turn** or seeing the lesson in the recap suppresses future automatic explanations across games on this device. Manual help stays available.
- **Got it** dismisses standard tutorial pop-ups. **Turn off tips** pauses it globally without losing individual choices. Settings owns **Tutorial pop-ups** and **Choose which tips appear**. Re-enabling a disabled topic resets its lesson, while **Enable all tips** resets the local lessons, cues and Dev intro. The read-only Build Costs reference has no tip switch.
- Automatic pop-ups appear once per local profile for the first and second settlement, Bank and Development Cards, required discard and moving the robber after a seven. They wait for an actionable local state outside utilities, dice, steals, trades, pending sends and other panels. Reading a lesson manually suppresses its automatic introduction. The shared Bank and Development Cards introduction also retires after both revealing Bank supply manually and finding the purchase prompt or buying a Dev Card, in either order. A blocked inspection does not teach buying. Re-enabling the topic clears both discoveries. Earlier combined reads stay read. Setup roads, normal builds, trades, stealing, score and awards stay on demand. The two Dev categories cover action types and VP cards independently.
- Disabling teaching panels must preserve gameplay, required choices, actionable errors and genuine purchase/destructive confirmations; it must not turn an inspection tap into an unexpected purchase.
- Bank and Dev-deck tappability must be discoverable both with and without tutorial pop-ups. Bank teaches tapping to reveal approximate supply; the public Dev deck teaches where to buy a Development Card. Accessible action names communicate the same purpose. Preserve the existing approximate-stock secrecy contract.
- Accepted local Dev purchases teach each type once, privately, when the matching successor state is installed. The first shown card also explains where to find the stack, action timing, immediate VP scoring and how to see public play counts by tapping any player’s name. Later new types show only their effect. Failed sends and remote replay never teach purchases. VP guidance describes passive scoring and automatic winning reveal. No hand, quote, hidden VP count or game ID is stored in lesson history.
- Additional scenario-specific tutorial pop-ups may use the same mechanism. Define each scenario's trigger, content and dismissal behavior before adding it; no expanded curriculum is committed by this requirement.
- Each manual topic has one local amber discovery cue. Teaching that topic first consumes the cue. Check Bank and Dev discoverability with an uncoached player separately from simulator verification.
- With pop-ups off, players can still use the instruction heading’s ⓘ button, Settings → Rules and Build Costs.

Road Building keeps both numbered road selections local until **Play**. Undo removes the last choice and can be tapped twice to clear both; Cancel discards the draft without consuming a card. Play stays disabled until both roads are ready. The header owns progress text; the compact Cancel / Undo / Play row has no repeated heading; it shares a shallow darker-felt panel with Knight cancellation. Sending locks the draft; a failed handoff leaves it available for retry. A received canonical update resets stale selections, and confirmation revalidates through Core before one atomic publication. The compact control rail replaces the ordinary lower props during this flow, without refitting or remounting the board.

The first local post-roll opportunity introduces both piles even when a card is unaffordable. Each filled Bank bar segment represents roughly a third of the original supply. Tapping the public Dev pile shows the cost on the hand and the prompt “Tap again to buy” for two seconds or a private blocker. A second tap within that window confirms one random hidden draw on the same game state. VoiceOver also offers Buy Dev Card. Only an accepted local successor can trigger the face-down flight to the hand. Reduce Motion and Skip Animations bypass the flight.

The owned stack opens from the hand even on another player’s turn and during a discard or robber requirement. Back restores the previous hand or required choice without spending anything. Show totals by type, mark new action copies separately and expose only currently playable actions. A spent action, waiting turn or required step explains why play is blocked. Hidden VP scores automatically. Before rolling, show Play a Dev Card or Roll when both choices are legal.


## Transcript Bubbles and Publishing

### Invariants

- `MSMessage.url` remains the canonical payload. Caption, subcaption, summary, and image are presentation metadata and fail soft.
- Updates for one game reuse the same per-game `MSSession`, allowing Messages to collapse earlier rich state.
- Every illustrated update uses the common canvas described in [DESIGN](../../DESIGN.md). Live setup and turn captions identify the next player. Settlement setup reads “Spedwin’s turn to place” with the full settlement instruction in the accessibility label. Road setup names the road. After rolling, ordinary play reads “Spedwin’s turn to play”. A normal handoff and the opening roll show “{Name}’s turn to roll”. The subcaption contains only the public receipt. The message summary starts with that same receipt and adds the next prompt, for example “Brickless ended the turn. Kunal’s turn to roll.” Messages can reuse it in collapsed session history. The conversation list is system controlled. The last setup placement also retains its specific action. The public accessibility label retains full names and the receipt.
- Roll receipts include both dice and their total when available. On seven, identify the first outstanding discarder or go directly to robber movement. When a player must pick a target after moving the robber, show “{Name}’s turn to steal” above the movement receipt. After ordinary actions, name the player who continues without recommending a move.
- Trade and draw updates identify outstanding respondents, using a count for a long group. “Waiting on” names remaining trade respondents. The draw caption names players whose votes are pending. A counter awaiting the proposer returns attention to that player. Show the countering player’s terms when a single counter is ready for review. While other replies are pending or several counters exist, label the original terms and show each response. Open offers and votes do not take over the caption of an unrelated move. Terminal updates show the result without a next action. Victory reads “{Name} wins”. Use the first name or single-word username in the result caption, scorebook and summary. Add just enough of the remaining name to distinguish players with matching first names. Retain full names for accessibility. Shared wins use “{Names} win” or a winner count when names do not fit. The artwork and collapsed summary retain the points. An agreed draw and a host-ended game each carry a neutral result caption.
- If image rendering fails, the same public text still publishes.
- Preview art is non-interactive and never carries response controls or private information.

Player-facing language has three jobs:

- **Amber instruction** — forward-looking action in the expanded app.
- **Transcript copy** — the current continuation above a past-tense receipt in Messages.
- **Preview image** — compact public view of canonical state.

### Event-to-Preview Families

The upper amber column points to the canonical map above. A dash indicates another instruction surface. Outcome names identify events, not literal live captions.

| Game condition | Upper amber instruction | Transcript outcomes | Preview |
| --- | --- | --- | --- |
| Lobby invitation or roster change | — | `Lobby Invite`, `<player> Joined`, `Name Updated` | Shared four-seat table with the host at the bottom and an unoccupied sample board |
| Initial setup | — | `Game Started`, `Settlement Placed`, `Road Placed`, `Setup Placed` | Numberless production board until setup ends, then numbered board |
| Roll and turn handoff | — | `Rolled <total>`, fail-soft `Dice Rolled`, `Turn Ended` | Numbered production board |
| Seven and robber | — | `Discard Submitted`, `Robber Moved`, `Card Stolen` | Numbered board with committed robber state |
| Construction | `Choose a Piece` and placement variants | `Road Built`, `Settlement Built`, `City Built` | Numbered board with committed piece |
| Player trade | `Choose How to Trade`, `Make an Offer`, `Waiting for Replies`, `Review the Offer` | `Trade Offered`, `Counteroffer Sent`, `Trade Accepted`, `Trade Declined` | Shared public trade receipt while live; otherwise board |
| Bank or Port trade | `Trade with Bank or Port` | `Bank or Port Trade` | Numbered board |
| Development Cards | `Choose a Dev Card` and card-specific choices | `Dev Card Bought` and card-specific played/revealed receipts | Numbered board with committed public change |
| Game over by victory | — | `<player> Wins` | Final board plus score summary |
| Player resignation | `Resign from this game?` | `<player> Resigned` | Continuing numbered or setup board |
| Draw proposal and vote | Current-game actions in Game Information | `Draw Proposed`, `Draw Vote`, `Draw Declined`, `Draw Agreed` | Continuing board, or final board after unanimous agreement |
| Host end | `End this game?` with draw-first soft guard | `Game Ended` | Final board plus neutral score summary |

The publishing inventory includes lobby, setup, turn, victory, resignation, draw, and host-end outcomes. When dice values are unavailable, the receipt says who rolled without inventing a result.

Additional requirements:

- A live shared trade receipt describes what the proposer gives and wants for everyone in the thread. Show recipients and their public responses below the offer. The interactive review describes the exchange from the responding player’s perspective. Accept/Decline/Counter controls remain in the expanded app.
- Discard art never exposes discarded cards or private hand contents.
- Resource payouts, bank changes, award changes, private hand changes, local drafts, validation errors, and prompt-only transitions do not publish independent transcript events.
- Any new independently published lobby/setup/turn outcome must update `TranscriptBubbleCopyBuilder`, its exhaustive tests, and this family assignment in the same change.

## Player Record and Messages-Host Adaptation

### Player Record

- The app tracks the latest locally observed state per game for read-only history and statistics.
- A dedicated Player Record is available from the fresh invitation/loading card and current-game Game Information. One read-only scroll presents overall stats and honors first, then games with the current conversation's exact player set. It never replaces the current game and contains no Open, Reconnect, Resend, Resign, draw, host-end, or archive actions.
- Overall results are computed from the locally recorded player identity. Older records without that identity remain visible but are excluded from personal statistics.
- Games With These Players includes records whose canonical roster exactly matches the current conversation's participant set. Messages exposes participants but no durable conversation identifier, so the title names the other players rather than implying a permanent thread identity.
- In-progress records explicitly direct the player to open the game’s Messages bubble. Gameplay and lifecycle publication never begin from a ledger snapshot.
- The device keeps active observations and the eight most recently updated Finished games.
- Selecting an older bubble resolves to the latest known revision for that game and communicates that redirection.
- Valid siblings normally resolve by revision then lexicographically greatest state hash. After a client observes both direct same-parent, same-offer trade Accept siblings, it retains local Core-validated contention evidence and resolves to the deterministic responder branch; that winning lineage stays preferred over later losing descendants independently of observation order. Unrelated Accept-looking audit lineages never receive this override.
- Missing, malformed, unsupported, integrity-failed, and corrupt local states fail closed.

### Resignation and terminal states

- Ordinary victory ends immediately at 10 or more total VP on the player’s own turn, including all hidden VP cards and newly purchased VP cards. Only the winner’s cards are revealed; later gameplay actions are rejected. An existing winning game offers Declare Victory in Game Information, including before rolling or during a forced step.
- A local victory leads with `Victory!` and the concise winning score (`10 points` in the standard fixture). The decisive summary says the city, settlement, or Victory Point `secured the victory`; award-winning actions use `Gaining Longest Road` or `Gaining Largest Army` with canonical casing.
- Any active joined player can resign during setup or turn from the current game's Game Information panel after a centered tabletop confirmation with explicit `Keep Playing` and destructive `Resign` actions, provided at least one active player remains and that exact game has a bound Messages session.
- Current Game Information keeps its lifecycle menu discoverable when the selected state cannot publish. Instead of hiding the capability, the menu gives private recovery guidance to reopen that game's Messages bubble, explains unidentified-player read-only state, or accurately reports that no lifecycle action is currently legal.
- Resignation is non-terminal. The player stays in roster/history; their pieces remain inert blockers, their hand returns to the bank, development cards retire, and all active rules skip them. Existing players continue from the next legal setup slot or turn.
- Any active player can propose a draw. The proposer automatically approves; every remaining active player must approve. Rejection clears the proposal and play continues, with no timeout.
- The original inviter remains host even after resigning and can end unilaterally. A centered tabletop confirmation leads with `Propose Draw` when no draw has been attempted while retaining destructive `End Game Anyway` and an explicit `Keep Playing` action.
- Draw proposal confirmation reads “End the game as a draw? Everyone still playing must agree.” Resign and End Game Anyway retain explicit confirmation and use bounded destructive buttons.
- Final score totals and breakdowns include the viewer’s own held/new hidden VP, matching their table tab. Opponents’ hidden cards remain private, including after neutral endings. Revealed winner VP is counted once.
- Agreed draw and host end are neutral terminal results: no winner is declared, while final scores, recap, and board remain inspectable. Victory continues to present the winner.
- `New Game` returns to the fresh invitation entry without sending, rematching, or archiving the completed game.

### Host Adaptation

- Layout derives from the controller-owned, settled host bounds and safe-area insets, never a hard-coded device model or `UIScreen`.
- The complete Messages-assigned canvas is used after the host settles. Intermediate compact/expanded, rotation, Split View, and Stage Manager measurements do not recompose the product.
- Players, Games, Hand, Build, Trade, Dev Cards, forced actions, confirmations, and contextual help are state-static layers: opening them cannot change the host revision, mounted board, or fixed rails.
- The board remains live during a genuine host transition and updates its canonical-aspect viewport/camera in place after the settled snapshot commits.
- Only the narrow top grabber region may hand dragging back to Messages; board and shelf gestures remain local elsewhere.
- Wide but vertically short hosts use the compact lower-surface layout instead of clipping phone or iPad assumptions.
- The lower visual region retains at least 12 points of total host-edge clearance after counting the system bottom safe area; only the missing clearance is added.
- Broader distributed-build iPhone/iPad and two-account observations remain Beta 1.1 test coverage rather than a pre-launch blocker.

## Known Contract Gaps

| ID | Type | Current mismatch | Required disposition |
| --- | --- | --- | --- |
| UI-GAP-003 | Test gap | Responsive host logic, focused tests, paired simulator catalogs, and the Build 8 device smoke pass; broader distributed-build entry and gameplay coverage remains useful. | Complete the post-launch matrix in [GitHub issue #8](https://github.com/kunal-sharda/UnluckySevens/issues/8). |

## Evidence Anchors

Material behavior is currently exercised by:

- lobby model, membership, identity, and preferred-name tests;
- setup placement, board-commit, turn-action, discard, robber, trade, Dev Card, and game-over presentation tests;
- transcript copy, image-family, session, and recovery tests;
- board resize/layout tests and installed Messages-host UI journeys;
- the lobby Settings and Rules route, tip preferences and optional in-game help.

These tests prove current implementation behavior. Remaining beta observations and defects are governed by the [Beta 1.1 milestone](https://github.com/kunal-sharda/UnluckySevens/milestone/1); qualifying cross-cutting work may add a linked ExecPlan.

### Reliability report utility

Settings → Help offers Reliability Report for the currently open game in lobby and gameplay. The view explains bounded local collection and exclusions, previews the exact frozen JSON, and offers explicit system file export. Closing/canceling sends nothing. Clear Local Reports requires confirmation and clears diagnostic history for all local games without altering canonical state or exported files; unavailable storage/deletion is disclosed. No report is available without an open game. No automatic upload or account is required. See [report scope and operator procedure](../quality/reliability-reports.md).

### Retrying a game update

Earlier beta game messages cannot resume play. A previous envelope on the current message route asks players to update together and start a new game. Games and Player Record start fresh after the compatibility reset.

Settings → Help → Game not updating? (including lobby, setup and game over) explains “Resend the previous game update to continue.” Its Send update again action is enabled when a validated game and its bound Messages session are available in the compatible conversation; otherwise it is disabled with an availability explanation. Game Information retains its existing Resend Game Update entry. This republishes the same latest known state; it does not repeat a move. A failed local send leaves canonical gameplay unchanged so the original action can be retried. A successful local handoff is not a delivery receipt from the other phone.

An open trade/counter draft resets when its canonical state or visible hand changes. Selected draft quantities are local choices, never actual holdings; replacement offers require a fresh counter draft.

### Fresh-device lobby entry

A player may open the latest lobby bubble on a device with no local history and see its canonically validated roster, then join through the normal control. They do not need to locate replaced older Messages bubbles. With existing lobby history, concurrent-join unions still require matching parent/claim evidence; receipts arriving ahead of that evidence wait locally and are retried when it arrives. This does not authenticate a sender or recover identity after a device change.

### Resource supply clarity (Beta 1.2)

Bank resources show approximate three-segment bars when tapped: three filled segments for 13–19 cards, two for 7–12, one for 1–6, and an outlined empty bar for zero. The wooden “Bank” name tile remains visible in every state, with a separate “Approx. cards left” explanation beside it only when supply is revealed. This wording stays consistent across text sizes; VoiceOver retains the full explanation of approximate fill and empty bars. Trade row headings stack above selection summaries at those sizes. The fill is quantized, so it cannot reveal exact nonzero stock. VoiceOver describes each resource’s qualitative Bank supply or empty, never its exact count. Trade Get has no supply badge or stock announcement; selected Give/Get quantities and local Give hand counts remain exact. Existing selection limits, eligibility and publication behavior are unchanged. The Dev pile uses the same smaller bar inset near the bottom of its card face, clear of the central artwork: three segments at 17–25, two at 9–16, one at 1–8, and empty at zero. Opening any Trade panel automatically reveals Bank/Dev bars and the explanation; closing Trade restores the separately maintained manual Bank toggle. Hidden supply has no approximation explanation. On short hosts at accessibility text sizes, the Player Trade composer scrolls between the public piles and bottom props so automatic supply remains visible.

### Development resource choice focus
Monopoly and Year of Plenty automatically expose the existing coarse bank supply indicators during selection. Resource choice cards show faces and selection, not bank inventory counts. Year of Plenty disables unavailable picks, including an unavailable second copy after editing a completed pair; Monopoly choices remain independent of bank supply. Short Play and Cancel actions remain below the choices. Play uses the existing validated draft publication route; Cancel clears the draft and returns to owned development cards without publishing. Other table actions are dimmed and blocked during this choice.

Knight destination and victim selection replace the ordinary Build/Trade/Costs footer with Cancel. Cancel discards the local Knight draft and returns to the hand without consuming the card. End turn is omitted while drafting either Knight or Road Building; board targets remain interactive.

During Knight and Road Building board selection, keep the current resource hand visible above the action panel. Disable hand/development-card entry actions while the local draft is active; cancellation restores ordinary hand interaction.
