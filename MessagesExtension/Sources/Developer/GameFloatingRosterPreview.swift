#if DEBUG
import SwiftUI

/// Public player summaries stay anchored to the viewport as the map moves.
struct GameFloatingRosterPreview: View {
    let players: [GameInfoPlayerSummary]
    let onPlayers: () -> Void

    var body: some View {
        Button(action: onPlayers) {
            HStack(spacing: 12) {
                ForEach(players) { player in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color(red: player.playerTint.red, green: player.playerTint.green, blue: player.playerTint.blue))
                                .frame(width: 8, height: 8)
                                .overlay(Circle().strokeBorder(GameTheme.surface.opacity(0.6), lineWidth: 0.5))
                            Text(player.displayName)
                                .font(.caption.weight(player.isCurrentPlayer ? .bold : .medium))
                                .lineLimit(1)
                            Spacer(minLength: 0)
                            Text("\(player.victoryPoints) VP").font(.caption2.weight(.semibold))
                                .fixedSize()
                        }
                        Text("\(player.resourceCardCount) hand · \(player.developmentCardCount) dev")
                            .font(.caption2).monospacedDigit().lineLimit(1)
                            .foregroundStyle(GameTheme.surface.opacity(0.85))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .foregroundStyle(GameTheme.surface)
            .padding(.horizontal, 12)
            .frame(height: 48)
            .background(GameTheme.felt, in: RoundedRectangle(cornerRadius: 10))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Players and game information")
        .accessibilityValue(players.map {
            "\($0.displayName), \($0.victoryPoints) VP, \($0.resourceCardCount) hand, \($0.developmentCardCount) dev\($0.isCurrentPlayer ? ", current turn" : "")"
        }.joined(separator: "; "))
        .accessibilityIdentifier("uls.preview.floatingRoster")
    }
}
#endif
