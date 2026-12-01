import SwiftUI

/// The timeline invalidates only the small ornament, never the SpriteKit board.
struct LobbyHoppingRobber: View {
    let travelDistance: CGFloat
    let pausesMotion: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var startedAt = Date()
    @State private var isVisible = false

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60, paused: reduceMotion || pausesMotion || !isVisible)) { timeline in
            let phase = reduceMotion || pausesMotion || !isVisible
                ? 0 : timeline.date.timeIntervalSince(startedAt).truncatingRemainder(dividingBy: 16)
            let outward = hopSequence(elapsed: phase - 1)
            let homeward = hopSequence(elapsed: phase - 9)
            let travel = outward.travel - homeward.travel
            let lift = outward.lift + homeward.lift
            RobberIdentityMark()
                .frame(width: 36, height: 56)
                .shadow(color: GameTheme.trayShadow, radius: 3, y: 3)
                .rotationEffect(.degrees(3 * (outward.lift - homeward.lift)), anchor: .bottom)
                .offset(x: travelDistance * travel, y: -8 * lift)
        }
        .frame(width: 36, height: 56)
        .onAppear {
            startedAt = Date()
            isVisible = true
        }
        .onDisappear { isVisible = false }
        .onChange(of: scenePhase) { _, phase in
            isVisible = phase == .active
            if isVisible { startedAt = Date() }
        }
    }

    private func hopSequence(elapsed: Double) -> (travel: Double, lift: Double) {
        let step = min(max(elapsed / 0.9, 0), 6)
        let landedSteps = floor(step)
        let flight = min((step - landedSteps) / 0.88, 1)
        let easedTravel = flight * flight * (3 - 2 * flight)
        let lift = pow(sin(flight * .pi), 2)
        return ((landedSteps + easedTravel) / 6, lift)
    }
}
