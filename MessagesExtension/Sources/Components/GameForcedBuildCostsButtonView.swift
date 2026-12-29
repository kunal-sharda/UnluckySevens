import SwiftUI

struct GameForcedBuildCostsButtonView: View {
    let onOpen: () -> Void
    var isStandalone = false

    var body: some View {
        Button(action: onOpen) {
            VStack(spacing: isStandalone ? 4 : 2) {
                Image(systemName: "list.bullet.rectangle.portrait")
                    .font(.system(size: isStandalone ? 24 : 20))
                Text("Build Costs")
                    .lineLimit(1).minimumScaleFactor(0.45)
                    .font((isStandalone ? Font.subheadline : Font.caption2).weight(.semibold))
            }
            .foregroundStyle(GamePhysicalTurnPalette.primaryText)
            .frame(width: isStandalone ? 128 : 92, height: isStandalone ? 52 : 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Build Costs")
        .accessibilityHint("Opens the reference without changing your selection")
        .accessibilityIdentifier("uls.buildCosts.open")
    }
}
