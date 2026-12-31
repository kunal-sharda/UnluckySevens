#if DEBUG
import ULS_CoreGame

/// Game-agnostic metadata for a DEBUG UX fixture.
///
/// A fixture's state and actions stay owned by its game. This descriptor only
/// describes how the lab presents and selects that fixture.
struct UXTestingFixtureDescriptor: Equatable, Identifiable {
    let id: String
    let title: String
    let detail: String
    let defaultActorID: String
}

/// Ordered fixture lookup with an explicit fallback for UI-driven selection.
///
/// This is intentionally agnostic about game state, rules, and action types so
/// another game can adopt the same DEBUG harness shape without sharing a rules
/// implementation or package boundary prematurely.
struct UXTestingFixtureRegistry<Fixture> {
    private let fixturesByID: [String: Fixture]
    let all: [Fixture]

    init(_ fixtures: [Fixture], id: (Fixture) -> String) {
        var fixturesByID: [String: Fixture] = [:]
        for fixture in fixtures {
            let fixtureID = id(fixture)
            precondition(
                fixturesByID[fixtureID] == nil,
                "DEBUG UX fixtures must have unique identifiers."
            )
            fixturesByID[fixtureID] = fixture
        }
        self.fixturesByID = fixturesByID
        self.all = fixtures
    }

    func fixture(id: String, fallingBackTo fallbackID: String) -> Fixture {
        guard let fallback = fixturesByID[fallbackID] else {
            preconditionFailure("DEBUG UX fixture fallback must be registered.")
        }
        return fixturesByID[id] ?? fallback
    }
}

struct UXTestFixture: Equatable, Identifiable {
    let descriptor: UXTestingFixtureDescriptor
    let state: CoreGameStateV1
    let extraActorIDs: [String]

    init(
        id: String,
        title: String,
        detail: String,
        defaultActorID: String,
        state: CoreGameStateV1,
        extraActorIDs: [String] = []
    ) {
        self.descriptor = UXTestingFixtureDescriptor(
            id: id,
            title: title,
            detail: detail,
            defaultActorID: defaultActorID
        )
        self.state = state
        self.extraActorIDs = extraActorIDs
    }

    var id: String { descriptor.id }
    var title: String { descriptor.title }
    var detail: String { descriptor.detail }
    var defaultActorID: String { descriptor.defaultActorID }

    var actorIDs: [String] {
        var ids = state.roster
        for actorID in extraActorIDs where !ids.contains(actorID) {
            ids.append(actorID)
        }
        return ids
    }
}

enum UXTestFixtures {
    static let launchFixtureIDDefaultsKey = "uls.debug.launchFixtureID"
    static let launchActorIDDefaultsKey = "uls.debug.launchActorID"
    static let host = "host"
    static let alice = "alice"
    static let ben = "ben"

