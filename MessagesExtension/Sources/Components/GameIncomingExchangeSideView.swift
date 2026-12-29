import SwiftUI

struct GameIncomingExchangeSideView: View {
    let title: String
    let chips: [GameHandChip]
    let identifier: String
    var assetBundle: Bundle = .main

    var body: some View {
        VStack(spacing: 10) {
            Text(title).font(.headline)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8),
                                     count: max(1, min(chips.count, 2))), spacing: 10) {
                ForEach(chips) { chip in
                    VStack(spacing: 5) {
                        GameTabletopPortraitCardView(face: .resource(chip.resource),
                            size: CGSize(width: 46, height: 58), count: chip.count, assetBundle: assetBundle)
                        Text(chip.shortLabel).font(.caption)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(chips.map { "\($0.count) \($0.shortLabel)" }.joined(separator: ", "))
        .accessibilityIdentifier(identifier)
    }
}
