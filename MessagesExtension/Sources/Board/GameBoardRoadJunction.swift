import ULS_CoreGame

/// Presentation-only joins. Local priority avoids contradictory whole-road ordering
/// when different owners have the connected pair at opposite ends of an edge.
struct GameBoardRoadJunction: Equatable {
    let nodeID: NodeID
    let owner: String
    let edgeIDs: [EdgeID]

    static func resolve(roads: [GameBoardRoadRenderModel], topology: BoardGraphV1) -> [Self] {
        var incident: [NodeID: [GameBoardRoadRenderModel]] = [:]
        for road in roads {
            let edge = topology.edges[road.edgeID]
            incident[edge.a, default: []].append(road)
            incident[edge.b, default: []].append(road)
        }
        return incident.keys.sorted().compactMap { nodeID in
            let owners = Dictionary(grouping: incident[nodeID, default: []], by: \.owner)
            guard let pair = owners.values.first(where: { $0.count == 2 }),
                  let owner = pair.first?.owner else { return nil }
            return Self(nodeID: nodeID, owner: owner, edgeIDs: pair.map(\.edgeID).sorted())
        }
    }
}
