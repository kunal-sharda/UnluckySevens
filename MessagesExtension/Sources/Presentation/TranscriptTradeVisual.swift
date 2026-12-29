struct TranscriptTradeVisual: Equatable {
    let offer: GameTradeOfferSummary
    let participantStatuses: [GameTradeParticipantStatus]
    let recipientScopeLabel: String
    let playerOrder: [String]
    private func resourceDescription(_ chips: [GameHandChip]) -> String {
        chips.map { "\($0.count) \($0.shortLabel)" }.joined(separator: " + ")
    }

    var accessibilityLabel: String {
        let give = resourceDescription(offer.give)
        let receive = resourceDescription(offer.receive)
        let responses = participantStatuses.map {
            "\($0.displayName): \($0.detailText)"
        }.joined(separator: ". ")
        return "\(offer.proposerDisplay) offers \(give) for \(receive). \(recipientScopeLabel). \(responses)"
    }
}
