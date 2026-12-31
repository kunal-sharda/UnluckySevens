import SwiftUI

/// Only the top nameplate intersects the robber's path.
struct LobbyTopNameBounds: PreferenceKey {
    static var defaultValue: Anchor<CGRect>? { nil }

    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = nextValue() ?? value
    }
}

struct LobbyRobberRoute {
    struct Pose {
        let feet: CGPoint
        let lift: CGFloat
        let squash: CGFloat
    }

    let stops: [CGPoint]
    let height: CGFloat
    let stepDuration: TimeInterval
    private let rise: CGFloat

    init(board: CGRect, topName: CGRect?) {
        height = min(36, board.width * 0.125)
        // The corner cuts end at 13%. Keep the base inside the straight,
        // ten-point-wide strip of wood, including at each turnaround.
        let inset = board.width * 0.18
        let left = CGPoint(x: board.minX + inset, y: board.minY + 5)
        let right = CGPoint(x: board.maxX - inset, y: board.minY + 5)
        if let topName {
            let tag = CGPoint(x: topName.midX, y: topName.minY)
            stops = [left, tag, right, tag]
            stepDuration = 1.25
            rise = 34
        } else {
            // One longer jump clears the empty plus in each direction.
            stops = [left, right]
            stepDuration = 1.65
            rise = 40
        }
    }

    func pose(at elapsed: TimeInterval) -> Pose {
        let step = max(0, elapsed) / stepDuration
        let index = Int(step) % stops.count
        let a = stops[index]
        let b = stops[(index + 1) % stops.count]
        let phase = step - floor(step)
        let t = max(0, (phase - 0.39) / 0.61)
        let arc = 4 * t * (1 - t)
        // Lift clear of the tag edge before crossing it. Ease in symmetrically.
        let travel = t * t * (3 - 2 * t)
        let squash = max(0, 1 - phase / 0.1) + max(0, 1 - abs(phase - 0.36) / 0.055)
        return Pose(
            feet: CGPoint(x: a.x + (b.x - a.x) * travel, y: a.y + (b.y - a.y) * t - rise * arc),
            lift: arc, squash: squash
        )
    }
}

/// The timeline invalidates only the ornament, never the SpriteKit board.
struct LobbyHoppingRobber: View {
    let route: LobbyRobberRoute
    let pausesMotion: Bool
    @State private var startedAt = Date()

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60, paused: pausesMotion)) { timeline in
            let pose = route.pose(at: pausesMotion ? 0.2 : max(0, timeline.date.timeIntervalSince(startedAt)))
            // RobberIdentityMark paints the middle 86% of its canvas.
            RobberIdentityMark()
                .frame(width: route.height * 0.7, height: route.height / 0.86)
                .shadow(color: GameTheme.trayShadow, radius: 2, y: 2)
                .scaleEffect(x: 1 + 0.09 * pose.squash, y: 1 - 0.08 * pose.squash,
                             anchor: UnitPoint(x: 0.5, y: 0.93))
                .rotationEffect(.degrees(4 * pose.lift), anchor: .bottom)
                .position(x: pose.feet.x, y: pose.feet.y - route.height / 2)
        }
        .onAppear { startedAt = Date() }
        .onChange(of: pausesMotion) { _, paused in if !paused { startedAt = Date() } }
    }
}
