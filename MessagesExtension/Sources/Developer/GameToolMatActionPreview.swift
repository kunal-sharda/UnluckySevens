#if DEBUG
import SwiftUI

struct GameToolMatActionPreview<Content: View>: View {
    let baseHeight: CGFloat
    let putAwayLabel: String
    let onPutAway: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        HStack(spacing: 0) {
            content.frame(height: baseHeight)
                .frame(maxWidth: .infinity)
            Button(putAwayLabel, systemImage: "arrow.down", action: onPutAway)
                .labelStyle(.iconOnly)
                .font(.body.weight(.semibold))
                .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
                .buttonStyle(.plain)
                .accessibilityIdentifier("uls.preview.tools.putAway")
        }
        .frame(maxHeight: .infinity)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.preview.toolArea")
    }
}
#endif
