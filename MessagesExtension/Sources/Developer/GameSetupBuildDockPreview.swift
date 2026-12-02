#if DEBUG
import SwiftUI

struct GameSetupBuildDockPreview: View {
    let playerColor: Color
    let isOpen: Bool
    let onToggle: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Color.clear.frame(width: GamePhysicalTurnLayout.propSlotWidth, height: 58)
                .accessibilityHidden(true)
            Button(action: onToggle) {
                VStack(spacing: GamePhysicalTurnLayout.propLabelGap) {
                    GameTabletopPiecePropView(kind: .settlement, color: playerColor, isSelected: isOpen)
                        .frame(width: 34, height: GamePhysicalTurnLayout.propVisualHeight)
                        .scaleEffect(1.23, anchor: .bottom)
                        .frame(width: 48, height: GamePhysicalTurnLayout.propVisualHeight)
                        .offset(y: 5.6 + (isOpen ? -2 : 0))
                        .frame(width: 48, height: GamePhysicalTurnLayout.propStageHeight, alignment: .bottom)
                    GameTabletopNameTileView(title: "Build", width: 64, isSelected: isOpen)
                }
                .frame(width: GamePhysicalTurnLayout.propSlotWidth, height: 58, alignment: .top)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Build")
            .accessibilityValue(isOpen ? "Open" : "Closed")
            .accessibilityIdentifier("uls.preview.setup.build")
            Color.clear.frame(width: GamePhysicalTurnLayout.propSlotWidth * 2, height: 58)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: 316, maxHeight: .infinity, alignment: .bottom)
    }
}
#endif
