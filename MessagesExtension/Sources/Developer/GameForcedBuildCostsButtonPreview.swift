#if DEBUG
import SwiftUI

struct GameForcedBuildCostsButtonPreview: View {
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            VStack(spacing: 2) {
                Image(systemName: "list.bullet.rectangle.portrait")
                    .font(.system(size: 20))
                Text("Build Costs").font(.caption2.weight(.semibold))
            }
            .foregroundStyle(GamePhysicalTurnPalette.primaryText)
            .frame(width: 92, height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Build Costs")
        .accessibilityHint("Opens the reference without changing your selection")
        .accessibilityIdentifier("uls.buildCosts.open")
    }
}
#endif
