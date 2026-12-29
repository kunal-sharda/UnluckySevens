import SwiftUI

struct GameTradeReceiptView: View {
    let visual: TranscriptTradeVisual
    let assetBundle: Bundle

    init(visual: TranscriptTradeVisual, assetBundle: Bundle = .main) {
        self.visual = visual
        self.assetBundle = assetBundle
    }

    var body: some View {
        let offer = visual.offer
        GameTradeReviewPanel {
            HStack(spacing: 7) {
                avatar(offer.proposerDisplay, offer.proposerPlayerID)
                Text("\(offer.proposerDisplay)’s offer")
                    .font(.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 32)
            .frame(maxWidth: .infinity)

            // A second card grid row would displace player responses in the fixed canvas.
            if max(offer.give.count, offer.receive.count) > 2 {
                VStack(alignment: .leading, spacing: 8) {
                    resourceRow("Gives", chips: offer.give)
                    resourceRow("Wants", chips: offer.receive)
                }
            } else {
                GameTradeExchangeView(
                    give: offer.give, receive: offer.receive,
                    identifier: "shared.trade", perspective: .proposer, assetBundle: assetBundle
                )
            }

            recipientRoster
        }
        .frame(width: 326)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(visual.accessibilityLabel)
    }

    private func resourceRow(_ title: String, chips: [GameHandChip]) -> some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .frame(width: 48, alignment: .leading)
            ForEach(chips) { chip in
                VStack(spacing: 3) {
                    GameTabletopPortraitCardView(
                        face: .resource(chip.resource),
                        size: CGSize(width: 34, height: 43),
                        count: chip.count,
                        assetBundle: assetBundle
                    )
                    Text(chip.shortLabel)
                        .font(.caption2)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .frame(width: 43)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var recipientRoster: some View {
        if visual.participantStatuses.isEmpty {
            Text(visual.recipientScopeLabel)
                .font(.caption)
                .foregroundStyle(GamePhysicalTurnPalette.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            HStack(spacing: visual.participantStatuses.count > 2 ? 10 : 36) {
                ForEach(visual.participantStatuses) { participant in
                    HStack(spacing: visual.participantStatuses.count > 2 ? 4 : 6) {
                        avatar(participant.displayName, participant.playerID)
                        TranscriptPlayerName(
                            name: participant.displayName,
                            names: visual.participantStatuses.map(\.displayName)
                        )
                        Image(systemName: responseSymbol(participant.state))
                            .font(.caption.weight(.semibold))
                            .fixedSize()
                            .foregroundStyle(GamePhysicalTurnPalette.secondaryText)
                    }
                    .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(participant.displayName), \(participant.detailText)")
                }
            }
        }
    }

    private func avatar(_ name: String, _ id: String) -> some View {
        GamePlayerAvatarView(name, tint: GameScreenModelBuilder.playerTint(for: id, roster: visual.playerOrder), size: 23)
    }

    private func responseSymbol(_ state: GameTradeParticipantResponseState) -> String {
        switch state {
        case .waiting: "clock"
        case .watching: "eye"
        case .accepted: "checkmark"
        case .declined: "xmark"
        case .countered: "arrow.triangle.2.circlepath"
        }
    }
}
