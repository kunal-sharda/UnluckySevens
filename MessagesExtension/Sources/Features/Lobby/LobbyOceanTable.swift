import SwiftUI

/// Tint only the native ocean texture, keeping tile artwork independent of camera sizing.
struct LobbyOceanTable: View {
    let renderModel: GameBoardRenderModel

    var body: some View {
        CocktailTableTop(
            renderModel: renderModel,
            oceanTint: Color(red: 0.08, green: 0.18, blue: 0.29).opacity(0.28)
        )
        .accessibilityHidden(true)
    }
}
