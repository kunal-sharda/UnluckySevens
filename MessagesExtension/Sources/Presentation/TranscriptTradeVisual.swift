struct TranscriptTradeVisual: Equatable {
    let offer: GameTradeOfferSummary
    let participantStatuses: [GameTradeParticipantStatus]
    let recipientScopeLabel: String
    let playerOrder: [String]
    var counterForReview: GameTradeParticipantStatus? = nil

    var author: String { counterForReview?.displayName ?? offer.proposerDisplay }
    var authorID: String { counterForReview?.playerID ?? offer.proposerPlayerID }
    var gives: [GameHandChip] { counterForReview?.counterGive ?? offer.give }
    var wants: [GameHandChip] { counterForReview?.counterReceive ?? offer.receive }
    var title: String {
        if counterForReview != nil { return "\(author)’s counteroffer" }
        if participantStatuses.contains(where: { $0.state == .countered }) { return "\(author)’s original offer" }
        return "\(author)’s offer"
    }

    private func resourceDescription(_ chips: [GameHandChip]) -> String {
        chips.map { "\($0.count) \($0.shortLabel)" }.joined(separator: " + ")
    }

    var accessibilityLabel: String {
        let give = resourceDescription(offer.give)
        let receive = resourceDescription(offer.receive)
        let responses = participantStatuses.map {
            var text = "\($0.displayName): \($0.detailText)"
            if $0.state == .countered, !$0.counterGive.isEmpty, !$0.counterReceive.isEmpty {
                text += " with \(resourceDescription($0.counterGive)) for \(resourceDescription($0.counterReceive))"
            }
            return text
        }.joined(separator: ". ")
        return "\(offer.proposerDisplay) offers \(give) for \(receive). \(recipientScopeLabel). \(responses)"
    }
}
