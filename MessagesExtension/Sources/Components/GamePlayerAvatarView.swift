import SwiftUI

struct GamePlayerAvatarView: View {
    private let name: String
    private let tint: GamePlayerTint
    private let size: CGFloat

    init(player: GameInfoPlayerSummary, size: CGFloat = 20) {
        self.init(player.displayName, tint: player.playerTint, size: size)
    }

    init(_ name: String, tint: GamePlayerTint, size: CGFloat) {
        self.name = name
        self.tint = tint
        self.size = size
    }

    var body: some View {
        ZStack {
            Circle().fill(GameTheme.surfaceRaised)
            Circle().strokeBorder(Color(red: tint.red, green: tint.green,
                                        blue: tint.blue), lineWidth: size > 30 ? 3 : 2)
            Text(String(name.prefix(1)).uppercased())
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
