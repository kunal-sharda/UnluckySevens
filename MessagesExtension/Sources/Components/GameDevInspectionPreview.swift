#if DEBUG
import SwiftUI
import ULS_CoreGame

/// Isolated visual comparison. The only live action here is dismissal.
struct GameDevInspectionPreview: View {
    let isPurchase: Bool
    let reason: String?
    let panel: GameDevCardPanelModel
    let close: () -> Void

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
                VStack(spacing: 2) {
                    HStack(alignment: .top, spacing: 4) {
                        ForEach(panel.cards) { card in
                            tile(card)
                        }
                    }
                    Button(action: close) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left").font(.caption.weight(.semibold))
                            Text("Back").font(.subheadline.weight(.medium))
                        }
                        .frame(minWidth: 76, minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Back")
                    .accessibilityIdentifier("uls.devStudy.close")
                }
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
        return VStack(spacing: 1) {
            GameTabletopPortraitCardView(face: .ownedDevelopment(card.kind),
                size: CGSize(width: 31, height: 36), stackDepth: min(card.count, 2))
                .overlay {
                    if !vp && card.isEnabled {
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(GamePhysicalTurnPalette.selectedKeyline, lineWidth: 1.5)
                    }
                }
            Text(vp ? "\(card.count) hidden VP" : card.kind.title)
                .font(.caption.weight(.semibold)).lineLimit(2)
                .minimumScaleFactor(0.82).frame(height: 30)
            if !vp {
                VStack(spacing: 0) {
                    if card.readyCount > 0 { Text("\(card.readyCount) ready") }
                    if card.heldCount > 0 { Text("\(card.heldCount) held") }
                    if card.newCount > 0 {
                        Text("\(card.newCount) new")
                            .foregroundStyle(GamePhysicalTurnPalette.secondaryText)
                    }
                }
                .monospacedDigit()
                .font(.caption2)
                .lineLimit(1)
                .frame(height: 28, alignment: .top)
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
