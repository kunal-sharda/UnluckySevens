import SwiftUI

struct GameMerchantShipPropView: View {
    let isSelected: Bool
    var castsShadow = true

    var body: some View {
        if castsShadow {
            artwork.shadow(color: .black.opacity(isSelected ? 0.30 : 0.20), radius: 1.5, x: 0, y: 1)
        } else {
            artwork
        }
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
