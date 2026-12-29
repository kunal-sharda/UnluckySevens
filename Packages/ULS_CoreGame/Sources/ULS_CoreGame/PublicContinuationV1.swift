/// Public actors and actions only. No hand, affordability or private card queries.
public enum PublicContinuationV1: Equatable {
    case settlement(String)
    case road(String)
    case roll(String)
    case discard(String)
    case moveRobber(String)
    case chooseVictim(String)
    case continueTurn(String)
    case tradeReplies([String])
    case reviewCounter(String)
    case drawVotes([String])
}

public enum PublicUpdateKindV1 {
    case gameplay
    case trade
    case draw
}

public extension CoreGameStateV1 {
    /// An open offer or vote can persist across unrelated moves.
    func publicContinuation(for update: PublicUpdateKindV1 = .gameplay) -> PublicContinuationV1? {
        guard phase == .setup || phase == .turn else { return nil }
        if update == .draw, let vote = drawVote {
            let waiting = activePlayers.filter { !vote.approvals.contains($0) }
            if !waiting.isEmpty { return .drawVotes(waiting) }
        }
        if phase == .setup {
            switch setupState?.step {
            case .placeSettlement: return .settlement(currentPlayer)
            case .placeRoad: return .road(currentPlayer)
            case .done, nil: return nil
            }
        }
        guard let turnState else { return nil }
        switch turnState.step {
        case .needsRoll: return .roll(currentPlayer)
        case .pendingDiscards:
            return nextPendingDiscardPlayer(roster: activePlayers, turnState: turnState)
                .map(PublicContinuationV1.discard)
        case .needsRobberMove: return .moveRobber(currentPlayer)
        case .needsRobberSteal: return .chooseVictim(currentPlayer)
        case .afterRoll:
            if update == .trade, let offer = activeTradeOffer {
                let replies = tradeResponses.filter { $0.offerHash == offer.offerHash }
                let waiting = activePlayers.filter { player in
                    offer.recipients.contains(player) && !replies.contains { $0.respondingPlayer == player }
                }
                if !waiting.isEmpty { return .tradeReplies(waiting) }
                if replies.contains(where: { $0.kind == .counter }) { return .reviewCounter(offer.proposer) }
            }
            return .continueTurn(currentPlayer)
        }
    }
}
