#if DEBUG
import SwiftUI

struct GameTradeExchangePreview: View {
    let give: [GameHandChip]
    let receive: [GameHandChip]
    let identifier: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            GameIncomingExchangeSidePreview(title: "You give", chips: give,
                                            identifier: "\(identifier).give")
            Image(systemName: "arrow.right")
                .font(.headline)
                .foregroundStyle(GamePhysicalTurnPalette.selectedKeyline)
                .padding(.top, 48)
                .accessibilityHidden(true)
            GameIncomingExchangeSidePreview(title: "You get", chips: receive,
                                            identifier: "\(identifier).get")
        }
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
    }
}
#endif
