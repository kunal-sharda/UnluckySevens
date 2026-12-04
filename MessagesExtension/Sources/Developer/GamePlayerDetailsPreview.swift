#if DEBUG
import SwiftUI

struct GamePlayerDetailsPreview: View {
    let model: GamePlayerDetailsPreviewModel
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                GamePlayerAvatarPreview(player: model.player, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text(model.player.isLocalPlayer ? "You" : model.player.displayName)
                        .font(.title2.weight(.semibold))
                    if model.player.isCurrentPlayer {
                        Text("Current turn").font(.caption)
                    }
                }
                Spacer(minLength: 0)
                Button("Close player details", systemImage: "xmark", action: onClose)
                    .labelStyle(.iconOnly).font(.headline)
                    .frame(width: 44, height: 44).contentShape(Rectangle())
                    .accessibilityIdentifier("uls.preview.playerDetails.close")
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("\(model.totalVictoryPoints) VP").font(.title.weight(.semibold))
                        Spacer(minLength: 8)
                        if let hidden = model.hiddenVictoryPoints {
                            Text("\(model.player.victoryPoints) shown + \(hidden) hidden")
                                .font(.caption)
                                .accessibilityIdentifier("uls.preview.playerDetails.privateScore")
                        } else {
                            Text("Shown points").font(.caption)
                        }
                    }
                    .accessibilityIdentifier("uls.preview.playerDetails.score")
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
                    .accessibilityIdentifier("uls.preview.playerDetails.winRate")
                }
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .padding(20)
        .foregroundStyle(GameTheme.ink)
        .buttonStyle(.plain)
        .frame(maxWidth: 346)
        .frame(height: 470)
        .background(GameTheme.surface, in: RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.preview.playerDetails")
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
        .accessibilityIdentifier("uls.preview.playerDetails.\(title)")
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
        .accessibilityLabel("\(kind.title): \(count) played")
        .accessibilityIdentifier("uls.preview.playerDetails.card.\(kind)")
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
#endif
