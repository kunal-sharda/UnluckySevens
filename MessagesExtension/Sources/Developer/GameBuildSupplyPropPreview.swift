#if DEBUG
import SwiftUI

/// A compact supply composed from the same flat pieces used on the table.
struct GameBuildSupplyPropPreview: View {
    let playerColor: Color

    var body: some View {
        ZStack {
            GameTabletopPiecePropView(kind: .city, color: playerColor, isSelected: false)
                .frame(width: 32, height: 32)
                .offset(x: 9, y: -5)

            GameTabletopPiecePropView(kind: .settlement, color: playerColor, isSelected: false)
                .frame(width: 27, height: 27)
                .offset(x: -10, y: 1)

            GameTabletopPiecePropView(kind: .road, color: playerColor, isSelected: false)
                .frame(width: 49, height: 8)
                .offset(y: 15)
        }
        .frame(width: 48, height: GamePhysicalTurnLayout.propVisualHeight)
        .accessibilityHidden(true)
    }
}
#endif
