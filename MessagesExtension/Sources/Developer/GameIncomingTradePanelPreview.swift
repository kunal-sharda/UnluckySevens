#if DEBUG
import SwiftUI

struct GameIncomingTradePanelPreview: View {
    let offer: GameTradeOfferSummary
    let actions: GameTradeResponderActions
    let onClose: () -> Void
    let onAccept: () -> Void
    let onDecline: () -> Void
    let onCounter: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(offer.proposerDisplay) offers")
                        .font(.headline)
                    Text(offer.recipientsLabel)
                        .font(.caption)
                        .foregroundStyle(GamePhysicalTurnPalette.secondaryText)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Button("Close trade", systemImage: "xmark", action: onClose)
                    .labelStyle(.iconOnly)
                    .font(.headline)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("uls.preview.incoming.close")
            }

            HStack(alignment: .top, spacing: 12) {
                GameIncomingExchangeSidePreview(title: "You give", chips: offer.receive,
                                                identifier: "uls.preview.incoming.give")
                Image(systemName: "arrow.right")
                    .font(.headline)
                    .foregroundStyle(GamePhysicalTurnPalette.selectedKeyline)
                    .padding(.top, 48)
                    .accessibilityHidden(true)
                GameIncomingExchangeSidePreview(title: "You get", chips: offer.give,
                                                identifier: "uls.preview.incoming.get")
            }

            GameTradeResponderActionRow(actions: actions, onAccept: onAccept,
                                        onDecline: onDecline, onCounter: onCounter)
        }
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .padding(14)
        .frame(maxWidth: 346)
        .background(GameTheme.felt.opacity(0.98), in: RoundedRectangle(cornerRadius: 14))
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .stroke(GamePhysicalTurnPalette.selectedKeyline.opacity(0.74), lineWidth: 1.5)
        }
        .shadow(color: .black.opacity(0.30), radius: 8, y: 3)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.preview.incoming.panel")
    }
}
#endif
