import SwiftUI

struct GameTradeReceiptView: View {
    let visual: TranscriptTradeVisual
    let assetBundle: Bundle

    init(visual: TranscriptTradeVisual, assetBundle: Bundle = .main) {
        self.visual = visual
        self.assetBundle = assetBundle
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 7) {
                avatar(visual.offer.proposerDisplay, visual.offer.proposerPlayerID)
                (Text(visual.offer.proposerDisplay).fontWeight(.semibold) + Text(" offers"))
                    .font(.callout)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .foregroundStyle(GamePhysicalTurnPalette.primaryText)
            }
            .padding(.horizontal, 44)

            Spacer(minLength: 4)
            if isDense {
                VStack(alignment: .leading, spacing: 8) {
                    denseResourceRow(visual.offer.give, title: "Gives")
                    denseResourceRow(visual.offer.receive, title: "Wants")
                }
            } else {
                HStack(alignment: .center, spacing: isSimple ? 24 : 12) {
                    resourceGroup(visual.offer.give)
                    Image(systemName: "arrow.right.arrow.left")
                        .font(.headline)
                        .foregroundStyle(GamePhysicalTurnPalette.secondaryText)
                        .accessibilityHidden(true)
                    resourceGroup(visual.offer.receive)
                }
                .frame(maxWidth: .infinity)
            }

            Spacer(minLength: 4)
            recipientRoster
        }
        .padding(.vertical, 17)
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(visual.accessibilityLabel)
    }

    private var isDense: Bool {
        max(visual.offer.give.count, visual.offer.receive.count) > 3
            || visual.offer.give.count + visual.offer.receive.count > 5
    }

    private var isSimple: Bool {
        visual.offer.give.count == 1 && visual.offer.receive.count == 1
    }

    private var cardWidth: CGFloat {
        if isSimple {
            let largestStack = min(3, max(visual.offer.give.first?.count ?? 1, visual.offer.receive.first?.count ?? 1))
            return min(72, 128 / (1 + 0.75 * CGFloat(largestStack - 1)))
        }
        return 52
    }

    private func resourceGroup(_ chips: [GameHandChip]) -> some View {
        HStack(alignment: .top, spacing: 4) {
            ForEach(Array(chips.enumerated()), id: \.element.id) { index, chip in
                VStack(spacing: 4) {
                    TranscriptTradeCardStackView(
                        chip: chip,
                        cardWidth: cardWidth,
                        showsIndividualCards: isSimple,
                        assetBundle: assetBundle
                    )
                    .rotationEffect(.degrees(isSimple ? 0 : (Double(index) - Double(chips.count - 1) / 2) * 7))
                    .padding(.vertical, isSimple ? 0 : 5)
                    resourceQuantity(chip)
                }
            }
        }
    }

    private func resourceQuantity(_ chip: GameHandChip) -> some View {
        (Text("\(chip.count)").fontWeight(.semibold) + Text(" " + chip.shortLabel))
            .font(isSimple ? .subheadline : .caption2)
            .monospacedDigit()
            .foregroundStyle(GamePhysicalTurnPalette.primaryText)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(width: isSimple ? nil : 52)
    }

    private func denseResourceRow(_ chips: [GameHandChip], title: String) -> some View {
        HStack(spacing: 10) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(GamePhysicalTurnPalette.secondaryText)
                .frame(width: 34, alignment: .leading)
            HStack(alignment: .top, spacing: 8) {
                ForEach(chips) { chip in
                    VStack(spacing: 4) {
                        GameTabletopPortraitCardView(
                            face: .resource(chip.resource),
                            size: CGSize(width: 44, height: 44 * 1.27),
                            assetBundle: assetBundle
                        )
                        resourceQuantity(chip)
                    }
                }
            }
        }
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
