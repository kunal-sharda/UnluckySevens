import SwiftUI

@MainActor
enum TranscriptLobbySnapshotRenderer {
    // The lobby is a sample table, never a preview of the actual game seed.
    static func emptyBoard(for model: LobbyScreenModel) -> GameBoardRenderModel {
        let table = CocktailLobbyTableScene(model: model, boardStrategy: .noRedAdjacentV1).boardModel
        return GameBoardRenderModel(
            topology: table.topology, geometry: table.geometry, playerOrder: [],
            tiles: table.tiles.map {
                GameBoardTileRenderModel(tileID: $0.tileID, resource: $0.resource, number: nil, hasRobber: false)
            },
            ports: [], structures: [], roads: []
        )
    }

    static func render(model: LobbyScreenModel) -> UIImage? {
        // Rasterize SpriteKit first. ImageRenderer can then draw the same table
        // and seat treatment without embedding a live SKView in the message.
        let size = CGSize(width: 180, height: 180)
        guard let board = GameBoardSnapshotRenderer.render(
            renderModel: emptyBoard(for: model), referenceSize: size, viewportSize: size, cameraState: .init()
        ) else { return nil }
        let renderer = ImageRenderer(content: TranscriptLobbySnapshotView(model: model, boardImage: board))
        renderer.scale = 3
        renderer.proposedSize = ProposedViewSize(TranscriptBubbleImageRenderer.imageSize)
        return renderer.uiImage
    }
}
