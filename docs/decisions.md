# Decisions (Locked) — Unlucky Sevens

This file records **locked product + architecture decisions** for the MVP.  
If a change is desired, update this file **first**, then update code/tests.

**Last updated:** 2026-12-30

---

## 1) Product scope and packaging

- MVP is **full standard Catan** (base game) inside iMessage: setup → normal turns → win at 10 VP, with non-terminal player resignation, unanimous draws, and a host-only neutral end.
- Standard remains the default. The one opt-in exception is **5896 Edition**, chosen before inviting and fixed for the match. On each seven or Knight move to a resource, each active player with a settlement or city beside the desert immediately receives one matching card from the bank. The mover qualifies too. Cities and multiple buildings never increase the bonus. Resolve discards first, then the bonus, then stealing from the updated hands. If the bank cannot pay everyone, nobody gets the bonus. Initial placement, returning to desert, later construction and subsequent rolls never trigger it. Blocking, setup and victory rules stay unchanged.
- Platform: iOS + iPadOS (Messages).
- Product distribution target: **standalone iMessage app**.
- The shipped/generated app target is resource-only and patched after Tuist generation to Apple's standalone Messages-only product type (`com.apple.product-type.application.messages`). The playable surface remains **only accessible within Messages**.

---

## 2) Multiplayer & persistence

- **No GameKit** (no Game Center / GKTurnBasedMatch).
- **No backend** for MVP. The iMessage thread is the “storage.”
- If the message thread is deleted, the game is effectively lost (acceptable for MVP).
- **Fixed roster** at game start: host invites → players join → host starts → roster locks.
- The device-local ledger retains observed active games and the eight most recent finished games for Player Record and same-game state resolution. It has no player-facing archive or gameplay-launch action; a valid bubble may refresh or recreate a local record.

---

## 3) Authority model (anti-desync)

- Shipped transcript/runtime is **STATE-only**:
  - **STATE**: authoritative snapshot (canonical truth).
  - Reducer intents are internal engine inputs only. Fresh player-facing transcript flow must not depend on action bubbles.
- The lobby is part of the canonical game timeline:
  - invite/start/join all progress through canonical lobby `STATE` updates on the game session
  - joining is not a detached draft flow or side intent in fresh publishes
  - independently valid sibling joins are retained as local evidence and reconciled by a Core-produced host publication before Start; local evidence never becomes a visible roster by itself
  - the selected lobby lineage defines the accepted genesis for reconciliation; with existing local lobby history, receiving clients require a reconciliation to reproduce exactly from known parent/claims. Owner-approved 2026-10-21: an empty local history may bootstrap a canonically validated lobby snapshot directly from a Messages bubble, because older same-session bubbles may be replaced. This is cooperative snapshot trust, not authenticated sender or independently proven reconciliation. Later receipts retain strict parent/claim validation; out-of-order candidates are bounded and quarantined until their evidence arrives
  - host authority is enforced by cooperative fixed-client authoring, not cryptographic sender authentication; device-scoped Messages participant UUIDs cannot be compared with actor strings authored on another device
  - reconciliation retains canonical members and fills remaining seats through four by descending claim-state-hash priority; excluded guests see `Lobby Full`
  - Start locks exactly the visible canonical roster, requires 3–4 players, and closes the lobby against joins the host had not yet observed
  - fixed-host convergence is required; old-host mixed-version convergence is not guaranteed and does not justify a transport migration
- During active gameplay, the **current player** publishes canonical `STATE` for normal turn actions.
- Non-current players:
  - can view the game and their own hand
  - may publish canonical `STATE` directly for rules-defined responder actions that do not advance turn ownership
  - forced discard and targeted trade responses validate as the **responding player's** action while `currentPlayer` stays on the turn owner
- Resignation does not end the game. A resigned player remains in canonical history, their pieces remain inert blockers, their hand returns to the bank, their development cards retire, and setup/turn/production/trade/vote/award/win logic excludes them.
- Any active player may propose a draw and automatically approves it. Every remaining active player must approve; one rejection clears the vote and play continues. There is no timeout.
- The original inviter remains host authority even after resigning and may end the game unilaterally. The host UI offers a draw first when none has been attempted, but retains `End Game Anyway`. An agreed draw or host end declares no winner; ordinary 10+ VP victory remains unchanged.
- Beta 1.2 resets compatibility at message envelope version 2 and local ledger schema 6. The owner accepts abandoning all earlier beta games and Player Record history. All participants must update and begin new games. Keep personal preferences. Older builds can still play among themselves.

---

## 4) Trading (standard Catan rules)

- Only the **current player** can:
  - Propose trades.
  - Replace or withdraw the current live player-trade offer.
