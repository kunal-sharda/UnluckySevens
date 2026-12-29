import SwiftUI

struct GamePlayerAvatarView: View {
    let player: GameInfoPlayerSummary
    var size: CGFloat = 20

    var body: some View {
        ZStack {
            Circle().fill(GameTheme.surfaceRaised)
            Circle().strokeBorder(Color(red: player.playerTint.red, green: player.playerTint.green,
                                        blue: player.playerTint.blue), lineWidth: size > 30 ? 3 : 2)
            Text(String(player.displayName.prefix(1)).uppercased())
                .font(size > 30 ? .title2.weight(.semibold) : .caption2.weight(.bold))
                .lineLimit(1)
                .minimumScaleFactor(0.35)
                .frame(width: size - 4, height: size - 4)
                .foregroundStyle(GameTheme.felt)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
