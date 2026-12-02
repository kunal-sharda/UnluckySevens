#if DEBUG
import SwiftUI

/// A shallow fan of loose supply pieces, with a quiet return at the label anchor.
struct GameBuildSupplyVariantB: View {
    let playerColor: Color
    let isOpen: Bool

    var body: some View {
        VStack(spacing: 3) {
            ZStack {
                if !isOpen {
                    GameTabletopPiecePropView(kind: .city, color: playerColor, isSelected: false)
                        .frame(width: 28, height: 27)
                        .rotationEffect(.degrees(9))
                        .offset(x: 8, y: -5)

                    GameTabletopPiecePropView(kind: .settlement, color: playerColor, isSelected: false)
                        .frame(width: 25, height: 25)
                        .rotationEffect(.degrees(-10))
                        .offset(x: -13, y: 3)

                    GameTabletopPiecePropView(kind: .road, color: playerColor, isSelected: false)
                        .frame(width: 34, height: 8)
                        .rotationEffect(.degrees(-24))
                        .offset(x: 10, y: 12)
                }
            }
            .frame(width: 76, height: 36)
            .accessibilityHidden(true)

            Group {
                if isOpen {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("Put away")
                        Image(systemName: "chevron.down")
                            .imageScale(.small)
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(GameTheme.surface)
                    .lineLimit(1)
                    .frame(height: 19)
                } else {
                    GameTabletopNameTileView(title: "Build", width: 48, isSelected: false)
                }
            }
            .frame(height: 19)
        }
        .frame(width: 76, height: 58)
    }
}
#endif
