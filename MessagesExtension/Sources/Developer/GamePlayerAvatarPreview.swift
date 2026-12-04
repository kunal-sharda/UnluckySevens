#if DEBUG
import SwiftUI

struct GamePlayerAvatarPreview: View {
    let player: GameInfoPlayerSummary
    var size: CGFloat = 20

    var body: some View {
        ZStack {
            Circle().fill(GamePhysicalTurnPalette.primaryText)
            Circle().strokeBorder(Color(red: player.playerTint.red, green: player.playerTint.green,
                                        blue: player.playerTint.blue), lineWidth: size > 30 ? 3 : 2)
            Text(String(player.displayName.prefix(1)).uppercased())
                .font(size > 30 ? .title2.weight(.semibold) : .caption2.weight(.bold))
                .foregroundStyle(GameTheme.felt)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
#endif
