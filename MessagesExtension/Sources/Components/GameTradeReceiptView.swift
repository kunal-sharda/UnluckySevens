import SwiftUI

/// Shared artwork only. The interactive review has its own layout and perspective.
struct GameTradeReceiptView: View {
    let visual: TranscriptTradeVisual
    let assetBundle: Bundle
    static let cardSize = CGSize(width: 44, height: 55)

    private var stacked: Bool { max(visual.gives.count, visual.wants.count) > 2 }
    private var participants: [GameTradeParticipantStatus] { visual.participantStatuses }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                avatar(visual.author, visual.authorID, size: 26)
                Text(visual.title)
                    .font(.system(size: 19, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .truncationMode(.middle)
            }
            .frame(height: 44)

            Group {
                if stacked {
                    VStack(spacing: 8) {
                        row("Gives", visual.gives)
                        row("Wants", visual.wants)
                    }
                } else {
                    HStack(spacing: 0) {
                        side("Gives", visual.gives)
                        Image(systemName: "arrow.right")
                            .font(.title2.bold())
                            .foregroundStyle(GamePhysicalTurnPalette.selectedKeyline)
                            .offset(y: 7)
                        side("Wants", visual.wants)
                    }
                }
            }
            .frame(maxHeight: .infinity)

            Rectangle().fill(.white.opacity(0.14)).frame(height: 1)
            footer.frame(height: 49)
        }
        .padding(.horizontal, 14)
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(visual.accessibilityLabel)
    }

    private func row(_ label: String, _ chips: [GameHandChip]) -> some View {
        HStack(spacing: 8) {
            Text(label).font(.subheadline.weight(.semibold)).frame(width: 50, alignment: .leading)
            cards(chips)
            Spacer(minLength: 0)
        }
    }

    private func side(_ label: String, _ chips: [GameHandChip]) -> some View {
        VStack(spacing: 15) {
            Text(label).font(.headline)
            cards(chips)
        }
        .frame(maxWidth: .infinity)
    }

    private func cards(_ chips: [GameHandChip]) -> some View {
        HStack(spacing: stacked ? 5 : 12) {
            ForEach(chips) { chip in
                VStack(spacing: 3) {
                    GameTabletopPortraitCardView(
                        face: .resource(chip.resource), size: Self.cardSize,
                        assetBundle: assetBundle
                    )
                    .overlay(alignment: .topTrailing) {
                        Text(String(chip.count))
                            .font(.system(size: 14, weight: .bold).monospacedDigit())
                            .foregroundStyle(GameTheme.felt)
                            .padding(.horizontal, 4)
                            .frame(minWidth: 20, minHeight: 20)
                            .background(GamePhysicalTurnPalette.primaryText, in: Capsule())
                            .overlay(Capsule().strokeBorder(GameTheme.felt, lineWidth: 1))
                            .offset(x: 4, y: -4)
                    }
                    Text(chip.shortLabel).font(.caption.weight(.medium))
                }
                .frame(width: 50)
            }
        }
    }

    @ViewBuilder
    private var footer: some View {
        if visual.counterForReview != nil {
            HStack(spacing: 6) {
                Text("To").foregroundStyle(GamePhysicalTurnPalette.secondaryText)
                avatar(visual.offer.proposerDisplay, visual.offer.proposerPlayerID)
                Text(visual.offer.proposerDisplay).fontWeight(.semibold).lineLimit(1)
            }
        } else if participants.isEmpty {
            Text(visual.recipientScopeLabel).lineLimit(1).minimumScaleFactor(0.8)
        } else {
            let allPending = participants.allSatisfy { $0.state == .waiting }
            HStack(spacing: 8) {
                if allPending {
                    Text("To").font(.subheadline).foregroundStyle(GamePhysicalTurnPalette.secondaryText)
                }
                ForEach(participants) { player in
                    VStack(spacing: 2) {
                        HStack(spacing: 5) {
                            avatar(player.displayName, player.id)
                            TranscriptPlayerName(name: player.displayName, names: participants.map(\.displayName))
                        }
                        if !allPending {
                            Text(player.state == .waiting ? "Pending" : player.detailText)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(GamePhysicalTurnPalette.secondaryText)
                        }
                    }
                    .frame(maxWidth: allPending ? nil : .infinity)
                }
            }
        }
    }

    private func avatar(_ name: String, _ id: String, size: CGFloat = 20) -> some View {
        GamePlayerAvatarView(name, tint: GameScreenModelBuilder.playerTint(for: id, roster: visual.playerOrder), size: size)
    }
}
