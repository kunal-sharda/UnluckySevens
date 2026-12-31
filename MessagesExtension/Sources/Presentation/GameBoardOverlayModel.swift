import ULS_CoreGame

struct GameBoardOverlayModel: Equatable {
    let legalTileIDs: [TileID]
    let legalNodeIDs: [NodeID]
    let legalEdgeIDs: [EdgeID]
    let anchorNodeID: NodeID?
    let selectedTarget: GameBoardTarget?
    var pendingEdgeIDs: [EdgeID] = []

    #if DEBUG
    // Read-only replay emphasis, never a selectable target.
    var replayActive = false
    var replayRoll: CatchUpRoll?
    var replayHighlights: [GameBoardTarget] = []
    #endif

    var differentiatesTargets = false

    func differentiatingTargets(_ enabled: Bool) -> Self {
        var copy = self
        copy.differentiatesTargets = enabled
        return copy
    }

    static let empty = GameBoardOverlayModel(
        legalTileIDs: [],
        legalNodeIDs: [],
        legalEdgeIDs: [],
        anchorNodeID: nil,
        selectedTarget: nil
    )

    func allowsSelection(of target: GameBoardTarget, in mode: GameMode) -> Bool {
        if mode == .idle {
            return false
        }

        switch target {
        case let .tile(tileID):
            return legalTileIDs.contains(tileID)
        case let .node(nodeID):
            return legalNodeIDs.contains(nodeID)
        case let .edge(edgeID):
            return legalEdgeIDs.contains(edgeID)
        }
    }
}
