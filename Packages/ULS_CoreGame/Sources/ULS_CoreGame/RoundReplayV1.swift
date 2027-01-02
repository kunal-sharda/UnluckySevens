import Foundation

extension CoreGameStateV1 {
    // A new turn log opts in. An old publisher can drop the optional arguments at
    // any time, leaving a legacy log that still uses snapshot reconstruction.
    func appendingReplayEvent(_ event: AuditEntryV1, intent: TurnIntentV1) -> [AuditEntryV1] {
        var log = auditLog
        var next = event
        if log.isEmpty || log.last?.replayV1 != nil {
            // A choice outside the byte format (e.g. an oversized trade request)
            // leaves this row unreplayable without opting later turns out.
            next.replayV1 = intent.replayArguments(roster: roster) ?? []
        }
        log.append(next)

        // Keep the current turn and each other active player's latest turn.
        // Count end-turn boundaries, not actors (discards and replies are off-turn).
        var turns = activePlayers.count
        let floor = max(0, log.count - 64)
        var start = log.count - 1
        while start > floor {
            if log[start - 1].action == .endTurn {
                turns -= 1
                if turns <= 0 { break }
            }
            start -= 1
        }
        for i in 0..<start where log[i].replayV1 != nil { log[i].replayV1 = nil }
        return log
    }
}

// Stable wire order. Never encode a hand snapshot, drawn card, stolen card,
// recipient identifier or offer hash. The reducer derives outcomes from the anchor.
private let replayResources: [ResourceV1] = [.wood, .brick, .sheep, .wheat, .ore]

extension TurnIntentV1 {
    func replayArguments(roster: [String]) -> [UInt8]? {
        func player(_ id: String) -> Int { roster.firstIndex(of: id) ?? -1 }
        func resource(_ value: ResourceV1) -> Int { replayResources.firstIndex(of: value) ?? -1 }
        func hand(_ value: ResourceHandV1) -> [Int] { replayResources.map { value.count(for: $0) } }
        let values: [Int]
        switch self {
        case .rollDice, .endTurn, .buyDevCard, .revealVictoryPoint, .acceptTrade, .declineTrade:
            values = []
        case let .submitDiscard(_, discarded): values = hand(discarded)
        case let .moveRobber(id), let .buildRoad(id), let .buildSettlement(id), let .buildCity(id):
            values = [id]
        case let .selectStealVictim(victim): values = [player(victim)]
        case let .proposeTrade(give, receive, recipients):
            values = hand(give) + hand(receive) + recipients.map(player)
        case let .counterTrade(_, _, give, receive), let .maritimeTrade(give, receive):
            values = hand(give) + hand(receive)
        case let .playKnight(tile, victim): values = [tile] + (victim.map { [player($0)] } ?? [])
        case let .playMonopoly(kind): values = [resource(kind)]
        case let .playYearOfPlenty(first, second): values = [resource(first), resource(second)]
        case let .playRoadBuilding(first, second): values = [first, second]
        }
        guard values.count <= 13, values.allSatisfy({ UInt8(exactly: $0) != nil }) else { return nil }
        return values.map { UInt8($0) }
    }
}

extension AuditEntryV1 {
    // Untrusted hints. Only catchUpPath may use them, after checking the audit
    // sequence and subject to exact canonical replay of the delivered snapshot.
    func replayIntent(in state: CoreGameStateV1) -> TurnIntentV1? {
        guard let replayV1, replayV1.count <= 13 else { return nil }
        let args = replayV1.map(Int.init)
        let roster = state.roster
        func hand(_ i: Int) -> ResourceHandV1 {
            ResourceHandV1(wood: args[i], brick: args[i + 1], sheep: args[i + 2], wheat: args[i + 3], ore: args[i + 4])
        }
        switch (action, args.count) {
        case (.rollDice, 0): return .rollDice
        case (.endTurn, 0): return .endTurn
        case (.buyDevCard, 0): return .buyDevCard
        case (.revealVictoryPoint, 0): return .revealVictoryPoint
        case (.submitDiscard, 5): return .submitDiscard(player: actor, discarded: hand(0))
        case (.moveRobber, 1): return .moveRobber(tileID: args[0])
        case (.buildRoad, 1): return .buildRoad(edgeID: args[0])
        case (.buildSettlement, 1): return .buildSettlement(nodeID: args[0])
        case (.buildCity, 1): return .buildCity(nodeID: args[0])
        case (.selectStealVictim, 1) where roster.indices.contains(args[0]):
            return .selectStealVictim(victimPlayer: roster[args[0]])
        case (.proposeTrade, 11...13):
            let recipients = args.dropFirst(10)
            guard recipients.allSatisfy(roster.indices.contains) else { return nil }
            return .proposeTrade(give: hand(0), receive: hand(5), recipients: recipients.map { roster[$0] })
        case (.acceptTrade, 0), (.declineTrade, 0), (.counterTrade, 10):
            guard let hash = state.activeTradeOffer?.offerHash else { return nil }
            if action == .acceptTrade { return .acceptTrade(acceptingPlayer: actor, offerHash: hash) }
            if action == .declineTrade { return .declineTrade(decliningPlayer: actor, offerHash: hash) }
            return .counterTrade(counteringPlayer: actor, offerHash: hash, give: hand(0), receive: hand(5))
        case (.maritimeTrade, 10): return .maritimeTrade(give: hand(0), receive: hand(5))
        case (.playKnight, 1): return .playKnight(tileID: args[0], victimPlayer: nil)
        case (.playKnight, 2) where roster.indices.contains(args[1]):
            return .playKnight(tileID: args[0], victimPlayer: roster[args[1]])
        case (.playMonopoly, 1) where replayResources.indices.contains(args[0]):
            return .playMonopoly(resource: replayResources[args[0]])
        case (.playYearOfPlenty, 2) where args.allSatisfy(replayResources.indices.contains):
            return .playYearOfPlenty(first: replayResources[args[0]], second: replayResources[args[1]])
        case (.playRoadBuilding, 2): return .playRoadBuilding(firstEdgeID: args[0], secondEdgeID: args[1])
        default: return nil
        }
    }
}
