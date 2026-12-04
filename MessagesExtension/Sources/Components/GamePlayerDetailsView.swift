import SwiftUI

struct GamePlayerDetailsView: View {
    let model: GamePlayerDetailsModel
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                GamePlayerAvatarView(player: model.player, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text(model.player.displayName)
                        .font(.title2.weight(.semibold))
                        .lineLimit(2)
                    if model.player.isLocalPlayer || model.player.isCurrentPlayer {
                        Text(model.player.isLocalPlayer
                             ? (model.player.isCurrentPlayer ? "You · Current turn" : "You")
                             : "Current turn").font(.caption)
                    }
                }
                Spacer(minLength: 0)
                Button("Close player details", systemImage: "xmark", action: onClose)
                    .labelStyle(.iconOnly).font(.headline)
                    .frame(width: 44, height: 44).contentShape(Rectangle())
                    .accessibilityIdentifier("uls.playerDetails.close")
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("\(model.totalVictoryPoints) VP").font(.title.weight(.semibold))
                        Spacer(minLength: 8)
                        if let hidden = model.hiddenVictoryPoints {
                            Text("\(model.player.victoryPoints) shown + \(hidden) hidden")
                                .font(.caption)
                                .accessibilityIdentifier("uls.playerDetails.privateScore")
                        } else {
                            Text("Shown points").font(.caption)
                        }
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(model.player.isLocalPlayer ? "Your score" : "Shown score")
                    .accessibilityValue(scoreDescription)
                    .accessibilityIdentifier("uls.playerDetails.score")
                    HStack(spacing: 20) {
                        Label("\(model.player.resourceCardCount) resources", systemImage: "rectangle.stack")
                        Label("\(model.player.developmentCardCount) dev cards held", systemImage: "rectangle.portrait")
                    }
                    .font(.caption.weight(.medium))
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Cards held")
                    .accessibilityValue("\(model.player.resourceCardCount) resource cards, \(model.player.developmentCardCount) development cards")
                    .accessibilityIdentifier("uls.playerDetails.heldCards")
                    VStack(spacing: 12) {
                        award("Longest Road", icon: "point.topleft.down.to.point.bottomright.curvepath",
                              value: "\(model.roadLength) roads", held: model.player.awardLabels.contains("Longest Road"))
                        Divider()
                        award("Largest Army", icon: "shield", value: "\(model.player.knightsPlayedCount) knights",
                              held: model.player.awardLabels.contains("Largest Army"))
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Cards played").font(.headline)
                        HStack(alignment: .top, spacing: 4) {
                            ForEach(GameDevCardVisualKind.allCases, id: \.self) { kind in
                                playedCard(kind)
                            }
                        }
                    }
                    Divider()
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("Win rate").font(.headline)
                            Spacer()
                            Text(model.winRate).font(.headline).monospacedDigit()
                        }
                        Text(model.savedDecidedGames == 0 ? "No finished games saved on this device"
                             : "\(model.savedWins) wins · \(model.savedDecidedGames) games saved on this device")
                            .font(.caption)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("uls.playerDetails.winRate")
                }
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .padding(20)
        .foregroundStyle(GameTheme.ink)
        .buttonStyle(.plain)
        .frame(maxWidth: 346, maxHeight: 520)
        .background(GameTheme.surface, in: RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.playerDetails")
    }

    private var scoreDescription: String {
        if let hidden = model.hiddenVictoryPoints {
            return "\(model.totalVictoryPoints) VP, \(model.player.victoryPoints) shown, \(hidden) hidden"
        }
        return "\(model.player.victoryPoints) VP, shown points"
    }

    private func award(_ title: String, icon: String, value: String, held: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.semibold))
                Text(value).font(.caption)
            }
            Spacer()
            if held { Text("+2 VP").font(.caption.weight(.semibold)) }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("uls.playerDetails.\(title)")
    }

    private func playedCard(_ kind: GameDevCardVisualKind) -> some View {
        let count = model.playedCards.first(where: { $0.kind == kind })?.count ?? 0
        return VStack(spacing: 5) {
            GameTabletopPortraitCardView(face: .ownedDevelopment(kind), size: CGSize(width: 36, height: 48))
            Text("×\(count)").font(.caption.weight(.semibold)).monospacedDigit()
            Text(shortTitle(kind)).font(.caption2).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(kind.title): \(count) \(kind == .victoryPoint ? "revealed" : "played")")
        .accessibilityIdentifier("uls.playerDetails.card.\(kind)")
    }

    private func shortTitle(_ kind: GameDevCardVisualKind) -> String {
        switch kind {
        case .knight: "Knight"
        case .monopoly: "Monopoly"
        case .yearOfPlenty: "Plenty"
        case .roadBuilding: "Roads"
        case .victoryPoint: "VP"
        }
    }
}
