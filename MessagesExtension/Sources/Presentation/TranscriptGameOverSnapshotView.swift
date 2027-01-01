import SwiftUI

struct TranscriptGameOverSnapshotView: View {
    let visual: TranscriptGameOverVisual
    let boardImage: UIImage

    var body: some View {
        let standings = visual.standings
        let canvas = TranscriptBubbleImageRenderer.imageSize
        ZStack {
            Image(uiImage: boardImage).accessibilityHidden(true)
            ForEach(Array(standings.enumerated()), id: \.element.id) { index, score in
                // The top outside corners belong to the Messages icon and close button.
                let top = index == 1 || (standings.count == 4 && index == 2)
                let left = index == 0 || (standings.count > 2 && index == 1)
                plaque(score, top: top, left: left)
                    .frame(width: canvas.width, height: canvas.height,
                           alignment: Alignment(horizontal: left ? .leading : .trailing,
                                                vertical: top ? .top : .bottom))
            }
        }
        .frame(width: canvas.width, height: canvas.height)
        .environment(\.colorScheme, .dark)
        .environment(\.dynamicTypeSize, .large)
    }

    private func plaque(_ score: TranscriptGameOverScore, top: Bool, left: Bool) -> some View {
        let won = visual.winnerIDs.contains(score.id)
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: !top && !left ? 18 : 0, bottomLeadingRadius: top && !left ? 18 : 0,
            bottomTrailingRadius: top && left ? 18 : 0, topTrailingRadius: !top && left ? 18 : 0
        )
        return VStack(spacing: 2) {
            HStack(spacing: top ? 3 : 5) {
                if won {
                    Image(systemName: "crown.fill").font(.system(size: 15))
                } else {
                    GamePlayerAvatarView(score.displayName,
                        tint: GameScreenModelBuilder.playerTint(for: score.id, roster: visual.renderModel.playerOrder),
                        size: top ? 17 : 20)
                }
                Text(String(score.points))
                    .font(.system(size: top ? 18 : 21, weight: .bold).monospacedDigit())
            }
            .offset(x: top ? (left ? 23 : -23) : 0)
            TranscriptPlayerName(name: score.displayName, names: visual.scores.map(\.displayName))
                .padding(.horizontal, 6)
                .offset(y: top ? 3 : 0)
        }
        .frame(width: 94, height: 57)
        .foregroundStyle(won ? GamePhysicalTurnPalette.nameTileFill : GamePhysicalTurnPalette.primaryText)
        .background(won ? Color(red: 1, green: 0.83, blue: 0.46) : GamePhysicalTurnPalette.nameTileFill, in: shape)
        .overlay(shape.strokeBorder(.black.opacity(0.16), lineWidth: 1))
    }
}
