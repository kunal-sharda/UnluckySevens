#if DEBUG
import SwiftUI

/// A tidy kit: three separate silhouettes share one small tabletop stage.
struct GameBuildSupplyVariantA: View {
    let playerColor: Color
    let isOpen: Bool

    var body: some View {
        VStack(spacing: GamePhysicalTurnLayout.propLabelGap) {
            ZStack {
                if isOpen {
                    Image(systemName: "chevron.down")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(GamePhysicalTurnPalette.secondaryText)
                        .offset(y: 11)
                } else {
                    GameTabletopPiecePropView(kind: .city, color: playerColor, isSelected: false)
                        .frame(width: 24, height: 24)
                        .offset(x: -19, y: 1)

                    GameTabletopPiecePropView(kind: .settlement, color: playerColor, isSelected: false)
                        .frame(width: 24, height: 24)
                        .offset(x: 10, y: 2.5)

                    GameTabletopPiecePropView(kind: .road, color: playerColor, isSelected: false)
                        .frame(width: 22, height: 8)
                        .rotationEffect(.degrees(-65))
                        .offset(x: 30)
                }
            }
            .frame(width: 76, height: GamePhysicalTurnLayout.propStageHeight)

            if isOpen {
                Text("Put away")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                    .lineLimit(1)
                    .frame(height: 17)
            } else {
                GameTabletopNameTileView(title: "Build", width: 48, isSelected: false)
            }
        }
        .frame(width: 76, height: 58, alignment: .top)
        .accessibilityHidden(true)
    }
}
#endif
