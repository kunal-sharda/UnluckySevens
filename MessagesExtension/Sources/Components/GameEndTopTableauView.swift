import SwiftUI

struct GameEndTopTableauView: View {
    let model: GameEndScreenModel

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: GameTheme.inlineSpacing) {
                    GameEndOutcomeHeaderView(model: model)
                    GameEndDevelopmentCardSpreadView(
                        groups: model.localDevelopmentCardGroups
                    )
                }
            } else {
                HStack(spacing: GameTheme.blockSpacing) {
                    GameEndOutcomeHeaderView(model: model)
                        .layoutPriority(1)

                    GameEndDevelopmentCardSpreadView(
                        groups: model.localDevelopmentCardGroups
                    )
                    .fixedSize(horizontal: true, vertical: false)
                }
            }
        }
        .padding(.horizontal, GameTheme.shellPadding)
        .frame(maxWidth: .infinity)
    }
}
