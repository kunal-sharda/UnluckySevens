#if DEBUG
import SwiftUI

/// Orthographic wooden labels: no tilt, side face, or cast shadow.
struct GamePlayerSeatTabPreview: View {
    let player: GameInfoPlayerSummary
    var width: CGFloat = 124
    let onPlayers: () -> Void

    var body: some View {
        Button(action: onPlayers) {
            VStack(spacing: 2) {
                HStack(spacing: 5) {
                    Circle()
                        .fill(Color(red: player.playerTint.red, green: player.playerTint.green, blue: player.playerTint.blue))
                        .frame(width: 8, height: 8)
                        .overlay(Circle().strokeBorder(GameTheme.surface.opacity(0.6), lineWidth: 0.5))
                    Text(player.displayName)
                        .font(.caption.weight(player.isCurrentPlayer ? .bold : .medium))
                        .lineLimit(1)
                    Spacer(minLength: 2)
                    Text("\(player.victoryPoints) VP")
                        .font(.caption2.weight(.semibold)).fixedSize()
                }
                .padding(.horizontal, 9)
                .frame(height: 28)
                .background(GamePhysicalTurnPalette.nameTileFill, in: RoundedRectangle(cornerRadius: 4))
                .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(GamePhysicalTurnPalette.nameTileEdge, lineWidth: 1))
                Text("\(player.resourceCardCount) hand · \(player.developmentCardCount) dev")
                    .font(.caption2).monospacedDigit().lineLimit(1)
            }
            .foregroundStyle(GamePhysicalTurnPalette.primaryText)
            .frame(width: width, height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(player.displayName + (player.isLocalPlayer ? ", you" : ""))
        .accessibilityValue("\(player.victoryPoints) VP, \(player.resourceCardCount) hand, \(player.developmentCardCount) dev\(player.isCurrentPlayer ? ", current turn" : "")")
        .accessibilityHint("Opens player details")
        .accessibilityIdentifier("uls.preview.seat.\(player.id)")
    }
}

struct GameOpponentSeatsPreview: View {
    let players: [GameInfoPlayerSummary]
    let onPlayers: () -> Void

    private var opponents: [GameInfoPlayerSummary] { players.filter { !$0.isLocalPlayer } }

    var body: some View {
        HStack(spacing: 8) {
            ForEach(Array(opponents.enumerated()), id: \.element.id) { index, player in
                if index > 0 { Spacer(minLength: 0) }
                GamePlayerSeatTabPreview(player: player, width: opponents.count > 2 ? 98 : 124, onPlayers: onPlayers)
            }
        }
    }
}
#endif
