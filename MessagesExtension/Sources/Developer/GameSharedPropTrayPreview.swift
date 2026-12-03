#if DEBUG
import SwiftUI

/// One low holder behind the existing controls; the original buttons own all interaction.
struct GameSharedPropTrayPreview<Content: View>: View {
    let labels: [String]
    let selectedIndex: Int?
    @ViewBuilder let content: Content

    private let rim = Color(red: 0.52, green: 0.45, blue: 0.34)
    private let front = Color(red: 0.36, green: 0.30, blue: 0.22)
    private let trayWidth = GamePhysicalTurnLayout.propSlotWidth * 3

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color(red: 0.20, green: 0.23, blue: 0.18))
                .overlay {
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(rim, lineWidth: 1.5)
                }
                .frame(width: trayWidth, height: 38)
                .allowsHitTesting(false)
                .accessibilityHidden(true)

            content

            ZStack(alignment: .top) {
                UnevenRoundedRectangle(bottomLeadingRadius: 6, bottomTrailingRadius: 6)
                    .fill(front)
                Rectangle().fill(rim).frame(height: 1)
                HStack(spacing: 0) {
                    ForEach(Array(labels.enumerated()), id: \.offset) { index, label in
                        Text(label)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(GamePhysicalTurnPalette.nameTileInk)
                            .lineLimit(1)
                            .frame(width: GamePhysicalTurnLayout.propSlotWidth, height: 18)
                            .overlay(alignment: .bottom) {
                                Capsule()
                                    .fill(GamePhysicalTurnPalette.selectedKeyline)
                                    .frame(width: 18, height: 2)
                                    .opacity(selectedIndex == index ? 1 : 0)
                                    .padding(.bottom, 1)
                            }
                    }
                }
            }
            .frame(width: trayWidth, height: 18)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
        .frame(width: GamePhysicalTurnLayout.propSlotWidth * 4, height: 58)
    }
}

struct GameSharedTrayBuildPiecesPreview: View {
    let playerColor: Color
    let isOpen: Bool

    var body: some View {
        ZStack {
            if isOpen {
                Image(systemName: "chevron.down")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                    .offset(y: 5)
            } else {
                GameTabletopPiecePropView(kind: .road, color: playerColor, isSelected: false)
                    .frame(width: 22, height: 8)
                    .rotationEffect(.degrees(-75))
                    .offset(x: -25, y: 8)
                GameTabletopPiecePropView(kind: .settlement, color: playerColor, isSelected: false)
                    .frame(width: 22, height: 22)
                    .offset(x: -9, y: 5)
                GameTabletopPiecePropView(kind: .city, color: playerColor, isSelected: false)
                    .frame(width: 26, height: 26)
                    .offset(x: 16, y: 4)
            }
        }
        .frame(width: 76, height: 36)
        .accessibilityHidden(true)
    }
}
#endif
