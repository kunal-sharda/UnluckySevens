#if DEBUG
import SwiftUI

struct GameSharedTrayBuildPiecesPreview: View {
    let playerColor: Color

    var body: some View {
        ZStack {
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
        .frame(width: 76, height: 36)
        .accessibilityHidden(true)
    }
}
#endif
