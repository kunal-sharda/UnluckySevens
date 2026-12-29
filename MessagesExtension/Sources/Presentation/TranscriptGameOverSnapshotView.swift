import SwiftUI

struct TranscriptGameOverSnapshotView: View {
    let visual: TranscriptGameOverVisual
    let boardImage: UIImage

    private let scoreHeight: CGFloat = 48
    private let gold = Color(red: 1, green: 0.81, blue: 0.29)

    var body: some View {
        VStack(spacing: 0) {
            Image(uiImage: boardImage)
                .resizable()
                .scaledToFit()
                .frame(height: TranscriptBubbleImageRenderer.imageSize.height - scoreHeight)
                .frame(maxWidth: .infinity)
                .background(Color(uiColor: GameBoardPalette.sceneBackground))
                .accessibilityHidden(true)

            HStack(spacing: 0) {
                ForEach(visual.scores) { score in
                    let won = visual.winnerIDs.contains(score.id)
                    HStack(spacing: visual.scores.count > 3 ? 3 : 5) {
                        GamePlayerAvatarView(score.displayName,
                            tint: GameScreenModelBuilder.playerTint(for: score.id, roster: visual.renderModel.playerOrder),
                            size: visual.scores.count > 3 ? 21 : 24)
                            .overlay(alignment: .top) {
                                if won {
                                    Image(systemName: "crown.fill")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundStyle(gold)
                                        .offset(y: -12)
                                }
                            }
                        TranscriptPlayerName(name: score.displayName, names: visual.scores.map(\.displayName))
                        Text("\(score.points)")
                            .font(.headline.monospacedDigit())
                            .fixedSize()
                            .foregroundStyle(won ? gold : GamePhysicalTurnPalette.primaryText)
                    }
                    .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 8)
            .padding(.top, visual.winnerIDs.isEmpty ? 0 : 5)
            .frame(height: scoreHeight)
        }
        .frame(
            width: TranscriptBubbleImageRenderer.imageSize.width,
            height: TranscriptBubbleImageRenderer.imageSize.height
        )
        .background(GameTheme.felt)
        .environment(\.colorScheme, .dark)
        // Like production bubble artwork, scalable reading remains in Messages copy.
        .environment(\.dynamicTypeSize, .large)
    }
}
