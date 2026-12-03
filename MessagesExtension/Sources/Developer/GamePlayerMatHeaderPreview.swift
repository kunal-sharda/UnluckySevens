#if DEBUG
import SwiftUI

struct GamePlayerMatHeaderPreview: View {
    let players: [GameInfoPlayerSummary]
    let subtitle: String
    let onSettings: () -> Void
    let onPlayers: () -> Void
    let onEndTurn: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Button(action: onPlayers) {
                HStack(spacing: 8) {
                    ForEach(players) { player in
                        VStack(spacing: 3) {
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(Color(red: player.playerTint.red, green: player.playerTint.green, blue: player.playerTint.blue))
                                    .frame(width: 8, height: 8)
                                Text(player.isLocalPlayer ? "You" : player.displayName)
                                    .font(.caption.weight(player.isCurrentPlayer ? .bold : .medium))
                                    .lineLimit(1)
                            }
                            Text("\(player.victoryPoints) VP")
                                .font(.caption2)
                                .foregroundStyle(GamePhysicalTurnPalette.secondaryText)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 5)
                        .overlay(alignment: .bottom) {
                            Capsule().fill(GamePhysicalTurnPalette.selectedKeyline)
                                .frame(width: 16, height: 2)
                                .opacity(player.isCurrentPlayer ? 1 : 0)
                        }
                    }
                }
                .frame(height: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("uls.preview.playerStrip")
            .accessibilityLabel("Players and game information")
            .accessibilityValue(players.map { "\($0.displayName), \($0.victoryPoints) VP\($0.isCurrentPlayer ? ", current turn" : "")" }.joined(separator: "; "))

            HStack(spacing: 8) {
                Button("Settings", systemImage: "gearshape.fill", action: onSettings)
                    .labelStyle(.iconOnly)
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
                VStack(alignment: .leading, spacing: 1) {
                    Text("Your turn").font(.subheadline.weight(.semibold))
                    Text(subtitle).font(.caption2)
                        .foregroundStyle(GamePhysicalTurnPalette.secondaryText)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier("uls.turn.status")
                Button(action: onEndTurn) {
                    Text("End turn")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                        .padding(.horizontal, 12)
                        .frame(height: 30)
                        .background(GamePhysicalTurnPalette.primaryText.opacity(0.10), in: RoundedRectangle(cornerRadius: 8))
                        .frame(height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityIdentifier("uls.turnObject.endTurn")
                .accessibilityHint("Opens end-turn confirmation")
            }
            .buttonStyle(.plain)
            .frame(height: 40)
        }
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .frame(height: 84)
    }
}
#endif