    static let all: [UXTestFixture] = [
        lobbyInvite,
        editionInvite,
        UXTestFixture(
            id: "lobby-sparkle", title: "Sparkle lobby", detail: "Four seats and a locked edition.",
            defaultActorID: host,
            state: makeCleanLobbyState(roster: [host, alice, ben, "jules"], revision: 3,
                                       edition: .edition5896, gameID: "ux-5896-full", previewNames: [
                host: "Kunal", alice: "Maya", ben: "Theodore", "jules": "Julianne Rose"
            ])
        ),
        lobbyReady,
        setupPlacement,
        setupRoadPlacement,
        secondSettlement,
        setupHandoff,
        turnNeedsRoll,
        turnNeedsRollOnly,
        turnAfterRoll,
        devPurchaseCadence,
        devDrawHelp,
        mixedNewDevCards,
        UXTestFixture(id: "dev-short", title: "Draw missing sheep", detail: "Missing one sheep",
                      defaultActorID: host, state: makeState(rev: 9, phase: .turn,
                          resourcesByPlayer: defaultResources.merging([host: ResourceHandV1(wood: 5, brick: 5, sheep: 0, wheat: 5, ore: 5)]) { _, new in new },
                          turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 3, d2: 5)))),
        UXTestFixture(id: "dev-empty", title: "Empty Dev deck", detail: "No Dev Cards remain",
                      defaultActorID: host, state: makeState(rev: 10, phase: .turn, devDeck: [],
                          turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 3, d2: 5)))),
        UXTestFixture(id: "dev-spent", title: "Owned spent", detail: "Action already used",
                      defaultActorID: host, state: makeState(rev: 12, phase: .turn, newDevCardsByPlayer: [:],
                          devCardActionPlayedThisTurn: true,
                          turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 3, d2: 5)))),
        mixedBankSupply,
        newKnight,
        newVictoryPoint,
        UXTestFixture(id: "preview-cost-build", title: "Preview Build costs", detail: "Visual checkpoint only", defaultActorID: host, state: turnAfterRoll.state),
        UXTestFixture(id: "preview-cost-dev", title: "Preview Dev purchase", detail: "Visual checkpoint only", defaultActorID: host, state: turnAfterRoll.state),
        UXTestFixture(id: "preview-cost-dev-unavailable", title: "Preview unavailable Dev", detail: "Visual checkpoint only", defaultActorID: host, state: turnAfterRoll.state),
        UXTestFixture(id: "catch-up-summary", title: "Catch up summary", detail: "No production", defaultActorID: host, state: noProduction.final),
        UXTestFixture(id: "catch-up-replay", title: "Catch up replay", detail: "Local replay comparison", defaultActorID: host, state: catchUp.final),
        UXTestFixture(id: "catch-up-skip", title: "Catch up skip", detail: "Local skip comparison", defaultActorID: host, state: catchUp.final),
        UXTestFixture(id: "catch-up-missing", title: "Catch up missing", detail: "Local replay comparison", defaultActorID: host, state: catchUp.final),
        UXTestFixture(id: "catch-up-reduced", title: "Catch up reduced", detail: "Local replay comparison", defaultActorID: host, state: catchUp.final),
        UXTestFixture(id: "catch-up-instant", title: "Catch up instant", detail: "Local replay comparison", defaultActorID: host, state: catchUp.final),
        UXTestFixture(id: "preview-map-inspection", title: "Preview map inspection", detail: "Visual checkpoint only", defaultActorID: host, state: turnNeedsRoll.state),
        UXTestFixture(id: "preview-lifecycle", title: "Preview lifecycle", detail: "Visual checkpoint only", defaultActorID: host, state: turnAfterRoll.state),
        UXTestFixture(id: "preview-road-building", title: "Preview Road Building", detail: "Local two-road draft only", defaultActorID: host, state: turnAfterRoll.state),
        drawVote,
        endTurnAction,
        buildBowlAffordable,
        bottomRosterFourPlayers,
        ownershipPreview,
        UXTestFixture(id: "target-contrast", title: "Target contrast", detail: "Non-color target cues",
                      defaultActorID: host, state: ownershipPreview.state),
        longUsernamePlayers,
        standingsStress,
        cityAtSettlementLimit,
        blockedConstruction,
        waitingOnAlice,
        waitingOnDiscard,
        pendingDiscard(oddHand: false),
        pendingDiscard(oddHand: true),
        robberMove,
        robberMoveAction,
        robberVictim,
        robberVictimAction,
        UXTestFixture(id: "preview-steal-seven", title: "Seven steal preview", detail: "Local animation only", defaultActorID: host, state: robberVictimAction.state),
        UXTestFixture(id: "preview-steal-knight", title: "Knight steal preview", detail: "Local animation only", defaultActorID: host, state: turnAfterRoll.state),
        tradeOffer,
        multiTypeTradeOffer,
        victoryAction,
        gameOver,
        UXTestFixture(id: "game-over-draw", title: "Agreed draw", detail: "All active players agreed to end.", defaultActorID: host, state: makeTerminalReviewState(draw: true)),
        UXTestFixture(id: "game-over-host-end", title: "Host ended", detail: "Host ended without a winner.", defaultActorID: host, state: makeTerminalReviewState(draw: false)),
    ]

    static let defaultFixtureID = turnAfterRoll.id
    static let defaultActorID = host
    static let lobbyInviteID = "lobby-invite"
    static let lobbyReadyID = "lobby-ready"
    static let setupPlacementID = "setup-placement"
    static let setupRoadPlacementID = "setup-road-placement"
    static let secondSettlementID = "setup-second-settlement"
    static let setupHandoffID = "setup-handoff"
    static let turnNeedsRollID = "turn-needs-roll"
    static let turnNeedsRollOnlyID = "turn-needs-roll-only"
    static let drawVoteID = "draw-vote"
    static let endTurnActionID = "end-turn-action"
    static let cityAtSettlementLimitID = "city-at-settlement-limit"
    static let tradeOfferID = "trade-offer"
    static let multiTypeTradeOfferID = "multi-type-trade-offer"
    static let waitingOnAliceID = "waiting-on-alice"
    static let waitingOnDiscardID = "waiting-on-discard"
    static let robberVictimID = "robber-victim"
    static let robberMoveActionID = "robber-move-action"
    static let robberVictimActionID = "robber-victim-action"
    static let victoryActionID = "victory-action"

    private static let registry = UXTestingFixtureRegistry(all) { $0.id }

    static func fixture(id: String) -> UXTestFixture {
        registry.fixture(id: id, fallingBackTo: defaultFixtureID)
    }

    static func displayName(for actorID: String) -> String? {
        displayNames[actorID]
    }

    static var recoveryStates: [CoreGameStateV1] {
        [
            reidentified(recoveryCoWinnerTurnState, gameId: "ux-recovery-active"),
            recoveryFinishedState(
                gameId: "ux-record-win-1",
                auditLog: recoveryAudit(turns: 9, sevenRolls: 2)
            ),
            recoveryFinishedState(
                gameId: "ux-record-loss-1",
                auditLog: recoveryAudit(turns: 11, sevenRolls: 1)
            ),
            recoveryFinishedState(
                gameId: "ux-record-draw",
                auditLog: recoveryAudit(turns: 12, sevenRolls: 2)
            ),
            recoveryFinishedState(
                gameId: "ux-record-win-2",
                auditLog: recoveryAudit(turns: 8, sevenRolls: 3)
            ),
            recoveryFinishedState(
                gameId: "ux-record-loss-2",
                auditLog: recoveryAudit(turns: 10, sevenRolls: 1)
            ),
            recoveryFinishedState(
                gameId: "ux-record-win-3",
                auditLog: recoveryAudit(turns: 7, sevenRolls: 4)
            ),
            recoveryFinishedState(
                gameId: "ux-record-win-4",
                auditLog: recoveryAudit(turns: 6, sevenRolls: 5)
            ),
        ]
    }

    private static func recoveryFinishedState(
        gameId: String,
        auditLog: [AuditEntryV1]
    ) -> CoreGameStateV1 {
        let base = gameOver.state
        return CoreGameStateV1(
            gameId: gameId,
            rev: base.rev,
            prevHash: base.prevHash,
            stateHash: "",
            roster: base.roster,
            currentPlayer: base.currentPlayer,
            playerDisplayNamesByPlayer: base.playerDisplayNamesByPlayer,
            phase: .gameOver,
            seed: base.seed,
            diceRngState: base.diceRngState,
            robberRngState: base.robberRngState,
            resourcesByPlayer: base.resourcesByPlayer,
            bankResources: base.bankResources,
            devDeck: base.devDeck,
            devCardsByPlayer: base.devCardsByPlayer,
            newDevCardsByPlayer: base.newDevCardsByPlayer,
            revealedVictoryPointsByPlayer: base.revealedVictoryPointsByPlayer,
            knightsPlayedByPlayer: base.knightsPlayedByPlayer,
            largestArmyOwner: base.largestArmyOwner,
            largestArmySize: base.largestArmySize,
            longestRoadOwner: base.longestRoadOwner,
            longestRoadLength: base.longestRoadLength,
            winnerPlayer: base.winnerPlayer,
            winningVictoryPoints: base.winningVictoryPoints,
            gameResult: base.gameResult,
            auditLog: auditLog,
            settlementsByNode: base.settlementsByNode,
            citiesByNode: base.citiesByNode,
            roadsByEdge: base.roadsByEdge,
            boardRules: base.boardRules,
            board: base.board
        ).rehashed()
    }

    private static func recoveryAudit(turns: Int, sevenRolls: Int) -> [AuditEntryV1] {
        var entries: [AuditEntryV1] = []
        var rev = 1
        var remainingSevens = sevenRolls
        for turn in 0..<turns {
            let actor = roster[turn % roster.count]
            if actor == host, remainingSevens > 0 {
                entries.append(AuditEntryV1(rev: rev, actor: actor, action: .rollDice, rollTotal: 7))
                rev += 1
                remainingSevens -= 1
            }
            entries.append(AuditEntryV1(rev: rev, actor: actor, action: .endTurn))
            rev += 1
        }
        while remainingSevens > 0 {
            entries.append(AuditEntryV1(rev: rev, actor: host, action: .rollDice, rollTotal: 7))
            rev += 1
            remainingSevens -= 1
        }
        entries.append(AuditEntryV1(rev: rev, actor: host, action: .buildCity))
        return entries
    }

    private static var recoveryCoWinnerTurnState: CoreGameStateV1 {
        makeState(
            rev: 9,
            currentPlayer: host,
            phase: .turn,
            settlementsByNode: defaultSettlements,
            citiesByNode: defaultCities,
            roadsByEdge: defaultRoads,
            largestArmyOwner: nil,
            largestArmySize: 0,
            longestRoadOwner: nil,
            longestRoadLength: 0,
            lastTurnRecap: TurnRecapV1(
                actor: alice,
                startRev: 5,
                endRev: 8,
                rollTotal: 6,
                actions: [.buildRoad, .endTurn]
            ),
            turnState: TurnStateV1(
                step: .afterRoll,
                lastRoll: DiceRollV1(d1: 3, d2: 5)
            )
        )
    }

    // Only adjacent before/after snapshots of a single Core roll supply a receipt.
    // The fixture never compares arbitrary messages or reads another player's cards.
    struct CatchFixture {
        let states: [CoreGameStateV1]
        let history: GameCatchUpHistory
        var final: CoreGameStateV1 { states.last! }
    }

    static let catchUp = makeCatchUp(productive: true)
    static let noProduction = makeCatchUp(productive: false)

    private static func makeCatchUp(productive: Bool) -> CatchFixture {
        for seed in UInt64(1)...128 {
            var hands = defaultResources
            hands[ben] = ResourceHandV1(wheat: 2, ore: 3)
            hands[host] = ResourceHandV1(wood: 1, brick: 1)
            let start = makeState(rev: 12, phase: .turn, diceRngState: seed,
                resourcesByPlayer: hands, devCardsByPlayer: [:], newDevCardsByPlayer: [:],
                knightsPlayedByPlayer: [:], largestArmyOwner: nil, largestArmySize: 0,
                longestRoadOwner: nil, longestRoadLength: 0,
                turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 2, d2: 3)))
            guard let first = try? apply(intent: .endTurn, to: start, actor: host),
                  let maya = try? apply(intent: .rollDice, to: first, actor: alice),
                  let edge = maya.legalBuildRoadEdges(for: alice).first,
                  let road = try? apply(intent: .buildRoad(edgeID: edge), to: maya, actor: alice),
                  let second = try? apply(intent: .endTurn, to: road, actor: alice),
                  let theo = try? apply(intent: .rollDice, to: second, actor: ben),
                  let node = theo.legalBuildCityNodes(for: ben).first,
                  let city = try? apply(intent: .buildCity(nodeID: node), to: theo, actor: ben),
                  let final = try? apply(intent: .endTurn, to: city, actor: ben),
                  final.currentPlayer == host else { continue }
            let states = [first, maya, road, second, theo, city, final]
            var history = GameCatchUpHistory.advance(nil, from: nil, to: first, viewer: host)
            for (before, after) in zip(states, states.dropFirst()) {
                history = .advance(history, from: before, to: after, viewer: host)
            }
            if !history.missing && (productive ? Set(history.gains).count >= 2 : history.gains.isEmpty) {
                return CatchFixture(states: states, history: history)
            }
        }
        preconditionFailure("Expected deterministic catch-up sequence")
    }

    private static let roster = [host, alice, ben]
    private static let displayNames = [
        host: "Kunal",
        alice: "Maya",
        ben: "Theo",
        "jules": "Jules",
    ]
    private static let boardRules = BoardRulesV1(strategy: .noRedAdjacentV1)
    private static let board = StandardBoardGeneratorV1.generate(
        boardSeed: SeedDeriver(masterSeed: 9_001).seed(for: .board),
        rules: boardRules
    )
    private static let fullBank = ResourceHandV1.standardBank
    private static let devDeck = Array(
        repeating: DevCardV1.knight,
        count: 8
    ) + [.roadBuilding, .yearOfPlenty, .monopoly, .victoryPoint]

    private static let editionInvite = UXTestFixture(
        id: "lobby-5896", title: "5896 invite",
        detail: "Review the locked desert rule as a guest before joining.",
        defaultActorID: alice,
        state: makeCleanLobbyState(roster: [host], revision: 0, edition: .edition5896),
        extraActorIDs: [alice, ben]
    )

    private static let lobbyInvite = UXTestFixture(
        id: "lobby-invite",
        title: "Lobby invite",
        detail: "Start here to drive the full table: switch to Maya or Theo, join, then return to Kunal to start.",
        defaultActorID: host,
        state: makeCleanLobbyState(roster: [host], revision: 0),
        extraActorIDs: [alice, ben]
    )

    private static let lobbyReady = UXTestFixture(
        id: "lobby-ready",
        title: "Lobby ready",
        detail: "Three-player lobby with host able to start.",
        defaultActorID: host,
        state: makeCleanLobbyState(roster: roster, revision: 2)
    )

    private static let setupPlacement = UXTestFixture(
        id: setupPlacementID,
        title: "Setup placement",
        detail: "First setup settlement prompt.",
        defaultActorID: host,
        state: makeInitialSetupState()
    )

    private static let setupRoadPlacement = UXTestFixture(
        id: setupRoadPlacementID,
        title: "Setup road placement",
        detail: "Connected-road prompt after the first settlement.",
        defaultActorID: host,
        state: makeSetupRoadPlacementState()
    )

    private static let secondSettlement = UXTestFixture(
        id: secondSettlementID,
        title: "Second settlement",
        detail: "Last player in the second round, before choosing starting resources.",
        defaultActorID: host,
        state: makeSetupHandoffState(stopBeforeLastPair: true)
    )

    private static let setupHandoff = UXTestFixture(
        id: setupHandoffID,
        title: "Setup handoff",
        detail: "Authoritative first-turn state after all setup placements.",
        defaultActorID: host,
        state: makeSetupHandoffState()
    )

    private static let turnNeedsRoll = UXTestFixture(
        id: turnNeedsRollID,
        title: "Turn needs roll",
        detail: "Current player before rolling.",
        defaultActorID: host,
        state: makeTurnFixture(
            rev: 8,
            currentPlayer: host,
            turnState: TurnStateV1(step: .needsRoll, lastRoll: nil)
        )
    )

    private static let turnNeedsRollOnly = UXTestFixture(
        id: turnNeedsRollOnlyID,
        title: "Turn needs roll only",
        detail: "Current player before rolling without playable Development Cards.",
        defaultActorID: host,
        state: makeTurnFixture(
            rev: 8,
            currentPlayer: host,
            devCardsByPlayer: [:],
            newDevCardsByPlayer: [:],
            turnState: TurnStateV1(step: .needsRoll, lastRoll: nil)
        )
    )

    private static let turnAfterRoll = UXTestFixture(
        id: "turn-after-roll",
        title: "Turn after roll",
        detail: "Main gameplay surface with hand, actions, opponents, and board.",
        defaultActorID: host,
        state: makeTurnFixture(
            rev: 9,
            currentPlayer: host,
            lastTurnRecap: TurnRecapV1(
                actor: alice,
                startRev: 5,
                endRev: 8,
                rollTotal: 6,
                actions: [.buildRoad, .endTurn]
            ),
            turnState: TurnStateV1(
                step: .afterRoll,
                lastRoll: DiceRollV1(d1: 3, d2: 5)
            )
        )
    )

    private static let devDrawHelp = UXTestFixture(
        id: "dev-draw-help",
        title: "Development Card tips",
        detail: "All five Dev card tips, including a second Knight to check that its tip stays dismissed.",
        defaultActorID: host,
        state: makeState(
            rev: 9, phase: .turn,
            resourcesByPlayer: defaultResources.merging([
                host: ResourceHandV1(wood: 2, brick: 2, sheep: 6, wheat: 6, ore: 6)
            ]) { _, hand in hand },
            devDeck: [.knight, .knight, .monopoly, .victoryPoint, .yearOfPlenty, .roadBuilding],
            devCardsByPlayer: [:], newDevCardsByPlayer: [:],
            knightsPlayedByPlayer: [:], largestArmyOwner: nil, largestArmySize: 0,
            longestRoadOwner: nil, longestRoadLength: 0,
            turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 3, d2: 5))
        )
    )

    private static let devPurchaseCadence = UXTestFixture(
        id: "dev-purchase-cadence",
        title: "Dev purchase cadence",
        detail: "Two Knights followed by Monopoly for repeated purchase teaching and owned-card counts.",
        defaultActorID: host,
        state: makeState(
            rev: 9,
            phase: .turn,
            // Core draws deck.first. Keep two equal draws before the next unseen type.
            devDeck: [.knight, .knight, .monopoly, .roadBuilding, .yearOfPlenty, .victoryPoint],
            turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 3, d2: 5))
        )
    )

    private static let mixedNewDevCards = UXTestFixture(
        id: "mixed-new-dev-cards",
        title: "Two different new Dev Cards",
        detail: "Owned spread after buying one Knight and one Monopoly this turn.",
        defaultActorID: host,
        state: makeState(
            rev: 11,
            phase: .turn,
            newDevCardsByPlayer: [host: DevCardInventoryV1(knight: 1, monopoly: 1, victoryPoint: 1)],
            turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 3, d2: 5))
        )
    )

    private static let newKnight = UXTestFixture(
        id: "preview-dev-timing-knight",
        title: "Preview new Knight",
        detail: "New action card timing tutorial; no purchase or play is sent.",
        defaultActorID: host,
        state: makeTurnFixture(
            rev: 10,
            currentPlayer: host,
            devCardsByPlayer: [:],
            newDevCardsByPlayer: [host: DevCardInventoryV1(knight: 1)],
            turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 3, d2: 5))
        )
    )

    private static let newVictoryPoint = UXTestFixture(
        id: "preview-dev-timing-vp",
        title: "Preview new Victory Point",
        detail: "Passive Victory Point tutorial; no reveal action.",
        defaultActorID: host,
        state: makeTurnFixture(
            rev: 10,
            currentPlayer: host,
            devCardsByPlayer: [:],
            newDevCardsByPlayer: [host: DevCardInventoryV1(victoryPoint: 1)],
            turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 3, d2: 5))
        )
    )

    private static let mixedBankSupply = UXTestFixture(
        id: "mixed-bank-supply",
        title: "Mixed Bank supply",
        detail: "High, medium, low and exhausted resource supply.",
        defaultActorID: host,
        state: makeState(
            rev: 9,
            phase: .turn,
            bankResources: ResourceHandV1(wood: 13, brick: 7, sheep: 1, wheat: 0, ore: 12),
            turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 3, d2: 5))
        )
    )

    private static let drawVote = UXTestFixture(
        id: drawVoteID,
        title: "Draw vote",
        detail: "Active draw proposal awaiting another player's vote.",
        defaultActorID: alice,
        state: makeDrawVoteState()
    )

    private static let buildBowlAffordable = UXTestFixture(
        id: "build-bowl-affordable",
        title: "Available builds",
        detail: "Road and City affordable; no sheep for Settlement. Reference retains every cost.",
        defaultActorID: host,
        state: makeTurnFixture(
            rev: 9, currentPlayer: host,
            resourcesByPlayer: [
                host: ResourceHandV1(wood: 3, brick: 3, sheep: 0, wheat: 2, ore: 3),
                alice: ResourceHandV1(wood: 1, brick: 2, sheep: 3, wheat: 1, ore: 1),
                ben: ResourceHandV1(wood: 2, brick: 1, sheep: 1, wheat: 3)
            ],
            largestArmyOwner: nil, largestArmySize: 0,
            longestRoadOwner: nil, longestRoadLength: 0,
            turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 3, d2: 5))
        )
    )

    private static let ownershipPreview: UXTestFixture = {
        let owners = [host, alice, ben, "jules"]
        let graph = StandardBoardTopologyV1.standard()
        var roads = defaultRoads
        var settlements = defaultSettlements
        // Synthetic layout only. Place two approaches at a shared empty junction.
        let occupied = Set(settlements.keys).union(defaultCities.keys)
        func vacant(_ node: NodeID) -> Bool {
            !occupied.contains(node) && !graph.edges.contains { edge in
                (edge.a == node && occupied.contains(edge.b)) || (edge.b == node && occupied.contains(edge.a))
            }
        }
        for tile in graph.tiles.reversed() {
            let nodes = tile.nodes
            guard nodes.count == 6, vacant(nodes[0]), vacant(nodes[2]),
                  !occupied.contains(nodes[1]) else { continue }
            let indices = graph.edges.indices.filter { index in
                let edge = graph.edges[index]
                return (edge.a == nodes[1] && (edge.b == nodes[0] || edge.b == nodes[2]))
                    || (edge.b == nodes[1] && (edge.a == nodes[0] || edge.a == nodes[2]))
            }
            guard indices.count == 2, indices.allSatisfy({ roads[$0] == nil }) else { continue }
            for index in indices {
                let edge = graph.edges[index]
                let outer = edge.a == nodes[1] ? edge.b : edge.a
                let owner = outer == nodes[0] ? "jules" : alice
                roads[index] = owner
                settlements[outer] = owner
            }
            break
        }
        precondition(Set(roads.values) == Set(owners))
        return UXTestFixture(
            id: "ownership-preview", title: "Ownership cues", detail: "Compare adjacent pieces without hue.",
            defaultActorID: host,
            state: makeState(
                rev: 9, names: [host: "Kunal", alice: "Alex", ben: "Alex", "jules": "Jules"],
                roster: owners, phase: .turn, settlementsByNode: settlements, roadsByEdge: roads,
                turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 3, d2: 5))
            )
        )
    }()

    private static let bottomRosterFourPlayers = UXTestFixture(
        id: "bottom-roster-four-players",
        title: "Four-player table",
        detail: "Bottom-edge roster comparison with four public summaries.",
        defaultActorID: host,
        state: makeState(
            rev: 9, roster: [host, alice, ben, "jules"], phase: .turn,
            resourcesByPlayer: [
                host: ResourceHandV1(wood: 3, brick: 3, sheep: 0, wheat: 2, ore: 3),
                alice: ResourceHandV1(wood: 1, brick: 2, sheep: 3, wheat: 1, ore: 1),
                ben: ResourceHandV1(wood: 2, brick: 1, sheep: 1, wheat: 3),
                "jules": ResourceHandV1(wood: 1, brick: 1, sheep: 1, wheat: 1, ore: 1)
            ],
            largestArmyOwner: nil, largestArmySize: 0,
            longestRoadOwner: nil, longestRoadLength: 0,
            turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 3, d2: 5))
        )
    )

    private static let standingsStress = UXTestFixture(
        id: "standings-stress",
        title: "Standings stress",
        detail: "Synthetic score and name fit test, not a playable win.",
        defaultActorID: host,
        state: makeState(
            rev: 9, names: [host: "Kunal", alice: "alexander_17", ben: "alexander_27", "jules": "山田あかり"], roster: [host, alice, ben, "jules"], phase: .turn,
            resourcesByPlayer: [
                host: ResourceHandV1(wood: 3, brick: 3, sheep: 0, wheat: 2, ore: 3),
                alice: ResourceHandV1(wood: 1, brick: 2, sheep: 3, wheat: 1, ore: 1),
                ben: ResourceHandV1(wood: 2, brick: 1, sheep: 1, wheat: 3),
                "jules": ResourceHandV1(wood: 1, brick: 1, sheep: 1, wheat: 1, ore: 1)
            ],
            devCardsByPlayer: [host: DevCardInventoryV1(victoryPoint: 3), alice: DevCardInventoryV1(victoryPoint: 1)],
            newDevCardsByPlayer: [:],
            knightsPlayedByPlayer: [host: 3],
            largestArmyOwner: host, largestArmySize: 3,
            longestRoadOwner: host, longestRoadLength: 5,
            turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 3, d2: 5))
        )
    )

    private static let longUsernamePlayers = UXTestFixture(
        id: "long-username-players",
        title: "Long username table",
        detail: "Actual username truncation in four/six-seat previews.",
        defaultActorID: host,
        state: makeState(
            rev: 9, names: [host: "Kunal", alice: "LongestRoadEnjoyer", ben: "DefinitelyNotTheRobber", "jules": "brick_bandit"], roster: [host, alice, ben, "jules"], phase: .turn,
            resourcesByPlayer: [
                host: ResourceHandV1(wood: 3, brick: 3, sheep: 0, wheat: 2, ore: 3),
                alice: ResourceHandV1(wood: 1, brick: 2, sheep: 3, wheat: 1, ore: 1),
                ben: ResourceHandV1(wood: 2, brick: 1, sheep: 1, wheat: 3),
                "jules": ResourceHandV1(wood: 1, brick: 1, sheep: 1, wheat: 1, ore: 1)
            ],
            largestArmyOwner: nil, largestArmySize: 0,
            longestRoadOwner: nil, longestRoadLength: 0,
            turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 3, d2: 5))
        )
    )

    private static let endTurnAction = UXTestFixture(
        id: endTurnActionID,
        title: "End turn action",
        detail: "Canonical post-roll state with award fields matching the placed pieces.",
        defaultActorID: host,
        state: makeTurnFixture(
            rev: 9,
            currentPlayer: host,
            largestArmyOwner: nil,
            largestArmySize: 0,
            longestRoadOwner: nil,
            longestRoadLength: 0,
            turnState: TurnStateV1(
                step: .afterRoll,
                lastRoll: DiceRollV1(d1: 3, d2: 5)
            )
        )
    )

    private static let cityAtSettlementLimit: UXTestFixture = {
        let topology = StandardBoardTopologyV1.standard()
        var nodes: [NodeID] = []
        for node in 0..<topology.nodesCount where nodes.count < 6 {
            if Set(topology.nodes(adjacentTo: node)).isDisjoint(with: nodes) {
                nodes.append(node)
            }
        }
        precondition(nodes.count == 6)
        return UXTestFixture(
            id: cityAtSettlementLimitID,
            title: "City at settlement limit",
            detail: "Synthetic issue 58 boundary: five settlements and one city on board.",
            defaultActorID: host,
            state: makeTurnFixture(
                rev: 9,
                currentPlayer: host,
                devCardsByPlayer: [:],
                newDevCardsByPlayer: [:],
                settlementsByNode: Dictionary(uniqueKeysWithValues: nodes.prefix(5).map { ($0, host) }),
                citiesByNode: [nodes[5]: host],
                roadsByEdge: [:],
                knightsPlayedByPlayer: [:],
                largestArmyOwner: nil,
                largestArmySize: 0,
                longestRoadOwner: nil,
                longestRoadLength: 0,
                turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 3, d2: 5))
            )
        )
    }()

    // Use the stock fixture's nonadjacent sites. No road reaches a free settlement site.
    private static let blockedConstruction: UXTestFixture = {
        let nodes = cityAtSettlementLimit.state.settlementsByNode.keys.sorted()
        return UXTestFixture(
            id: "blocked-construction", title: "Construction limits",
            detail: "Synthetic four-city boundary with resources but no settlement site.",
            defaultActorID: host,
            state: makeState(
                rev: 12, phase: .turn, devCardsByPlayer: [:], newDevCardsByPlayer: [:],
                settlementsByNode: [:],
                citiesByNode: Dictionary(uniqueKeysWithValues: nodes.prefix(4).map { ($0, host) }),
                roadsByEdge: [:], knightsPlayedByPlayer: [:],
                largestArmyOwner: nil, largestArmySize: 0, longestRoadOwner: nil, longestRoadLength: 0,
                turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 3, d2: 5))
            )
        )
    }()

    private static let waitingOnAlice = UXTestFixture(
        id: waitingOnAliceID,
        title: "Waiting on another player",
        detail: "Read-only local view while another player owns the turn.",
        defaultActorID: host,
        state: makeTurnFixture(
            rev: 10,
            currentPlayer: alice,
            turnState: TurnStateV1(step: .needsRoll, lastRoll: nil)
        )
    )

    private static let waitingOnDiscard = UXTestFixture(
        id: waitingOnDiscardID,
        title: "Waiting on discard",
        detail: "Seven was rolled; Theo is the next ordered discarder while the local player waits.",
        defaultActorID: host,
        state: makeTurnFixture(
            rev: 11,
            currentPlayer: alice,
            resourcesByPlayer: [
                host: ResourceHandV1(wood: 2, brick: 1, sheep: 1, wheat: 1, ore: 1),
                alice: ResourceHandV1(wood: 2, brick: 1, sheep: 1, wheat: 1, ore: 1),
                ben: ResourceHandV1(wood: 3, brick: 2, sheep: 2, wheat: 1, ore: 1),
            ],
            turnState: TurnStateV1(
                step: .pendingDiscards,
                lastRoll: DiceRollV1(d1: 4, d2: 3),
                discardRequirementsByPlayer: [ben: 4]
            )
        )
    )

    private static func pendingDiscard(oddHand: Bool) -> UXTestFixture {
        UXTestFixture(
            id: oddHand ? "pending-discard-nine" : "pending-discard",
            title: oddHand ? "Nine-card discard" : "Pending discard",
            detail: "Seven was rolled; local player must discard.",
            defaultActorID: host,
            state: makeTurnFixture(
                rev: 11,
                currentPlayer: alice,
                resourcesByPlayer: [
                    host: ResourceHandV1(wood: oddHand ? 2 : 3, brick: 2, sheep: 2, wheat: 2, ore: 1),
                    alice: ResourceHandV1(wood: 2, brick: 1, sheep: 1, wheat: 1, ore: 1),
                    ben: ResourceHandV1(wood: 1, brick: 1, sheep: 1),
                ],
                turnState: TurnStateV1(
                    step: .pendingDiscards,
                    lastRoll: DiceRollV1(d1: 4, d2: 3),
                    discardRequirementsByPlayer: [host: oddHand ? 4 : 5]
                )
            )
        )
    }

    private static let robberMove = UXTestFixture(
        id: "robber-move",
        title: "Robber move",
        detail: "Current player must move the robber after a seven.",
        defaultActorID: host,
        state: makeTurnFixture(
            rev: 12,
            currentPlayer: host,
            turnState: TurnStateV1(
                step: .needsRobberMove,
                lastRoll: DiceRollV1(d1: 4, d2: 3)
            )
        )
    )

    private static let robberMoveAction = UXTestFixture(
        id: robberMoveActionID,
        title: "Robber move action",
        detail: "Canonical robber action state with award fields matching the placed pieces.",
        defaultActorID: host,
        state: makeTurnFixture(
            rev: 12,
            currentPlayer: host,
            largestArmyOwner: nil,
            largestArmySize: 0,
            longestRoadOwner: nil,
            longestRoadLength: 0,
            turnState: TurnStateV1(
                step: .needsRobberMove,
                lastRoll: DiceRollV1(d1: 4, d2: 3)
            )
        )
    )

    private static let robberVictim = UXTestFixture(
        id: robberVictimID,
        title: "Robber victim",
        detail: "The robber moved beside an opponent; the active player must choose a victim.",
        defaultActorID: host,
        state: {
            let state = robberMove.state
            for tileID in state.legalRobberMoveTiles(for: host) {
                guard let moved = try? apply(
                    intent: .moveRobber(tileID: tileID),
                    to: state,
                    actor: host
                ) else { continue }
                if moved.turnState?.step == .needsRobberSteal {
                    return moved
                }
            }
            preconditionFailure("Robber victim fixture requires a destination beside an opponent.")
        }()
    )

    private static let robberVictimAction = UXTestFixture(
        id: robberVictimActionID,
        title: "Robber victim action",
        detail: "Canonical adjacent-victim action state derived through the rules engine.",
        defaultActorID: host,
        state: {
            let state = robberMoveAction.state
            for tileID in state.legalRobberMoveTiles(for: host) {
                guard let moved = try? apply(
                    intent: .moveRobber(tileID: tileID),
                    to: state,
                    actor: host
                ) else { continue }
                if moved.turnState?.step == .needsRobberSteal {
                    return moved
                }
            }
            preconditionFailure("Robber victim action fixture requires a destination beside an opponent.")
        }()
    )

    private static let tradeOffer = UXTestFixture(
        id: "trade-offer",
        title: "Trade offer received",
        detail: "Local player can review another player's offer.",
        defaultActorID: host,
        state: {
            let offer = TradeOfferV1(
                offerHash: "ux-trade-offer-1",
                proposer: alice,
                give: ResourceHandV1(sheep: 2),
                receive: ResourceHandV1(ore: 1),
                recipients: [host, ben],
                createdRev: 13
            )
            return makeTurnFixture(
                rev: 13,
                currentPlayer: alice,
                activeTradeOffer: offer,
                tradeResponses: [
                    TradeResponseV1(
                        respondingPlayer: ben,
                        offerHash: offer.offerHash,
                        kind: .counter,
                        respondedAtRev: 14,
                        counterGive: ResourceHandV1(wheat: 1),
                        counterReceive: ResourceHandV1(brick: 1)
                    )
                ],
                turnState: TurnStateV1(
                    step: .afterRoll,
                    lastRoll: DiceRollV1(d1: 2, d2: 4)
                )
            )
        }()
    )

    private static let multiTypeTradeOffer = UXTestFixture(
        id: multiTypeTradeOfferID,
        title: "Multi-type trade offer received",
        detail: "Local player can review an offer containing several resource types on both sides.",
        defaultActorID: host,
        state: {
            let offer = TradeOfferV1(
                offerHash: "ux-trade-offer-multi-1",
                proposer: alice,
                give: ResourceHandV1(wood: 1, sheep: 2, wheat: 1),
                receive: ResourceHandV1(brick: 2, ore: 1),
                recipients: [host, ben],
                createdRev: 15
            )
            return makeTurnFixture(
                rev: 15,
                currentPlayer: alice,
                activeTradeOffer: offer,
                turnState: TurnStateV1(
                    step: .afterRoll,
                    lastRoll: DiceRollV1(d1: 3, d2: 3)
                )
            )
        }()
    )

    private static let victoryAction = UXTestFixture(
        id: victoryActionID,
        title: "Victory action",
        detail: "Reveal the final Victory Point through the live Hand control to end the game.",
        defaultActorID: host,
        state: makeTurnFixture(
            rev: 17,
            currentPlayer: host,
            devCardsByPlayer: [
                host: DevCardInventoryV1(victoryPoint: 1),
                alice: .zero,
                ben: .zero,
            ],
            newDevCardsByPlayer: [:],
            revealedVictoryPointsByPlayer: [host: 4],
            settlementsByNode: defaultSettlements,
            citiesByNode: defaultCities,
            roadsByEdge: defaultRoads,
            knightsPlayedByPlayer: [host: 3, alice: 1],
            largestArmyOwner: host,
            largestArmySize: 3,
            longestRoadOwner: nil,
            longestRoadLength: 0,
            turnState: TurnStateV1(
                step: .afterRoll,
                lastRoll: DiceRollV1(d1: 5, d2: 3)
            )
        )
    )

    private static let gameOver = UXTestFixture(
        id: "game-over",
        title: "Game over",
        detail: "Winner, final score, and recap surface.",
        defaultActorID: host,
        state: makeTurnFixture(
            rev: 18,
            currentPlayer: host,
            phase: .gameOver,
            devCardsByPlayer: [
                host: DevCardInventoryV1(knight: 1, monopoly: 1, yearOfPlenty: 1, roadBuilding: 1),
                alice: DevCardInventoryV1(knight: 1),
            ],
            newDevCardsByPlayer: [:],
            revealedVictoryPointsByPlayer: [host: 5],
            auditLog: [
                AuditEntryV1(rev: 7, actor: host, action: .playKnight),
                AuditEntryV1(rev: 15, actor: host, action: .playRoadBuilding),
                AuditEntryV1(rev: 18, actor: host, action: .revealVictoryPoint),
            ],
            settlementsByNode: defaultSettlements,
            citiesByNode: defaultCities,
            roadsByEdge: defaultRoads,
            knightsPlayedByPlayer: [host: 3, alice: 1],
            largestArmyOwner: host,
            largestArmySize: 3,
            longestRoadOwner: nil,
            longestRoadLength: 0,
            winnerPlayer: host,
            winningVictoryPoints: 10,
            lastTurnRecap: TurnRecapV1(
                actor: host,
                startRev: 15,
                endRev: 18,
                rollTotal: 8,
                actions: [.rollDice, .buildCity, .endTurn]
            ),
            turnState: nil
        )
    )

    private static func makeTurnFixture(
        rev: Int,
        currentPlayer: String,
        phase: PhaseV1 = .turn,
        resourcesByPlayer: [String: ResourceHandV1] = defaultResources,
        devCardsByPlayer: [String: DevCardInventoryV1] = defaultDevCardsByPlayer,
        newDevCardsByPlayer: [String: DevCardInventoryV1] = defaultNewDevCardsByPlayer,
        revealedVictoryPointsByPlayer: [String: Int] = [:],
        auditLog: [AuditEntryV1] = [],
        activeTradeOffer: TradeOfferV1? = nil,
        tradeResponses: [TradeResponseV1] = [],
        settlementsByNode: [NodeID: String] = defaultSettlements,
        citiesByNode: [NodeID: String] = defaultCities,
        roadsByEdge: [EdgeID: String] = defaultRoads,
        knightsPlayedByPlayer: [String: Int] = [host: 2, alice: 1],
        largestArmyOwner: String? = host,
        largestArmySize: Int = 2,
        longestRoadOwner: String? = alice,
        longestRoadLength: Int = 5,
        winnerPlayer: String? = nil,
        winningVictoryPoints: Int = 0,
        lastTurnRecap: TurnRecapV1? = nil,
        turnState: TurnStateV1?
    ) -> CoreGameStateV1 {
        makeState(
            rev: rev,
            currentPlayer: currentPlayer,
            phase: phase,
            resourcesByPlayer: resourcesByPlayer,
            devCardsByPlayer: devCardsByPlayer,
            newDevCardsByPlayer: newDevCardsByPlayer,
            revealedVictoryPointsByPlayer: revealedVictoryPointsByPlayer,
            auditLog: auditLog,
            activeTradeOffer: activeTradeOffer,
            tradeResponses: tradeResponses,
            settlementsByNode: settlementsByNode,
            citiesByNode: citiesByNode,
            roadsByEdge: roadsByEdge,
            knightsPlayedByPlayer: knightsPlayedByPlayer,
            largestArmyOwner: largestArmyOwner,
            largestArmySize: largestArmySize,
            longestRoadOwner: longestRoadOwner,
            longestRoadLength: longestRoadLength,
            winnerPlayer: winnerPlayer,
            winningVictoryPoints: winningVictoryPoints,
            lastTurnRecap: lastTurnRecap,
            turnState: turnState
        )
    }

    private static func makeCleanLobbyState(
        roster: [String], revision: Int, edition: HouseEditionV1? = nil,
        gameID: String? = nil, previewNames: [String: String]? = nil
    ) -> CoreGameStateV1 {
        CoreGameStateV1(gameId: gameID ?? (edition == nil ? "ux-single-device-game" : "ux-5896"), rev: revision,
            prevHash: revision > 0 ? "ux-prev-\(revision - 1)" : nil, stateHash: "",
            roster: roster, currentPlayer: roster[0],
            playerDisplayNamesByPlayer: previewNames ?? displayNames.filter { roster.contains($0.key) },
            phase: .lobby, seed: nil, diceRngState: nil,
            resourcesByPlayer: Dictionary(uniqueKeysWithValues: roster.map { ($0, .zero) }),
            boardRules: edition.map { BoardRulesV1(strategy: .noRedAdjacentV1, edition: $0) })
            .rehashed()
    }

    private static func makeState(
        rev: Int,
        names: [String: String]? = nil,
        roster: [String] = roster,
        currentPlayer: String = host,
        phase: PhaseV1,
        seed: UInt64? = 9_001,
        diceRngState: UInt64? = 9_002,
        robberRngState: UInt64? = 9_003,
        resourcesByPlayer: [String: ResourceHandV1] = defaultResources,
        bankResources: ResourceHandV1 = fullBank,
        devDeck: [DevCardV1] = devDeck,
        devCardsByPlayer: [String: DevCardInventoryV1] = defaultDevCardsByPlayer,
        newDevCardsByPlayer: [String: DevCardInventoryV1] = defaultNewDevCardsByPlayer,
        revealedVictoryPointsByPlayer: [String: Int] = [:],
        devCardActionPlayedThisTurn: Bool = false,
        auditLog: [AuditEntryV1] = [],
        activeTradeOffer: TradeOfferV1? = nil,
        tradeResponses: [TradeResponseV1] = [],
        settlementsByNode: [NodeID: String] = defaultSettlements,
        citiesByNode: [NodeID: String] = defaultCities,
        roadsByEdge: [EdgeID: String] = defaultRoads,
        boardRules: BoardRulesV1? = boardRules,
        board: BoardSetupV1? = board,
        setupState: SetupStateV1? = nil,
        knightsPlayedByPlayer: [String: Int] = [host: 2, alice: 1],
        largestArmyOwner: String? = host,
        largestArmySize: Int = 2,
        longestRoadOwner: String? = alice,
        longestRoadLength: Int = 5,
        winnerPlayer: String? = nil,
        winningVictoryPoints: Int = 0,
        lastTurnRecap: TurnRecapV1? = nil,
        turnState: TurnStateV1? = nil
    ) -> CoreGameStateV1 {
        CoreGameStateV1(
            gameId: "ux-single-device-game",
            rev: rev,
            prevHash: rev > 0 ? "ux-prev-\(rev - 1)" : nil,
            stateHash: "",
            roster: roster,
            currentPlayer: currentPlayer,
            playerDisplayNamesByPlayer: (names ?? displayNames).filter { roster.contains($0.key) },
            phase: phase,
            seed: seed,
            diceRngState: diceRngState,
            robberRngState: robberRngState,
            resourcesByPlayer: resourcesByPlayer,
            bankResources: bankResources,
            devDeck: devDeck,
            devCardsByPlayer: devCardsByPlayer,
            newDevCardsByPlayer: newDevCardsByPlayer,
            revealedVictoryPointsByPlayer: revealedVictoryPointsByPlayer,
            devCardActionPlayedThisTurn: devCardActionPlayedThisTurn,
            knightsPlayedByPlayer: knightsPlayedByPlayer,
            largestArmyOwner: largestArmyOwner,
            largestArmySize: largestArmySize,
            longestRoadOwner: longestRoadOwner,
            longestRoadLength: longestRoadLength,
            winnerPlayer: winnerPlayer,
            winningVictoryPoints: winningVictoryPoints,
            auditLog: auditLog,
            lastTurnRecap: lastTurnRecap,
            activeTradeOffer: activeTradeOffer,
            tradeResponses: tradeResponses,
            settlementsByNode: settlementsByNode,
            citiesByNode: citiesByNode,
            roadsByEdge: roadsByEdge,
            boardRules: boardRules,
            board: board,
            setupState: setupState,
            turnState: turnState
        ).rehashed()
    }

    private static func makeInitialSetupState() -> CoreGameStateV1 {
        makeState(
            rev: 3,
            currentPlayer: host,
            phase: .setup,
            resourcesByPlayer: Dictionary(
                uniqueKeysWithValues: roster.map { ($0, ResourceHandV1.zero) }
            ),
            devCardsByPlayer: [:],
            newDevCardsByPlayer: [:],
            settlementsByNode: [:],
            citiesByNode: [:],
            roadsByEdge: [:],
            setupState: initializeSetupState(roster: roster),
            knightsPlayedByPlayer: [:],
            largestArmyOwner: nil,
            largestArmySize: 0,
            longestRoadOwner: nil,
            longestRoadLength: 0
        )
    }

    private static func makeTerminalReviewState(draw: Bool) -> CoreGameStateV1 {
        do {
            if draw {
                var state = makeDrawVoteState()
                for actor in [alice, ben] {
                    state = try apply(intent: .voteDraw(approve: true, anchoredTo: state), to: state, actor: actor)
                }
                return state
            }
            let state = turnAfterRoll.state
            return try apply(intent: .endGame(anchoredTo: state), to: state, actor: host)
        } catch {
            preconditionFailure("Unable to build terminal review fixture: \(error)")
        }
    }

    private static func makeDrawVoteState() -> CoreGameStateV1 {
        let state = makeTurnFixture(
            rev: 9,
            currentPlayer: host,
            turnState: TurnStateV1(
                step: .afterRoll,
                lastRoll: DiceRollV1(d1: 3, d2: 5)
            )
        )
        do {
            return try apply(
                intent: .proposeDraw(anchoredTo: state),
                to: state,
                actor: host
            )
        } catch {
            preconditionFailure("Unable to build draw-vote fixture: \(error)")
        }
    }

    private static func reidentified(
        _ state: CoreGameStateV1,
        gameId: String
    ) -> CoreGameStateV1 {
        CoreGameStateV1(
            gameId: gameId,
            rev: state.rev,
            prevHash: state.prevHash,
            stateHash: "",
            roster: state.roster,
            currentPlayer: state.currentPlayer,
            playerDisplayNamesByPlayer: state.playerDisplayNamesByPlayer,
            phase: state.phase,
            seed: state.seed,
            diceRngState: state.diceRngState,
            robberRngState: state.robberRngState,
            resourcesByPlayer: state.resourcesByPlayer,
            bankResources: state.bankResources,
            devDeck: state.devDeck,
            devCardsByPlayer: state.devCardsByPlayer,
            newDevCardsByPlayer: state.newDevCardsByPlayer,
            revealedVictoryPointsByPlayer: state.revealedVictoryPointsByPlayer,
            devCardActionPlayedThisTurn: state.devCardActionPlayedThisTurn,
            knightsPlayedByPlayer: state.knightsPlayedByPlayer,
            largestArmyOwner: state.largestArmyOwner,
            largestArmySize: state.largestArmySize,
            longestRoadOwner: state.longestRoadOwner,
            longestRoadLength: state.longestRoadLength,
            winnerPlayer: state.winnerPlayer,
            winningVictoryPoints: state.winningVictoryPoints,
            gameResult: state.gameResult,
            auditLog: state.auditLog,
            lastTurnRecap: state.lastTurnRecap,
            activeTradeOffer: state.activeTradeOffer,
            tradeResponses: state.tradeResponses,
            settlementsByNode: state.settlementsByNode,
            citiesByNode: state.citiesByNode,
            roadsByEdge: state.roadsByEdge,
            boardRules: state.boardRules,
            board: state.board,
            setupState: state.setupState,
            turnState: state.turnState
        ).rehashed()
    }

    private static func makeSetupRoadPlacementState() -> CoreGameStateV1 {
        let state = makeInitialSetupState()
        guard let node = state.legalSetupSettlementNodes(for: host).first else {
            preconditionFailure("Setup fixture requires a legal first settlement.")
        }
        do {
            return try apply(intent: .placeSetupSettlement(node: node), to: state, actor: host)
        } catch {
            preconditionFailure("Unable to build setup road fixture: \(error)")
        }
    }

    private static func makeSetupHandoffState(stopBeforeLastPair: Bool = false) -> CoreGameStateV1 {
        var state = makeInitialSetupState()

        do {
            while state.phase == .setup {
                guard let setupState = state.setupState else {
                    preconditionFailure("Setup fixture lost setup state before handoff.")
                }
                let actor = state.currentPlayer
                switch setupState.step {
                case .placeSettlement:
                    if stopBeforeLastPair, setupState.turnIndex == setupState.order.count - 1 {
                        return state
                    }
                    guard let node = state.legalSetupSettlementNodes(for: actor).first else {
                        preconditionFailure("Setup fixture requires a legal settlement for \(actor).")
                    }
                    state = try apply(intent: .placeSetupSettlement(node: node), to: state, actor: actor)
                case .placeRoad:
                    guard let edge = state.legalSetupRoadEdges(for: actor).first else {
                        preconditionFailure("Setup fixture requires a legal road for \(actor).")
                    }
                    state = try apply(intent: .placeSetupRoad(edge: edge), to: state, actor: actor)
                case .done:
                    preconditionFailure("Setup fixture reached an unpublishable done step.")
                }
            }
        } catch {
            preconditionFailure("Unable to build setup handoff fixture: \(error)")
        }

        return state
    }

    private static let defaultResources = [
        host: ResourceHandV1(wood: 5, brick: 5, sheep: 5, wheat: 5, ore: 5),
        alice: ResourceHandV1(wood: 1, brick: 2, sheep: 3, wheat: 1, ore: 1),
        ben: ResourceHandV1(wood: 2, brick: 1, sheep: 1, wheat: 3),
    ]

    private static let defaultDevCardsByPlayer = [
        host: DevCardInventoryV1(
            knight: 1,
            monopoly: 1,
            yearOfPlenty: 1,
            roadBuilding: 1,
            victoryPoint: 1
        ),
        alice: DevCardInventoryV1(knight: 1),
    ]

    private static let defaultNewDevCardsByPlayer = [
        host: DevCardInventoryV1(victoryPoint: 1),
    ]

    /// The shared DEBUG table is intentionally produced through the Core reducer.
    /// This prevents visual fixtures from inventing disconnected roads or buildings
    /// that could never occur in a real game.
    private static let defaultPositionState: CoreGameStateV1 = {
        let completedSetup = makeSetupHandoffState()
        let buildReady = makeState(
            rev: completedSetup.rev,
            currentPlayer: host,
            phase: .turn,
            settlementsByNode: completedSetup.settlementsByNode,
            citiesByNode: completedSetup.citiesByNode,
            roadsByEdge: completedSetup.roadsByEdge,
            largestArmyOwner: nil,
            largestArmySize: 0,
            longestRoadOwner: nil,
            longestRoadLength: 0,
            turnState: TurnStateV1(
                step: .afterRoll,
                lastRoll: DiceRollV1(d1: 3, d2: 5)
            )
        )

        for edgeID in buildReady.legalBuildRoadEdges(for: host) {
            guard let withRoad = try? apply(
                intent: .buildRoad(edgeID: edgeID),
                to: buildReady,
                actor: host
            ),
            !withRoad.legalBuildSettlementNodes(for: host).isEmpty,
            let cityNode = withRoad.legalBuildCityNodes(for: host).first,
            let withCity = try? apply(
                intent: .buildCity(nodeID: cityNode),
                to: withRoad,
                actor: host
            )
            else { continue }

            return withCity
        }

        preconditionFailure("UX fixture requires a reducer-derived road and city position.")
    }()

    private static let defaultSettlements = defaultPositionState.settlementsByNode
    private static let defaultCities = defaultPositionState.citiesByNode
    private static let defaultRoads = defaultPositionState.roadsByEdge

}
#endif
