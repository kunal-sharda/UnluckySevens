import SwiftUI

struct GameOwnedDevCardsView: View {
    let panel: GameDevCardPanelModel
    let close: () -> Void
    let select: (GameDevCardActionKind) -> Void

    var body: some View {
        VStack(spacing: 4) {
            HStack(alignment: .top, spacing: 4) {
                ForEach(panel.cards) { card in
                    GamePhysicalDevCardPropView(card: card, action: card.playableAction, onSelect: select)
                }
            }
            Button(action: close) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left").font(.caption.weight(.semibold))
                    Text("Back").font(.subheadline.weight(.semibold))
                }
                .frame(minWidth: 78, minHeight: 30)
                .background(GamePhysicalTurnPalette.primaryText.opacity(0.08), in: RoundedRectangle(cornerRadius: 9))
                .overlay {
                    RoundedRectangle(cornerRadius: 9)
                        .strokeBorder(GamePhysicalTurnPalette.primaryText.opacity(0.35))
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")
            .accessibilityIdentifier("uls.devCards.back")
        }
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.physicalProps.devChooser")
        .accessibilityAction(.escape, close)
    }
}
