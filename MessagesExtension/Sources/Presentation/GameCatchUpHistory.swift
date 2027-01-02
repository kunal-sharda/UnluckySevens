import Foundation
import ULS_CoreGame

// Local ledger data only. A frame contains public pieces and at most the viewer's receipt.
struct GameCatchUpHistory: Codable, Equatable {
    struct Frame: Codable, Equatable {
        let action: AuditEntryV1
        let dice: DiceRollV1?
        let receipt: ProductionReceiptV1?
        let roads: [EdgeID: String]
        let settlements: [NodeID: String]
        let cities: [NodeID: String]
        let robber: TileID?
        let addedEdges: [EdgeID]
        let addedNodes: [NodeID]

        var gains: [ResourceV1] {
            guard let receipt else { return [] }
            return ResourceV1.allCases.filter { $0 != .desert }.flatMap {
                Array(repeating: $0, count: receipt.gains.count(for: $0))
            }
        }

        func board(_ base: GameBoardRenderModel) -> GameBoardRenderModel {
            let pieces = settlements.map { GameBoardStructureRenderModel(nodeID: $0.key, owner: $0.value, kind: .settlement) }
                + cities.map { GameBoardStructureRenderModel(nodeID: $0.key, owner: $0.value, kind: .city) }
            return GameBoardRenderModel(topology: base.topology, geometry: base.geometry, playerOrder: base.playerOrder,
                tiles: base.tiles.map { .init(tileID: $0.tileID, resource: $0.resource, number: $0.number, hasRobber: $0.tileID == robber) },
                ports: base.ports, structures: pieces.sorted { $0.nodeID < $1.nodeID },
                roads: roads.map { GameBoardRoadRenderModel(edgeID: $0.key, owner: $0.value) }.sorted { $0.edgeID < $1.edgeID },
                publicNames: base.publicNames).withOwnerMarks(base.showsOwnerMarks)
        }
    }

    let viewer: String
    var hash: String
    var frames: [Frame] = []
    var missing = false
    var seen = false
    var ownRoll: ProductionReceiptV1?

    static func advance(_ saved: Self?, from previous: CoreGameStateV1?, to state: CoreGameStateV1, viewer: String) -> Self {
        let end = state.auditLog.last
        let anchor = end?.rev == state.rev && end?.actor == viewer && end?.action == .endTurn
        let hasPlayed = state.auditLog.contains { $0.action == .endTurn && $0.actor == viewer }
        let fallback = Self(viewer: viewer, hash: state.stateHash, missing: !anchor && (hasPlayed || !state.auditLog.isEmpty),
                            seen: state.rev <= (previous?.rev ?? -1))
        guard !anchor, let previous, let path = state.catchUpPath(from: previous) else { return fallback }
        // A pre-upgrade ledger still has a trusted head, even without a receipt cache.
        var history: Self
        if let saved, saved.viewer == viewer, saved.hash == previous.stateHash {
            history = saved
        } else {
            history = advance(nil, from: nil, to: previous, viewer: viewer)
        }
        var cursor = previous
        for next in path {
            history.hash = next.stateHash
            guard let event = next.auditLog.last, event.rev == next.rev else { return fallback }
            if event.actor == viewer && event.action == .endTurn {
                history = Self(viewer: viewer, hash: next.stateHash)
            } else if cursor.currentPlayer == viewer {
                if event.action == .rollDice { history.ownRoll = next.productionReceipt(from: cursor, for: viewer) }
            } else if event.action != .endTurn {
                guard history.frames.count < 64 else { return fallback }
                let dice = event.action == .rollDice ? next.turnState?.lastRoll : nil
                let receipt = dice == nil ? nil : next.productionReceipt(from: cursor, for: viewer)
                guard event.action != .rollDice || (dice != nil && (event.rollTotal == 7 || receipt != nil)) else { return fallback }
                history.frames.append(Frame(action: event.publicEvent, dice: dice, receipt: receipt,
                    roads: next.roadsByEdge, settlements: next.settlementsByNode, cities: next.citiesByNode,
                    robber: next.board?.robberTile,
                    addedEdges: next.roadsByEdge.keys.filter { cursor.roadsByEdge[$0] == nil },
                    addedNodes: next.settlementsByNode.keys.filter { cursor.settlementsByNode[$0] == nil }
                        + next.citiesByNode.keys.filter { cursor.citiesByNode[$0] == nil }))
            }
            cursor = next
        }
        return history
    }

    func eligible(in state: CoreGameStateV1) -> Bool {
        hash == state.stateHash && state.currentPlayer == viewer && state.turnState?.step == .needsRoll
            && !state.devCardActionPlayedThisTurn && state.auditLog.contains { $0.action == .endTurn && $0.actor == viewer }
    }

    var gains: [ResourceV1] { frames.flatMap(\.gains) }
    var hasOtherPlayerProduction: Bool {
        !missing && frames.contains { frame in
            guard frame.action.action == .rollDice, let receipt = frame.receipt else { return false }
            return receipt.roller != viewer && receipt.roller == frame.action.actor
                && receipt.revision == frame.action.rev && receipt.roll == frame.dice && !frame.gains.isEmpty
        }
    }

    var notes: String {
        let receipts = frames.compactMap(\.receipt)
        return [receipts.contains(where: \.blockedByRobber) ? "Robber blocked production." : "",
                receipts.contains(where: \.bankShortage) ? "Bank shortage." : ""].filter { !$0.isEmpty }.joined(separator: " ")
    }
    var summary: String {
        if missing { return "History unavailable. We can’t confirm your gains." }
        let cards = gains
        let counts = ResourceV1.allCases.compactMap { resource -> String? in
            let count = cards.filter { $0 == resource }.count
            return count > 0 ? "\(count) \(resource.rawValue)" : nil
        }
        return ["Your gains: " + (counts.isEmpty ? "No resources" : counts.joined(separator: ", ")), notes]
            .filter { !$0.isEmpty }.joined(separator: ". ")
    }

    func text(in state: CoreGameStateV1) -> String {
        var lines = [String]()
        if let roll = state.turnState?.lastRoll {
            let name = PlayerPseudonymResolver.tableName(for: state.currentPlayer, in: state)
            lines.append("\(name) rolled \(roll.d1) + \(roll.d2) = \(roll.d1 + roll.d2)")
        }
        if state.currentPlayer == viewer, let ownRoll {
            let cards = ResourceV1.allCases.filter { ownRoll.gains.count(for: $0) > 0 }
            lines.append("This roll: " + (cards.isEmpty ? "No resources" : cards.map { "\(ownRoll.gains.count(for: $0)) \($0.rawValue)" }.joined(separator: ", ")))
            if ownRoll.blockedByRobber { lines.append("Robber blocked production.") }
            if ownRoll.bankShortage { lines.append("Bank shortage.") }
        }
        if missing, let frame = frames.last, frame.receipt?.revision == state.rev {
            let latest = Self(viewer: viewer, hash: hash, frames: [frame])
            lines.append(latest.summary)
        }
        if !frames.isEmpty || missing {
            lines.append(missing ? "Full round unavailable." : summary)
        }
        return lines.joined(separator: "\n")
    }
}
