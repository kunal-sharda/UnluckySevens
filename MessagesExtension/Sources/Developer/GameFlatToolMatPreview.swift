#if DEBUG
import SwiftUI

struct GameFlatToolMatPreview<Content: View>: View {
    let labels: [String]
    let selectedIndex: Int?
    let onTuck: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        HStack(spacing: 0) {
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(red: 0.20, green: 0.27, blue: 0.22))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(GamePhysicalTurnPalette.primaryText.opacity(0.25), lineWidth: 1)
                    }
                    .frame(width: 249, height: 54)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                content
                HStack(spacing: 0) {
                    ForEach(Array(labels.enumerated()), id: \.offset) { index, label in
                        Text(label).font(.caption.weight(.semibold))
                            .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                            .opacity(index == selectedIndex ? 0 : 1)
                            .frame(width: 79, height: 18)
                    }
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
            .frame(width: 237, height: 58)
            Button("Tuck tools away", systemImage: "chevron.down", action: onTuck)
                .labelStyle(.iconOnly)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                .frame(width: 79, height: 58)
                .contentShape(Rectangle())
                .buttonStyle(.plain)
                .accessibilityIdentifier("uls.preview.tools.tuck")
        }
        .frame(width: 316, height: 58)
    }
}
#endif
