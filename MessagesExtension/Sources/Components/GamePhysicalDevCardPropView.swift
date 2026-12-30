import SwiftUI

struct GamePhysicalDevCardPropView: View {
    let card: GameDevCardTileModel
    let action: GameDevCardActionKind?
    let onSelect: (GameDevCardActionKind) -> Void

    var body: some View {
        if let action, action == card.playableAction {
            described(Button { onSelect(action) } label: { cardContent }
                .buttonStyle(.plain))
        } else {
            described(cardContent.accessibilityElement(children: .ignore))
        }
    }

    private func described<Content: View>(_ content: Content) -> some View {
        content
        .accessibilityIdentifier("uls.physicalProps.devCard.\(card.kind.rawValue)")
        .accessibilityLabel(card.kind == .victoryPoint ? "\(card.count) hidden VP" : "\(card.kind.title), \(card.count) owned")
        .accessibilityValue(card.kind == .victoryPoint ? "" : card.compactStatus)
        .accessibilityHint(card.kind == .victoryPoint ? "Counts automatically and reveals when you win" : (action == nil ? card.detailText : "Play \(card.kind.title)"))
    }

    private var cardContent: some View {
        let vp = card.kind == .victoryPoint
        let name = vp ? "Hidden VP" : card.kind.title
        return VStack(spacing: 7) {
            GameTabletopPortraitCardView(face: .ownedDevelopment(card.kind),
                size: CGSize(width: 42, height: 52), count: card.count, stackDepth: min(card.count, 2))
                .overlay {
                    if action != nil && !vp {
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(GamePhysicalTurnPalette.selectedKeyline, lineWidth: 1.5)
                    }
                }
                .overlay(alignment: .topTrailing) {
                    if !vp && card.newCount > 0 {
                        Text("\(card.newCount) new")
                            .font(.caption2.bold())
                            .lineLimit(1)
                            .fixedSize()
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(GamePhysicalTurnPalette.devCardEdge, in: Capsule())
                            .offset(x: 9, y: -5)
                    }
                }
            Text(name)
                .font(.caption.weight(.semibold)).lineLimit(2)
                .minimumScaleFactor(0.82).frame(height: 30, alignment: .top)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .contentShape(Rectangle())
    }
}
