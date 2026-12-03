#if DEBUG
import SwiftUI

/// A low chip-style holder occupies only the existing Build prop slot.
struct GameBuildSupplyRackPreview: View {
    let playerColor: Color
    let isOpen: Bool

    private let holderColor = Color(red: 0.52, green: 0.45, blue: 0.34)

    var body: some View {
        VStack(spacing: GamePhysicalTurnLayout.propLabelGap) {
            ZStack {
                RoundedRectangle(cornerRadius: 4)
                    .fill(GamePhysicalTurnPalette.nameTileFill)
                    .overlay {
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(holderColor, lineWidth: 2)
                    }
                    .frame(width: 62, height: 16)
                    .offset(y: 8)

                if isOpen {
                    Image(systemName: "chevron.down")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                        .offset(y: 5)
                } else {
                    GameTabletopPiecePropView(kind: .road, color: playerColor, isSelected: false)
                        .frame(width: 22, height: 8)
                        .rotationEffect(.degrees(-75))
                        .offset(x: -25)

                    GameTabletopPiecePropView(kind: .settlement, color: playerColor, isSelected: false)
                        .frame(width: 22, height: 22)
                        .offset(x: -9, y: -3)

                    GameTabletopPiecePropView(kind: .city, color: playerColor, isSelected: false)
                        .frame(width: 26, height: 26)
                        .offset(x: 16, y: -4)
                }

                // The low front edge covers the feet of the pieces, seating them.
                RoundedRectangle(cornerRadius: 3)
                    .fill(holderColor)
                    .overlay {
                        RoundedRectangle(cornerRadius: 3)
                            .stroke(GamePhysicalTurnPalette.nameTileEdge, lineWidth: 1)
                    }
                    .frame(width: 65, height: 7)
                    .offset(y: 13)
            }
            .frame(width: 76, height: GamePhysicalTurnLayout.propStageHeight)

            GameTabletopNameTileView(title: "Build", width: 48, isSelected: isOpen)
        }
        .frame(width: 76, height: 58, alignment: .top)
        .accessibilityHidden(true)
    }
}
#endif
