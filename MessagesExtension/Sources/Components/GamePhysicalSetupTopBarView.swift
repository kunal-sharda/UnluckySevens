import SwiftUI

struct GamePhysicalSetupTopBarView: View {
    let model: GameSetupPlacementModel
    let draft: GameBoardCommitDraft?
    let onSettingsTap: () -> Void
    let animates: Bool
    let onHelp: (GameHelpTopic) -> Void

    var body: some View {
        let topic = GameHelpTopic(model: model)
        HStack(spacing: 5) {
            Button("Settings", systemImage: "gearshape.fill", action: onSettingsTap)
                .labelStyle(.iconOnly)
                .accessibilityIdentifier("uls.tabletop.settings")
                .font(.system(size: 20, weight: .semibold))
                .frame(width: 44, height: 44)

            VStack(spacing: 1) {
                Text(model.title)
                    .font(.headline.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.74)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("uls.setup.status")
                    .overlay(alignment: .trailing) {
                        if let topic {
                            GameHelpButton(topic: topic, animates: animates, symbolSize: 16) { onHelp(topic) }
                                .id(topic)
                                .offset(x: 44 + 5)
                        }
                    }

                if let instruction = model.instruction(for: draft) {
                    Text(instruction)
                        .font(.caption)
                        .foregroundStyle(GamePhysicalTurnPalette.secondaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                        .accessibilityIdentifier("uls.setup.instruction")
                }
            }
            .multilineTextAlignment(.center)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .frame(maxWidth: .infinity, minHeight: 44)

            // Mirror Settings. The help target starts at the actual title edge,
            // independent of the width of the instruction below it.
            Color.clear.frame(width: 44, height: 44).accessibilityHidden(true)
        }
        .buttonStyle(.plain)
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .padding(.horizontal, 4)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.setup.topBar")
    }
}
