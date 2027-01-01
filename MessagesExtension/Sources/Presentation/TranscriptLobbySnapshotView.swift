import SwiftUI

struct TranscriptLobbySnapshotView: View {
    let model: LobbyScreenModel
    let boardImage: UIImage

    var body: some View {
        ZStack {
            LobbyPalette.background
            ZStack {
                CocktailTableShape(cornerCut: 0.13).fill(GameTheme.outline).offset(y: 5)
                CocktailTableShape(cornerCut: 0.13).fill(GamePhysicalTurnPalette.nameTileFill)
                CocktailTableShape(cornerCut: 0.10).fill(GameTheme.felt).padding(8)
                CocktailTableShape(cornerCut: 0.10).stroke(GameTheme.accent.opacity(0.72), lineWidth: 1).padding(8)
                Image(uiImage: boardImage)
                    .clipShape(CocktailTableShape(cornerCut: 0.08))
            }
            .frame(width: 206, height: 206)

            LobbySeatTableView(model: model)
        }
        .frame(width: TranscriptBubbleImageRenderer.imageSize.width,
               height: TranscriptBubbleImageRenderer.imageSize.height)
        .environment(\.colorScheme, .dark)
        .environment(\.dynamicTypeSize, .large)
    }
}
