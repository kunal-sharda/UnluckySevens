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

/// Only the currently visible request may finish the waiting screen. Messages
/// can still confirm an insertion after that screen has gone away.
@MainActor
final class NudgeDraftTransaction {
    enum Outcome { case inserted, failed, cancelled, timedOut }

    private var pending: (id: UUID, completion: (Outcome) -> Void)?
    private var deadline: Task<Void, Never>?

    func begin(_ nudge: WaitingNudge, defaults: UserDefaults,
               timeout: Duration = .seconds(10), completion: @escaping (Outcome) -> Void) -> UUID? {
        guard pending == nil, (nudge.availableAt(in: defaults) ?? .distantPast) <= Date() else {
            return nil
        }
        let id = UUID()
        pending = (id, completion)
        deadline = Task { [weak self] in
            do { try await Task.sleep(for: timeout) } catch { return }
            self?.finish(id, outcome: .timedOut)
        }
        return id
    }

    func invalidate() {
        if let id = pending?.id { finish(id, outcome: .cancelled) }
    }

    @discardableResult
    func finish(_ id: UUID, outcome: Outcome) -> Bool {
        guard let attempt = pending, attempt.id == id else { return false }
        pending = nil
        deadline?.cancel()
        deadline = nil
        attempt.completion(outcome)
        return true
    }
}
