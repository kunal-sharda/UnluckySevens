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
    private(set) var showsOwnerMarks = false

    /// Apply local preferences only at the live table, never to shared snapshots.
    func withOwnerMarks(_ enabled: Bool) -> Self {
        var model = self
        model.showsOwnerMarks = enabled
        return model
    }
}
