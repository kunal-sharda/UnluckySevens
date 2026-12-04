#if DEBUG
import SwiftUI

/// Opponents share a public panel; the private score belongs beside the local hand.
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
    private var compact: Bool { opponents.count > 3 }

    var body: some View {
        VStack(spacing: 4) {
            HStack(alignment: .bottom, spacing: 4) {
                ForEach(opponents) { player in
                    Button { onSelect(player) } label: {
                        opponentCell(player)
                            .frame(maxWidth: .infinity)
                            .frame(height: isExpanded ? (compact ? 88 : 58) : 44)
                            .contentShape(Rectangle())
                            .overlay(turnOutline(player))
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(player.displayName)
                    .accessibilityValue((isExpanded ? "\(player.victoryPoints) VP, \(player.resourceCardCount) resource cards, \(player.developmentCardCount) dev cards held, \(player.knightsPlayedCount) Knights played" : "Player info collapsed") + (player.isCurrentPlayer ? ", current turn" : ""))
                    .accessibilityHint("Opens player details")
                    .accessibilityIdentifier("uls.preview.opponent.\(player.id)")
                }
                Button {
                    isExpanded.toggle()
                } label: {
                    Image(systemName: isExpanded ? "chevron.down" : "chevron.up")
                        .font(.caption.weight(.semibold))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(isExpanded ? "Collapse player info" : "Expand player info")
                .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")
                .accessibilityIdentifier("uls.preview.opponents.toggle")
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Color(red: 0.16, green: 0.20, blue: 0.17), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(GamePhysicalTurnPalette.primaryText.opacity(0.18), lineWidth: 1))
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("uls.preview.opponents")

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
                        Text("\(local.victoryPoints) shown + \(hiddenPoints) hidden")
                            .font(.caption2)
                        count(local.knightsPlayedCount, "shield")
                        Image(systemName: "chevron.up").font(.caption2)
                    }
                    .lineLimit(1)
                    .padding(.horizontal, 4)
                    .frame(height: 44)
                    .contentShape(Rectangle())
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Your score")
                .accessibilityValue("\(local.victoryPoints + hiddenPoints) VP, \(local.victoryPoints) shown, \(hiddenPoints) hidden, \(local.knightsPlayedCount) Knights played" + (local.isCurrentPlayer ? ", current turn" : ""))
                .accessibilityHint("Opens your player details")
                .accessibilityIdentifier("uls.preview.personalScore")
            }
        }
        .frame(maxWidth: isStress ? 320 : .infinity)
        .font(.caption2)
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .buttonStyle(.plain)
    }

    private func opponentCell(_ player: GameInfoPlayerSummary) -> some View {
        VStack(spacing: compact ? 3 : 5) {
            HStack(spacing: 4) {
                GamePlayerAvatarPreview(player: player, size: isExpanded || compact ? 16 : 20)
                Text(player.displayName).font(.caption2.weight(.semibold)).lineLimit(1)
                if isExpanded && !compact {
                    Spacer(minLength: 0)
                    Text("\(player.victoryPoints) VP").fixedSize()
                }
            }
            if isExpanded {
                if compact { Text("\(player.victoryPoints) VP").font(.caption2.weight(.semibold)) }
                HStack(spacing: compact ? 4 : 6) {
                    count(player.resourceCardCount, "rectangle.stack")
                    count(player.developmentCardCount, "rectangle.portrait")
                    if !compact { count(player.knightsPlayedCount, "shield") }
                }
                if compact { count(player.knightsPlayedCount, "shield") }
            }
        }.padding(.horizontal, 1)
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
