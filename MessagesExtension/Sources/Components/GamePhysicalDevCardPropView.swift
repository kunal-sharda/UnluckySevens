import SwiftUI

struct GamePhysicalDevCardPropView: View {
    let card: GameDevCardTileModel
    let action: GameDevCardActionKind?
    let onSelect: (GameDevCardActionKind) -> Void

    var body: some View {
        if let action {
            described(Button { onSelect(action) } label: { cardContent }
                .buttonStyle(.plain))
        } else {
            described(cardContent)
        }
    }

    private func described<Content: View>(_ content: Content) -> some View {
        content
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("uls.physicalProps.devCard.\(card.kind.rawValue)")
        .accessibilityLabel(card.kind == .victoryPoint ? "\(card.count) hidden VP" : "\(card.kind.title), \(card.count) owned")
        .accessibilityValue(card.kind == .victoryPoint ? "" : card.compactStatus)
        .accessibilityHint(action == nil ? card.detailText : "Selects this Dev Card")
    }

    private var cardContent: some View {
        VStack(spacing: 2) {
            GameTabletopPortraitCardView(
                face: .ownedDevelopment(card.kind),
                size: CGSize(width: 34, height: 40),
                stackDepth: min(card.count, 2)
            )
            .overlay {
                if action != nil && card.kind != .victoryPoint {
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(GamePhysicalTurnPalette.selectedKeyline, lineWidth: 1.25)
                }
            }
            Text(card.kind == .victoryPoint ? "\(card.count) hidden VP" : card.kind.title)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: 66, height: 24, alignment: .center)
            Text(card.compactStatus.replacingOccurrences(of: " · ", with: "\u{2009}·\u{2009}"))
                .font(.system(size: 9))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .foregroundStyle(GamePhysicalTurnPalette.primaryText.opacity(0.85))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: 66, height: 12, alignment: .top)
        }
        .frame(width: 66)
        .offset(y: 4)
        .contentShape(Rectangle())
    }

}
