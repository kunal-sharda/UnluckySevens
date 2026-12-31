import SwiftUI

struct GameMerchantShipPropView: View {
    let isSelected: Bool

    #if DEBUG
    @Environment(\.previewsHexTray) private var previewsHexTray
    #endif

    var body: some View {
        #if DEBUG
        if previewsHexTray { artwork } else { shadedArtwork }
        #else
        shadedArtwork
        #endif
    }

    private var shadedArtwork: some View {
        artwork.shadow(color: .black.opacity(isSelected ? 0.30 : 0.20), radius: 1.5, x: 0, y: 1)
    }

    private var artwork: some View {
        ZStack {
            Image("merchant_ship_colored")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .foregroundStyle(GamePhysicalTurnPalette.selectedKeyline)
                .scaleEffect(1.06)
                .opacity(isSelected ? 1 : 0)

            Image("merchant_ship_colored")
                .renderingMode(.original)
                .resizable()
                .scaledToFit()
        }
        .accessibilityHidden(true)
    }
}
