#if DEBUG
import SwiftUI
import ULS_CoreGame

/// Fixture-only wrapper around the production component. Never publishes an action.
struct GameStealDesignPreviewView: View {
    let isKnight: Bool
    let motionPolicy: GameMotionPolicy
    @State private var phase = GameStealPresentation.Phase.choosing
    @State private var finished = false
    @State private var id = UUID()

    var body: some View {
        let sample = GameStealPreviewSample.make(isKnight: isKnight)
        if !finished {
            GameStealCardView(
                presentation: GameStealPresentation(id: id, victimName: sample.name,
                                                    cardCount: min(sample.handCount, 5), phase: phase),
                motionPolicy: motionPolicy,
                onChoose: {
                    do {
                        if let resource = try sample.resource() { phase = .revealed(resource) }
                    } catch { phase = .failed("Couldn’t preview this steal.") }
                },
                onFinish: { finished = true }
            )
        }
    }
}

private struct GameStealPreviewSample {
    let state: CoreGameStateV1
    let intent: TurnIntentV1
    let victim: String
    var name: String { PlayerPseudonymResolver.displayName(for: victim, in: state) }
    var handCount: Int { state.visibleResourceHands(for: "host").first(where: { $0.player == victim })?.totalCount ?? 0 }

    func resource() throws -> ResourceV1? {
        let after = try apply(intent: intent, to: state, actor: "host")
        let beforeHand = state.resourcesByPlayer["host"] ?? .zero
        let afterHand = after.resourcesByPlayer["host"] ?? .zero
        return [ResourceV1.wood, .brick, .sheep, .wheat, .ore].first {
            afterHand.count(for: $0) == beforeHand.count(for: $0) + 1
        }
    }

    static func make(isKnight: Bool) -> Self {
        let id = isKnight ? "turn-after-roll" : "robber-victim-action"
        let state = UXTestFixtures.all.first(where: { $0.id == id })!.state
        if isKnight {
            for tile in state.legalKnightMoveTilesForDevCard(for: "host") {
                if let victim = state.legalKnightVictims(for: tile, actor: "host").first {
                    return Self(state: state, intent: .playKnight(tileID: tile, victimPlayer: victim), victim: victim)
                }
            }
        } else if let victim = state.turnState?.eligibleStealVictims.first {
            return Self(state: state, intent: .selectStealVictim(victimPlayer: victim), victim: victim)
        }
        preconditionFailure("Steal preview requires a legal victim with resource cards")
    }
}
#endif