- Targeted responder actions may be **Accept**, **Decline**, or **Counter**.
- Fresh targeted trade responses publish canonical `STATE` directly from the responding device; normal product UX must not expose a manual "apply selected response" step.
- Trade-response transitions must validate as the **responding player's action**, not as a synthetic current-player action. The current player remains the turn owner, but the response actor stays the responder for rules/audit semantics.
- `acceptTrade` is the only trade-resolution intent. There is no separate `executeTrade` or current-player commit step.
- Player-trade offers may target any non-empty subset of opponents.
- Non-targeted players may still inspect the live offer read-only in the group thread and shell.
- The first applied **Accept** on one canonical branch from a targeted player resolves the trade atomically and closes the offer.
- If multiple responders concurrently publish valid sibling Accept states from the same base revision and offer, every upgraded client that observes both direct Accept snapshots retains device-local contention evidence and deterministically prefers one responder branch using the lexicographically greatest SHA-256 contention key derived from `(gameId, acceptedAtRev, responderActorID)`. That evidence keeps the winning lineage ahead of later descendants of losing sibling branches. Audit actor/revision alone is insufficient evidence; unrelated lineages retain normal revision/hash ordering. Physical message-arrival order is not authoritative, and mixed-version or missing-evidence convergence is not guaranteed.
- If every targeted player **Declines**, the offer closes without a trade.
- **Counter** responses stay visible to the current player but do not auto-execute the original offer.
- Trade offers **expire at end of the current player’s turn.**
- Default: **only one active offer at a time** (current player can cancel/replace).

---

## 5) Turn flow

- Explicit “End Turn” button; no auto-advance.
- **No timeout / force-advance** in MVP (social enforcement; game may stall).
- During a `7` discard round, each required discarder publishes one canonical `STATE` in locked roster order while `currentPlayer` stays unchanged. Robber movement stays blocked until the discard queue is empty.
- On the active player’s normal post-roll Turn Screen, the resource Bank and public `Dev Cards` pile conceal exact remaining counts. Tapping Bank reveals qualitative three-segment supply bars in place for all six public piles, with qualitative spoken descriptions; visible and accessibility output never discloses the exact counts on this surface.
- The public `Dev Cards` pile is the sole Buy Dev affordance on that Turn Screen. Owned Dev Cards are nested inside Hand for inspection and play; Buy Dev must not also appear in Build.
- Owner approval on 2026-12-05 supersedes the four-prop/active-turn-only composition: the shared corner-player table and compact public piles persist across game phases. Normal post-roll shows the hand with Build, Trade and read-only Build Costs below, and canonically enabled End Turn in the header alongside accessible Settings/Game Information. The December 31 Beta 1.2 approval extends Build to show all three remaining supplies. Only executable pieces are buttons. Cancel Build stays available through placement. Forced phases retain their own mandatory controls and a costs reference; they expose no ordinary Build/End actions. The live board keeps its renderer/geometry when routes open. The two-card owned-Dev entry remains nested in the hand; only Core-authorized cards receive play affordances. See ui-flows.md and DESIGN.md for the selected layout and disclosure details.

Recommended canonical state cadence per turn:
- STATE update after roll (so others can see results and decide on trades).
- STATE update at end turn (commit builds/trades/dev cards and advance player).

---

## 6) Determinism & randomness

- Deterministic RNG with a shared **seed**.
- Dice, dev deck order, robber steals, and any other random selections must be derived from (seed + deterministic indices).
- Do not use `Date()`, system RNG, or device-local randomness for game outcomes.

---

## 7) Hidden information & secrecy

- Authoritative state **may contain all hands** for MVP (friends-only assumption).
- UI must **only show opponent hand size**, never opponent card composition.
- Avoid UI leaks (resource icons/counts, tooltips, debug screens) that reveal opponents’ hands.

---

## 8) Message sessions (GamePigeon-style UX)

- **One `MSSession` per game** for canonical `STATE` messages across lobby, setup, turn play, forced discard, targeted trade responses, and game over (updates collapse / thread clean).
- Fresh lobby joins publish updated lobby `STATE` on that same canonical game session.
- Fresh current-player gameplay actions publish updated canonical `STATE` on that same canonical game session.
- Fresh forced-discard and targeted trade-response publishes also stay on that same canonical game session so the game transcript remains one thread.
- If the shell can recover canonical `STATE` for a game, it should prefer recovered game state over any raw responder artifact or stale transcript selection.
- Gameplay resumes only from a real selected game bubble. A device-local ledger snapshot cannot open, reconnect, resend, or publish a game, because it cannot recreate Apple-selected transcript/session continuity.
- Canonical publication reuses only a decoded selected same-game or cached in-memory session. If no live session survives, publication fails closed; the product never creates a replacement game chain from local history. Persisted `MSSession` archival remains disallowed.
- Apple-owned transcript presentation uses a compact summary and **Open Game** action. The full tabletop never scales into that floating host card; normal gameplay remains in the settled extension canvas.
- Messages entry intent is explicit: the app drawer first presents one compact masked-seven placement entrance, whose raised **Open Lobby** button reveals the fresh invitation lobby and requests expansion. The robber lands on that button’s top edge. The Skip control only settles the animation; Reduce Motion and the persisted Skip Animations preference start settled. A selected Unlucky Sevens transcript bubble opens that bubble’s game. Local ledger state remains discoverable only through the read-only Player Record and cannot replace a drawer launch.
- Rich transcript previews reuse production components: canonical lobby states render the current four-seat table, setup states render the board without number tokens, and post-setup states render the current board. These images are presentation-only and fail soft to the unchanged caption and summary.

