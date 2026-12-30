import ULS_CoreGame

struct GameBoardTileRenderModel: Equatable {
    let tileID: TileID
    let resource: ResourceV1
    let number: Int?
    let hasRobber: Bool
}

struct GameBoardStructureRenderModel: Equatable {
    enum Kind: Equatable {
        case settlement
        case city
    }

    let nodeID: NodeID
    let owner: String
    let kind: Kind
}

struct GameBoardRoadRenderModel: Equatable {
    let edgeID: EdgeID
    let owner: String
}

struct GameBoardPortRenderModel: Equatable {
    let slotIndex: Int
    let edgeID: EdgeID
    let kind: PortKindV1
}

struct GameBoardRenderModel: Equatable {
    let topology: BoardGraphV1
    let geometry: BoardRenderGeometryV1
    let playerOrder: [String]
    let tiles: [GameBoardTileRenderModel]
    let ports: [GameBoardPortRenderModel]
    let structures: [GameBoardStructureRenderModel]
    let roads: [GameBoardRoadRenderModel]
    var publicNames: [String: String] = [:]

    /// Both live and transcript descriptions use only the visible pieces in this model.
    var ownershipDescription: String {
        guard !roads.isEmpty || !structures.isEmpty else { return "" }
        let lines = playerOrder.enumerated().map { index, player in
            let name = publicNames[player] ?? "Player \(index + 1)"
            let mark = showsOwnerMarks ? OwnerMark(owner: player, order: playerOrder) : nil
            let identity = name + (mark.map { ", " + $0.name } ?? "")
            let owned = structures.filter { $0.owner == player }
            let counts = [
                (roads.filter { $0.owner == player }.count, "road", "roads"),
                (owned.filter { $0.kind == .settlement }.count, "settlement", "settlements"),
                (owned.filter { $0.kind == .city }.count, "city", "cities")
            ]
            let pieces = counts.compactMap { count, one, many in
                count == 0 ? nil : "\(count) " + (count == 1 ? one : many)
            }
            return identity + ": " + (pieces.isEmpty ? "no pieces" : pieces.joined(separator: ", ")) + "."
        }
        return "Board. " + lines.joined(separator: " ")
    }

    private(set) var showsOwnerMarks = false

    /// Apply local preferences only at the live table, never to shared snapshots.
    func withOwnerMarks(_ enabled: Bool) -> Self {
        var model = self
        model.showsOwnerMarks = enabled
        return model
    }
}
