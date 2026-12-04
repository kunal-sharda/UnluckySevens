#if DEBUG
import SwiftUI

/// A single opaque scorecard. Six summaries are a presentation stress fixture only.
struct GameBottomRosterPreview: View {
    let players: [GameInfoPlayerSummary]
    let onPlayers: () -> Void

    private var isCompactStress: Bool { UserDefaults.standard.bool(forKey: "uls.debug.sixPlayerRoster") }

    private var seatedPlayers: [GameInfoPlayerSummary] {
        let local = players.firstIndex(where: \.isLocalPlayer) ?? 0
        let ordered = Array(players[local...]) + Array(players[..<local])
        guard isCompactStress else { return ordered }
        return ordered + [
            stressPlayer(id: "preview-five", name: "Mina", tint: GamePlayerTint(red: 0.52, green: 0.38, blue: 0.66), points: 5),
            stressPlayer(id: "preview-six", name: "Omar", tint: GamePlayerTint(red: 0.28, green: 0.58, blue: 0.38), points: 4)
        ]
    }

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: seatedPlayers.count == 4 ? 2 : 3), spacing: 4) {
            ForEach(seatedPlayers) { player in
                Button(action: onPlayers) {
                    VStack(spacing: 5) {
                        HStack(spacing: 4) {
                            ZStack {
                                Circle().fill(GamePhysicalTurnPalette.primaryText)
                                Circle().strokeBorder(Color(red: player.playerTint.red, green: player.playerTint.green, blue: player.playerTint.blue), lineWidth: 2)
                                Text(String(player.displayName.prefix(1)).uppercased())
                                    .font(.caption2.weight(.bold)).foregroundStyle(GameTheme.felt)
                            }.frame(width: 20, height: 20)
                            Text(player.isLocalPlayer ? "You" : player.displayName)
                                .font(.caption2.weight(.semibold)).lineLimit(1)
                            Spacer(minLength: 0)
                            Text("\(player.victoryPoints) VP").font(.caption2.weight(.semibold)).fixedSize()
                        }
                        HStack(spacing: 6) {
                            count(player.resourceCardCount, icon: "rectangle.stack", label: "Resource cards")
                            count(player.developmentCardCount, icon: "rectangle.portrait", label: "Development cards held")
                            count(player.knightsPlayedCount, icon: "shield", label: "Knights played")
                        }.font(.caption2).monospacedDigit()
                    }
                    .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                    .padding(.horizontal, 5)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .contentShape(Rectangle())
                    .overlay {
                        if player.isCurrentPlayer {
                            RoundedRectangle(cornerRadius: 7)
                                .strokeBorder(Color(red: 0.94, green: 0.77, blue: 0.27), lineWidth: 2)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(player.displayName + (player.isLocalPlayer ? ", you" : ""))
                .accessibilityValue("\(player.victoryPoints) VP, \(player.resourceCardCount) hand, \(player.developmentCardCount) dev, \(player.knightsPlayedCount) Knights played\(player.isCurrentPlayer ? ", current turn" : "")")
                .accessibilityHint("Opens player details")
                .accessibilityIdentifier("uls.preview.seat.\(player.id)")
            }
        }
        .padding(6)
        .frame(maxWidth: isCompactStress ? 320 : .infinity)
        .background(Color(red: 0.16, green: 0.20, blue: 0.17), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(GamePhysicalTurnPalette.primaryText.opacity(0.18), lineWidth: 1))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.preview.rosterPanel")
    }

    private func count(_ value: Int, icon: String, label: String) -> some View {
        HStack(spacing: 2) { Image(systemName: icon); Text("\(value)") }
            .accessibilityLabel("\(label): \(value)")
    }

    private func stressPlayer(id: String, name: String, tint: GamePlayerTint, points: Int) -> GameInfoPlayerSummary {
        GameInfoPlayerSummary(id: id, displayName: name, playerTint: tint, victoryPoints: points,
            resourceCardCount: 8, developmentCardCount: 2, isCurrentPlayer: false, isLocalPlayer: false,
            knightsPlayedCount: 1, awardLabels: [])
    }
}
#endif
