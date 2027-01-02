import Foundation
import ULS_CoreGame

/// A plain-text draft. It has no game envelope, session or publication side effects.
struct WaitingNudge: Equatable {
    let text: String
    private let cooldownKey: String
    static let cooldown: TimeInterval = 15 * 60

    init?(state: CoreGameStateV1, viewer: String) {
        guard state.phase == .turn, state.activePlayers.contains(viewer),
              state.currentPlayer != viewer, state.activeTradeOffer == nil, state.drawVote == nil
        else { return nil }

        let target: String
        let action: String
        switch state.publicContinuation() {
        case .roll(let id): (target, action) = (id, "roll")
        case .continueTurn(let id): (target, action) = (id, "play")
        case .discard(let id): (target, action) = (id, "discard")
        default: return nil
        }
        guard target != viewer, state.activePlayers.contains(target),
              let seat = state.roster.firstIndex(of: target) else { return nil }
        let names = state.roster.map { PlayerPseudonymResolver.tableName(for: $0, in: state) }
        let name = TranscriptGameOverScore.shortName(names[seat], among: names)
        text = "🎲 \(name), it’s your turn to \(action)!"
        cooldownKey = "uls.nudge.\(state.gameId).\(seat).\(action)"
    }

    func availableAt(in defaults: UserDefaults) -> Date? {
        defaults.object(forKey: cooldownKey) as? Date
    }

    func recordInsertion(in defaults: UserDefaults, now: Date = Date()) {
        defaults.set(now.addingTimeInterval(Self.cooldown), forKey: cooldownKey)
    }
}
