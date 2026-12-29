#if DEBUG
import SwiftUI
import ULS_CoreGame

/// Isolated visual comparison. The only live action here is dismissal.
struct GameDevInspectionPreview: View {
    let isPurchase: Bool
    let reason: String?
    let panel: GameDevCardPanelModel
    let close: () -> Void
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        Group {
            if isPurchase {
                GameDevCardFooterPanel {
                    VStack(spacing: 10) {
                        HStack(spacing: 14) {
                            GameTabletopPortraitCardView(face: .developmentBack,
                                size: CGSize(width: 40, height: 53), stackDepth: 3)
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Draw a random hidden card")
                                    .font(.headline).lineLimit(1).minimumScaleFactor(0.72)
                                HStack(spacing: 12) {
                                    GameBuildCostRow(cost: CoreBuildCostsV1.developmentCard)
                                    if let reason {
                                        Text(reason).font(.subheadline.weight(.medium))
                                            .lineLimit(1).minimumScaleFactor(0.75)
                                    }
                                }
                            }
                            Spacer(minLength: 0)
                        }
                        HStack(spacing: 12) {
                            dismiss("Cancel")
                            Button("Buy Dev Card") {}
                                .buttonStyle(GameTabletopActionButtonStyle(emphasis: .primary, solidBackground: true))
                                .disabled(true)
                        }
                    }
                }
            } else {
                VStack(spacing: 8) {
                    HStack(alignment: .top, spacing: 2) {
                        ForEach(panel.cards) { card in
                            tile(card)
                        }
                    }
                    Text(panel.cards.contains(where: { $0.isEnabled })
                         ? "New cards are ready next turn."
                         : "You’ve played a Dev Card this turn.")
                        .font(.subheadline)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .foregroundStyle(GamePhysicalTurnPalette.secondaryText)
                        .padding(.horizontal, 6)
                }
                .padding(.bottom, 6)
            }
        }
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.devStudy.footer")
    }

    private func dismiss(_ title: String) -> some View {
        Button(title, action: close)
            .buttonStyle(GameDevCardActionButtonStyle())
            .frame(width: 100)
            .accessibilityIdentifier("uls.devStudy.close")
    }

    private func tile(_ card: GameDevCardTileModel) -> some View {
        let vp = card.kind == .victoryPoint
        return VStack(spacing: 2) {
            GameTabletopPortraitCardView(face: .ownedDevelopment(card.kind),
                size: CGSize(width: 34, height: 40), stackDepth: min(card.count, 2))
                .overlay {
                    if !vp && card.isEnabled {
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(GamePhysicalTurnPalette.selectedKeyline, lineWidth: 1.5)
                    }
                }
            Text(vp ? "\(card.count) hidden VP" : card.kind.title)
                .font(.caption.weight(.semibold)).lineLimit(2)
                .minimumScaleFactor(0.82).frame(height: 32)
            if !vp {
                Text(card.compactStatus.replacingOccurrences(of: " · ", with: textSize.isAccessibilitySize ? "\n" : " · "))
                    .font(.caption2).lineLimit(textSize.isAccessibilitySize ? 2 : 1).minimumScaleFactor(0.82)
                    .foregroundStyle(GamePhysicalTurnPalette.primaryText.opacity(0.94))
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("uls.devStudy." + card.kind.rawValue)
    }
}
#endif
