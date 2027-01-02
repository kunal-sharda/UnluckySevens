import Foundation

public struct ProductionReceiptV1: Codable, Equatable {
    public let revision: Int
    public let roller: String
    public let roll: DiceRollV1
    public let gains: ResourceHandV1
    public let blockedByRobber: Bool
    public let bankShortage: Bool
}

public extension CoreGameStateV1 {
    /// Attributes only a verified roll transition. Never interprets trade, steal or discard deltas as production.
    func productionReceipt(from previous: CoreGameStateV1, for viewer: String) -> ProductionReceiptV1? {
        guard previous.roster.contains(viewer), !previous.resignedPlayers.contains(viewer),
              previous.gameId == gameId, rev == previous.rev + 1,
              previous.turnState?.step == .needsRoll,
              let expected = try? apply(intent: .rollDice, to: previous, actor: previous.currentPlayer),
              expected == self, let roll = turnState?.lastRoll else { return nil }
        let total = roll.d1 + roll.d2
        let before = previous.resourcesByPlayer[viewer] ?? .zero
        let after = resourcesByPlayer[viewer] ?? .zero
        let resources: [ResourceV1] = [.wood, .brick, .sheep, .wheat, .ore]
        var gains = ResourceHandV1.zero
        for resource in resources {
            gains = gains.adding(max(0, after.count(for: resource) - before.count(for: resource)), for: resource)
        }
        guard total != 7, let board = previous.board else { return nil }
        // Use the production allocator for both counterfactuals so all payout rules stay in one place.
        let ampleBank = ResourceHandV1(wood: 1_000, brick: 1_000, sheep: 1_000, wheat: 1_000, ore: 1_000)
        func potential(_ board: BoardSetupV1) -> ResourceHandV1 {
            applyProductionPayout(
                rollTotal: total, board: board,
                settlementsByNode: previous.settlementsByNode, citiesByNode: previous.citiesByNode,
                resourcesByPlayer: previous.resourcesByPlayer, bankResources: ampleBank,
                eligiblePlayers: Set(previous.activePlayers)
            ).resourcesByPlayer[viewer] ?? before
        }
        let unblockedBoard = BoardSetupV1(
            resourcesByTile: board.resourcesByTile, numbersByTile: board.numbersByTile,
            portsByIndex: board.portsByIndex, robberTile: -1,
            generator: board.generator, boardHash: board.boardHash
        )
        let withRobber = potential(board)
        let withoutRobber = potential(unblockedBoard)
        return ProductionReceiptV1(
            revision: rev, roller: previous.currentPlayer, roll: roll, gains: gains,
            blockedByRobber: resources.contains { withoutRobber.count(for: $0) > withRobber.count(for: $0) },
            bankShortage: resources.contains { withRobber.count(for: $0) > after.count(for: $0) }
        )
    }
}

public extension CoreGameStateV1 {
    /// Recover omitted messages only when the reducer reproduces the entire
    /// delivered snapshot, including its chain of predecessor hashes.
    func catchUpPath(from previous: Self) -> [Self]? {
        guard previous.gameId == gameId, rev > previous.rev, rev - previous.rev <= 64 else { return nil }
        if previous.rev + 1 == rev, prevHash == previous.stateHash { return [self] }
        let entries = auditLog.filter { $0.rev > previous.rev }
        guard entries.count == rev - previous.rev else { return nil }
        // Bound total reducer work across all branches, including unsuccessful ones.
        var remainingAttempts = 128
        var path: [Self] = []
        func recover(from cursor: Self) -> Bool {
            guard path.count < entries.count else { return cursor == self }
            let entry = entries[path.count]
            guard entry.rev == cursor.rev + 1 else { return false }
            if entry.rev == rev, cursor.stateHash != prevHash { return false }
            for intent in catchUpIntents(for: entry, from: cursor) {
                guard remainingAttempts > 0 else { return false }
                remainingAttempts -= 1
                guard let next = try? apply(intent: intent, to: cursor, actor: entry.actor),
                      next.auditLog.last == entry else { continue }
                path.append(next)
                if recover(from: next) { return true }
                path.removeLast()
            }
            return false
        }
        return recover(from: previous) ? path : nil
    }

    private func catchUpIntents(for entry: AuditEntryV1, from cursor: Self) -> [TurnIntentV1] {
        if let intent = entry.replayIntent(in: cursor) { return [intent] }
        func additions(_ old: [Int: String], _ new: [Int: String]) -> [Int] {
            new.keys.filter { new[$0] == entry.actor && old[$0] == nil }.sorted()
        }
        switch entry.action {
        case .rollDice: return [.rollDice]
        case .endTurn: return [.endTurn]
        case .buyDevCard: return [.buyDevCard]
        case .buildRoad:
            return additions(cursor.roadsByEdge, roadsByEdge).map { .buildRoad(edgeID: $0) }
        case .buildSettlement:
            return additions(cursor.settlementsByNode, settlementsByNode).map { .buildSettlement(nodeID: $0) }
        case .buildCity:
            return additions(cursor.citiesByNode, citiesByNode).map { .buildCity(nodeID: $0) }
        case .moveRobber:
            guard let tile = board?.robberTile else { return [] }
            return [.moveRobber(tileID: tile)]
        case .selectStealVictim:
            return (cursor.turnState?.eligibleStealVictims ?? []).map { .selectStealVictim(victimPlayer: $0) }
        case .maritimeTrade:
            return cursor.maritimeTradeQuotes(for: entry.actor).map { .maritimeTrade(give: $0.give, receive: $0.receive) }
        default: return []
        }
    }
}
