#if DEBUG
import SwiftUI

/// Extra seats are presentation fixtures only; game membership remains unchanged.
struct GameCornerPlayerTabsPreview: View {
    let players: [GameInfoPlayerSummary]
    let hiddenPoints: Int
    let onSelect: (GameInfoPlayerSummary) -> Void

    private var seatCount: Int { max(players.count, UserDefaults.standard.integer(forKey: "uls.debug.cornerSeatCount")) }
    private var opponents: [GameInfoPlayerSummary] {
        var result = players.filter { !$0.isLocalPlayer }
        if seatCount >= 5 { result.append(stressPlayer("preview-five", "Mina", 5)) }
        if seatCount >= 6 { result.append(stressPlayer("preview-six", "Omar", usesScoreBadge ? 10 : 4)) }
        return result
    }

    private var crowded: Bool { seatCount >= 5 }
    private var usesScoreBadge: Bool { UserDefaults.standard.bool(forKey: "uls.debug.cornerScoreBadge") }

    private var avatarsOnly: Bool { UserDefaults.standard.bool(forKey: "uls.debug.cornerAvatarsOnly") }

    var body: some View {
        GeometryReader { geometry in
            let columns: CGFloat = usesScoreBadge && !crowded ? 2 : 3
            let preferredWidth: CGFloat = usesScoreBadge ? (crowded ? 112 : 140) : (crowded ? 96 : 108)
            let width = min(preferredWidth, (geometry.size.width - (columns - 1) * 8) / columns)
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    if let first = opponents.first { tab(first, width: width, top: true, leading: true) }
                    Spacer(minLength: 8)
                    if opponents.count >= 5 {
                        tab(opponents[4], width: width, top: true)
                        Spacer(minLength: 8)
                    }
                    if opponents.count >= 2 { tab(opponents[1], width: width, top: true, trailing: true) }
                }
                Spacer(minLength: 0)
                HStack(spacing: 0) {
                    if opponents.count >= 3 { tab(opponents[2], width: width, top: false, leading: true) }
                    Spacer(minLength: 8)
                    if let local = players.first(where: \.isLocalPlayer) {
                        tab(local, width: width, top: false, trailing: opponents.count == 3)
                    }
                    if opponents.count == 2 { Spacer(minLength: 8) }
                    if opponents.count >= 4 {
                        Spacer(minLength: 8)
                        tab(opponents[3], width: width, top: false, trailing: true)
                    }
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: GameTheme.largeRadius + 8))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.preview.cornerSeats")
    }

    private func tab(_ player: GameInfoPlayerSummary, width: CGFloat, top: Bool, leading: Bool = false, trailing: Bool = false) -> some View {
        let points = player.victoryPoints + (player.isLocalPlayer ? hiddenPoints : 0)
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: top ? (leading ? GameTheme.largeRadius + 8 : 0) : (leading ? 0 : 18),
            bottomLeadingRadius: top ? (leading ? 0 : 18) : (leading ? GameTheme.largeRadius + 8 : 0),
            bottomTrailingRadius: top ? (trailing ? 0 : 18) : (trailing ? GameTheme.largeRadius + 8 : 0),
            topTrailingRadius: top ? (trailing ? GameTheme.largeRadius + 8 : 0) : (trailing ? 0 : 18))
        return Button { onSelect(player) } label: {
            if avatarsOnly {
                ZStack(alignment: trailing ? .bottomLeading : .bottomTrailing) {
                    GamePlayerAvatarView(player: player, size: 32)
                        .overlay {
                            if player.isCurrentPlayer {
                                Circle().strokeBorder(Color(red: 0.94, green: 0.77, blue: 0.27), lineWidth: 2)
                                    .padding(-4)
                            }
                        }
                    scoreCircle(points)
                        .offset(x: trailing ? -3 : 3, y: 3)
                }
                .frame(width: 36, height: 36)
                .frame(width: 60, height: 52)
                .contentShape(Rectangle())
            } else {
                HStack(spacing: 4) {
                    GamePlayerAvatarView(player: player, size: crowded ? 16 : 18)
                    Text(player.isLocalPlayer ? "You" : player.displayName)
                        .lineLimit(1)
                        .frame(maxWidth: usesScoreBadge ? .infinity : nil, alignment: .leading)
                    if usesScoreBadge {
                        scoreCircle(points)
                            .padding(.trailing, trailing ? 2 : 0)
                    } else {
                        Spacer(minLength: 0)
                        Text("\(points) VP").fixedSize().monospacedDigit()
                    }
                }
                .font(.caption2.weight(.semibold))
                .foregroundStyle(GamePhysicalTurnPalette.nameTileInk)
                .padding(.horizontal, crowded ? 6 : 8)
                .frame(width: width, height: crowded ? 30 : 36)
                .background(GamePhysicalTurnPalette.nameTileFill, in: shape)
                .overlay {
                    if player.isCurrentPlayer {
                        shape.strokeBorder(Color(red: 0.94, green: 0.77, blue: 0.27), lineWidth: 2)
                    }
                }
                .frame(height: 44, alignment: top ? .top : .bottom)
                .contentShape(Rectangle())
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(player.isLocalPlayer ? "You" : player.displayName)
        .accessibilityValue("\(points) VP" + (player.isCurrentPlayer ? ", current turn" : ""))
        .accessibilityHint("Opens player details")
        .accessibilityIdentifier("uls.preview.cornerSeat.\(player.id)")
    }

    private func scoreCircle(_ points: Int) -> some View {
        Text("\(points)")
            .font(.caption2.weight(.bold))
            .monospacedDigit()
            .foregroundStyle(GameTheme.ink)
            .frame(width: 18, height: 18)
            .background(Color(red: 0.78, green: 0.68, blue: 0.43), in: Circle())
            .fixedSize()
    }

    private func stressPlayer(_ id: String, _ name: String, _ points: Int) -> GameInfoPlayerSummary {
        GameInfoPlayerSummary(id: id, displayName: name,
            playerTint: GamePlayerTint(red: id == "preview-five" ? 0.52 : 0.28, green: 0.50, blue: 0.55),
            victoryPoints: points, resourceCardCount: 8, developmentCardCount: 2,
            isCurrentPlayer: false, isLocalPlayer: false, knightsPlayedCount: 1, awardLabels: [])
    }
}
#endif