Current transition rule:
- Preferred transport source is always message URL query `payload`.
- Fresh publishes are URL-only after the `https` scheme fix.
- The app runtime no longer decodes mirrored payloads from `summaryText`; pre-TestFlight dev transcripts that depended on that bridge are intentionally unsupported after the phase-13 cleanup.
- Sender-side cached last-published state may smooth same-device reopen UX when transcript selection drops to `nil`, but it is never cross-device authority and must not replace transcript transport.
- Payload-source diagnostics and transport debug surfaces are intentionally removed from the shipped player shell on the pre-TestFlight branch.

---

## 9) Payload size budget

- Canonical STATE payload must stay **≤ 64KB** (compressed if needed).
- Add automated tests/guards to prevent regressions that exceed budget.

---

## 10) Audit log UX (spirit of the game)

- Default UI shows **last turn recap only** (short).
- Collapsible view shows **one round** of history.
- Full audit log exists for dispute resolution but is hidden behind deliberate action (“Dispute mode”).

---

## 11) Approved lobby and utility-screen composition

- The user approved the revised Lobby, Settings, Rules and Help compositions for integration on 2026-12-01; these decisions supersede their earlier 2026-08-02 treatments. Changing these visual structures requires explicit user direction and an update to this decision.
- Lobby retains the approved warm centered two-line New York brand title as a narrow typography exception while a more distinctive wordmark remains a separate design question. Player Record stays at upper left; the native blue-ocean table has real off-white roster tags and plus-only open seats. The local name tag opens native editing. Settings is centered below Send Invite, Join Game, Start Game or the current waiting message. Slow low robber hops pause for Skip Animations, Reduce Motion, covered utilities and lifecycle visibility. Fresh compact entrance replays per activation; a background tap settles it, and Open Lobby always opens immediately.
- Player Record remains backed by device-local observations, but it does not show a device-storage disclosure. That scope is an implementation limitation rather than useful screen content; the record stays read-only and never offers recovery or publication actions.
- Settings uses the approved off-white paper panel with felt ink and green controls. Skip animations and Tutorial pop-ups lead, with individual tip choices visually subordinate to the latter; current-game facts precede Rules, then Help and Privacy Policy. Help owns Game not updating? and Reliability Report. Recovery says “Resend the previous game update to continue.” and offers Send update again using the existing canonical availability gate and callback.
- Rules keeps the approved paper appearance and existing factual text, presented as expandable topics below its objective. Players learn through optional in-game tips, manual ⓘ help and Rules. Strategy advice appears within relevant topics. Back navigation stays within the Settings utility context.
- Players/Game Information uses a centered Trade-style translucent felt panel and focus veil while the mounted board, water frame, and turn-object rail remain fixed behind it. A chart action opens read-only Player Record; an ellipsis contains resignation, draw, and host-end actions only for the current bubble-bound game. Their confirmations use the same felt panel, gold keyline, and focus veil as Players and Trade, with explicit safe and destructive actions.
- The shared system-type contract and existing board-number rendering remain unchanged.
- Gameplay has one canonical Physical Props shell across setup, start turn, ordinary turns, forced actions, waiting, trades, and terminal play. Retired lower trays, shelves, alternate headers, embedded board racks, and shell-level resize snapshots are not fallback routes; host resizing preserves the live canonical composition. Messages layout is container-responsive and state-static: the controller publishes one settled usable-canvas snapshot after a genuine host transition, while internal routes never change its revision. The board and ocean fit as one canonical-aspect viewport using a single uniform scale from that settled region; temporary surfaces may overlay it but must not trigger a new fit or stretch either axis.
- Local victory leads with `Victory!` and the concise winning score (`10 points` in the standard fixture). Decisive summaries use `secured the victory`; Road and Knight award wins are named as `Gaining Longest Road` and `Gaining Largest Army` with canonical casing.
- Robber victim guidance explicitly tells the player to select an adjacent settlement beside the robber; this visible instruction does not change Core-owned victim eligibility.

## 2026-09-28 — Diagnostic candidates and available-device testing

Owner authorizes diagnostic TestFlight candidates before full Beta 1.1 acceptance. QA owns the bounded pre-upload contract; final milestone/public readiness retains release-critical proof. One shared testing/delivery plan coordinates evidence across tickets. #49 targets the automated home iPad plus a remote human phone; a second automated device is deferred, not a Beta 1.1 blocker. Friends provide required three-/four-account validation after candidate distribution. This changes workflow and distribution staging, not game rules, transport, privacy, or final product acceptance.

## 2026-09-29 — Beta 1.1 victory correction and safe resend

- User authorized fixing the milestone bugs, including #50. Own-turn victory counts all owned VP cards immediately, including purchased cards, and reveals the winner's VP cards together. Existing winning snapshots require an explicit action; no migration rewrites transcript state.
- No wire fields change, but corrected transition semantics require everyone in the candidate session to update. Old clients may reject corrected victory transitions.
- #43 publishes local state only after successful Messages handoff. Explicit Resend Game Update reuses the canonical snapshot and bound session; it never reapplies gameplay. Delivery remains independently verified on the other account.
