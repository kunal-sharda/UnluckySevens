#if DEBUG
import SwiftUI

/// One stable row for every player; only the current turn receives a frame.
struct GameBottomRosterPreview: View {
    let players: [GameInfoPlayerSummary]
    let onPlayers: () -> Void

    // Rotate once around the local seat, preserving turn order across turns.
    private var seatedPlayers: [GameInfoPlayerSummary] {
        guard let local = players.firstIndex(where: \.isLocalPlayer) else { return players }
        return Array(players[local...]) + Array(players[..<local])
    }

    var body: some View {
        HStack(spacing: 4) {
            ForEach(seatedPlayers) { player in
                Button(action: onPlayers) {
                    VStack(spacing: 3) {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color(red: player.playerTint.red, green: player.playerTint.green, blue: player.playerTint.blue))
                                .frame(width: 7, height: 7)
                            Text(player.isLocalPlayer ? "You" : player.displayName)
                                .font(.caption.weight(.semibold))
                                .lineLimit(1)
                        }
                        Text("\(player.victoryPoints) VP")
                            .font(.caption2.weight(.semibold)).monospacedDigit()
                        Text("\(player.resourceCardCount) hand · \(player.developmentCardCount) dev")
                            .font(.caption2.width(.condensed)).monospacedDigit()
                            .lineLimit(1)
                    }
                    .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                    .padding(.horizontal, 4)
                    .frame(maxWidth: .infinity)
                    .frame(height: 60)
                    .contentShape(Rectangle())
                    .overlay {
                        if player.isCurrentPlayer {
                            RoundedRectangle(cornerRadius: 8)
                                .strokeBorder(Color(red: 0.94, green: 0.77, blue: 0.27), lineWidth: 2)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(player.displayName + (player.isLocalPlayer ? ", you" : ""))
                .accessibilityValue("\(player.victoryPoints) VP, \(player.resourceCardCount) hand, \(player.developmentCardCount) dev\(player.isCurrentPlayer ? ", current turn" : "")")
                .accessibilityHint("Opens player details")
                .accessibilityIdentifier("uls.preview.seat.\(player.id)")
            }
        }
    }
}
#endif
