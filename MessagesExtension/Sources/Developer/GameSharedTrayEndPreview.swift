#if DEBUG
import SwiftUI

/// The turn-ending action stands directly on the table, outside the tool holder.
struct GameSharedTrayEndPreview: View {
    let playerColor: Color
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 0) {
            GameTurnFlagPropView(color: playerColor, isSelected: isSelected)
                .frame(width: 36, height: 36)
                .offset(x: -1, y: 1)
                .frame(height: 40)
            Text("End turn")
                .font(.caption.weight(.semibold))
                .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                .lineLimit(1)
                .frame(height: 18)
        }
        .frame(maxWidth: .infinity, minHeight: 58, maxHeight: 58)
        .contentShape(Rectangle())
    }
}
#endif
