#if DEBUG
import SwiftUI

/// One disclosure reveals the table; only the local total remains beside the hand.
struct GamePlayerTablePreview: View {
    let players: [GameInfoPlayerSummary]
    let hiddenPoints: Int
    let onSelect: (GameInfoPlayerSummary) -> Void

    @State private var isExpanded = false

    private var isStress: Bool { UserDefaults.standard.bool(forKey: "uls.debug.sixPlayerRoster") }
    private var opponents: [GameInfoPlayerSummary] {
        let others = players.filter { !$0.isLocalPlayer }
        guard isStress else { return others }
        return others + [stressPlayer("preview-five", "Mina", 5), stressPlayer("preview-six", "Omar", 4)]
    }
    private var tablePlayers: [GameInfoPlayerSummary] {
        players.filter(\.isLocalPlayer) + opponents
    }

    var body: some View {
        VStack(spacing: 4) {
            if isExpanded {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                    ForEach(tablePlayers) { player in
                        Button { onSelect(player) } label: {
                            playerCell(player)
                                .frame(maxWidth: .infinity)
                                .frame(height: 68)
                                .contentShape(Rectangle())
                                .overlay(turnOutline(player))
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(player.displayName)
                        .accessibilityValue(playerSummary(player))
                        .accessibilityHint("Opens player details")
                        .accessibilityIdentifier("uls.preview.opponent.\(player.id)")
                    }
                }
                .padding(6)
                .background(Color(red: 0.16, green: 0.20, blue: 0.17), in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(GamePhysicalTurnPalette.primaryText.opacity(0.18), lineWidth: 1))
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("uls.preview.opponents")
            }

            HStack(spacing: 24) {
                if let local = players.first(where: \.isLocalPlayer) {
                    Button { onSelect(local) } label: {
                        HStack(spacing: 6) {
                            GamePlayerAvatarPreview(player: local, size: 18)
                                .padding(3)
                                .overlay {
                                    if local.isCurrentPlayer {
                                        Circle().strokeBorder(Color(red: 0.94, green: 0.77, blue: 0.27), lineWidth: 2)
                                    }
                                }
                            Text("\(local.victoryPoints + hiddenPoints) VP")
                                .font(.caption.weight(.semibold))
                        }
                        .frame(height: 44)
                        .contentShape(Rectangle())
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Your score")
                    .accessibilityValue("\(local.victoryPoints + hiddenPoints) VP" + (local.isCurrentPlayer ? ", current turn" : ""))
                    .accessibilityHint("Opens your player details")
                    .accessibilityIdentifier("uls.preview.personalScore")
                }
                Button {
                    isExpanded.toggle()
                } label: {
                    HStack(spacing: 5) {
                        Text("Players")
                        Image(systemName: isExpanded ? "chevron.down" : "chevron.up")
                    }
                    .font(.caption.weight(.semibold))
                    .frame(height: 44)
                    .contentShape(Rectangle())
                }
                .accessibilityLabel(isExpanded ? "Collapse player info" : "Expand player info")
                .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")
                .accessibilityIdentifier("uls.preview.opponents.toggle")
            }
            .lineLimit(1)
        }
        .frame(maxWidth: isStress ? 320 : .infinity)
        .font(.caption2)
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .buttonStyle(.plain)
    }

    private func playerCell(_ player: GameInfoPlayerSummary) -> some View {
        VStack(spacing: 5) {
            HStack(spacing: 4) {
                GamePlayerAvatarPreview(player: player, size: 16)
                Text(player.isLocalPlayer ? "You" : player.displayName)
                    .font(.caption2.weight(.semibold)).lineLimit(1)
                Spacer(minLength: 0)
                Text("\(player.victoryPoints + (player.isLocalPlayer ? hiddenPoints : 0)) VP").fixedSize()
            }
            HStack(spacing: 10) {
                count(player.resourceCardCount, "rectangle.stack")
                count(player.developmentCardCount, "rectangle.portrait")
                count(player.knightsPlayedCount, "shield")
                Spacer(minLength: 0)
            }
            if player.isLocalPlayer {
                Text("\(player.victoryPoints) shown + \(hiddenPoints) hidden")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }.padding(.horizontal, 8)
    }

    private func playerSummary(_ player: GameInfoPlayerSummary) -> String {
        let points = player.isLocalPlayer
            ? "\(player.victoryPoints + hiddenPoints) VP, \(player.victoryPoints) shown, \(hiddenPoints) hidden"
            : "\(player.victoryPoints) VP"
        return "\(points), \(player.resourceCardCount) resource cards, \(player.developmentCardCount) dev cards held, \(player.knightsPlayedCount) Knights played" + (player.isCurrentPlayer ? ", current turn" : "")
    }

    private func count(_ value: Int, _ icon: String) -> some View {
        HStack(spacing: 2) { Image(systemName: icon); Text("\(value)").monospacedDigit() }
    }

    @ViewBuilder private func turnOutline(_ player: GameInfoPlayerSummary) -> some View {
        if player.isCurrentPlayer {
            RoundedRectangle(cornerRadius: 7).strokeBorder(Color(red: 0.94, green: 0.77, blue: 0.27), lineWidth: 2)
        }
    }

    private func stressPlayer(_ id: String, _ name: String, _ points: Int) -> GameInfoPlayerSummary {
        GameInfoPlayerSummary(id: id, displayName: name,
            playerTint: GamePlayerTint(red: id == "preview-five" ? 0.52 : 0.28, green: 0.50, blue: 0.55),
            victoryPoints: points, resourceCardCount: 8, developmentCardCount: 2,
            isCurrentPlayer: false, isLocalPlayer: false, knightsPlayedCount: 1, awardLabels: [])
    }
}
#endif
