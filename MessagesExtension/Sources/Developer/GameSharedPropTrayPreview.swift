#if DEBUG
import SwiftUI

/// One continuous holder behind the original buttons; decoration never owns input.
struct GameSharedPropTrayPreview<Content: View>: View {
    let labels: [String]
    let selectedIndex: Int?
    @ViewBuilder let content: Content

    private let trayWidth = GamePhysicalTurnLayout.propSlotWidth * 3

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            GameSharedTrayHolderPreview()
                .frame(width: trayWidth, height: 42)
                .allowsHitTesting(false)
                .accessibilityHidden(true)

            content

            HStack(spacing: 0) {
                ForEach(Array(labels.enumerated()), id: \.offset) { index, label in
                    Text(label)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(GamePhysicalTurnPalette.nameTileInk)
                        .lineLimit(1)
                        .opacity(selectedIndex == index ? 0 : 1)
                        .frame(width: GamePhysicalTurnLayout.propSlotWidth, height: 18)
                }
            }
            .frame(width: trayWidth, height: 18)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
        .frame(width: GamePhysicalTurnLayout.propSlotWidth * 4, height: 58)
    }
}
#endif
