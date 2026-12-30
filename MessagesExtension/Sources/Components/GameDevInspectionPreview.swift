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
                VStack(spacing: 4) {
                    HStack(alignment: .top, spacing: 4) {
                        ForEach(panel.cards) { card in
                            tile(card)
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
        let name = vp ? "Hidden VP" : card.kind.title
        let points = card.count == 1 ? "1 hidden victory point" : "\(card.count) hidden victory points"
        return VStack(spacing: 7) {
            GameTabletopPortraitCardView(face: .ownedDevelopment(card.kind),
                size: CGSize(width: 42, height: 52), count: card.count, stackDepth: min(card.count, 2))
                .overlay {
                    if !vp && card.isEnabled {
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
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name)
        .accessibilityValue(vp ? points : "\(card.count) owned, \(card.compactStatus)")
        .accessibilityIdentifier("uls.devStudy." + card.kind.rawValue)
    }
}
#endif
