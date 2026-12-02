#if DEBUG
import SwiftUI

/// A stepped supply pair with a separate road and a persistent name anchor.
struct GameBuildSupplyVariantC: View {
    let playerColor: Color
    let isOpen: Bool

    var body: some View {
        VStack(spacing: GamePhysicalTurnLayout.propLabelGap) {
            ZStack {
                if isOpen {
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(GamePhysicalTurnPalette.selectedKeyline)
                        .offset(y: 10)
                } else {
                    GameTabletopPiecePropView(kind: .city, color: playerColor, isSelected: false)
                        .frame(width: 26, height: 26)
                        .offset(x: 4, y: -5)

                    GameTabletopPiecePropView(kind: .settlement, color: playerColor, isSelected: false)
                        .frame(width: 22, height: 22)
                        .offset(x: -24, y: 7)

                    GameTabletopPiecePropView(kind: .road, color: playerColor, isSelected: false)
                        .frame(width: 25, height: 8)
                        .rotationEffect(.degrees(-65))
                        .offset(x: 26, y: 5)
                }
            }
            .frame(width: 76, height: GamePhysicalTurnLayout.propStageHeight)

            GameTabletopNameTileView(title: "Build", width: 48, isSelected: isOpen)
        }
        .frame(width: 76, height: 58, alignment: .top)
        .accessibilityHidden(true)
    }
}
#endif
