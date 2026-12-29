import SwiftUI

struct GameTradeExchangeView: View {
    enum Perspective {
        case player
        case proposer
    }

    let give: [GameHandChip]
    let receive: [GameHandChip]
    let identifier: String
    var perspective: Perspective = .player
    var assetBundle: Bundle = .main

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            GameIncomingExchangeSideView(title: perspective == .player ? "You give" : "Gives", chips: give,
                                         identifier: "\(identifier).give", assetBundle: assetBundle)
            Image(systemName: "arrow.right")
                .font(.headline)
                .foregroundStyle(GamePhysicalTurnPalette.selectedKeyline)
                .padding(.top, 48)
                .accessibilityHidden(true)
            GameIncomingExchangeSideView(title: perspective == .player ? "You get" : "Wants", chips: receive,
                                         identifier: "\(identifier).get", assetBundle: assetBundle)
        }
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
    }
}
