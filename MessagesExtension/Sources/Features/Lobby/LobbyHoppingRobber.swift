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

    struct Hop {
        let from: CGPoint
        let to: CGPoint
        let duration: TimeInterval
        let rise: CGFloat
    }

    let hops: [Hop]
    let height: CGFloat
    private let period: TimeInterval

    init(board: CGRect, topName: CGRect?) {
        height = min(36, board.width * 0.125)
        // Stay inside the 13% corner cuts. Split the clear wood on either
        // side of the name (or 44-point plus) into two equal strides.
        let outer = board.width * 0.32
        let occupied = (topName?.width ?? 44) / 2 + height * 0.23
        let inner = occupied + min(board.width * 0.042, (outer - occupied) * 0.38)
        let middle = (outer + inner) / 2
        func wood(_ offset: CGFloat) -> CGPoint {
            CGPoint(x: board.midX + offset, y: board.minY + 5)
        }

        // Scale travel and planted pauses together, independently of the edition shimmer.
        let playbackRate = 0.75
        let woodTime = 0.55 / playbackRate
        let low: CGFloat = min(10, board.width * 0.04)
        let approach = [
            Hop(from: wood(-outer), to: wood(-middle), duration: woodTime, rise: low),
            Hop(from: wood(-middle), to: wood(-inner), duration: woodTime, rise: low)
        ]
        let departure = [
            Hop(from: wood(inner), to: wood(middle), duration: woodTime, rise: low),
            Hop(from: wood(middle), to: wood(outer), duration: woodTime, rise: low)
        ]
        func reversed(_ path: [Hop]) -> [Hop] {
            path.reversed().map { Hop(from: $0.to, to: $0.from, duration: $0.duration, rise: $0.rise) }
        }

        if let topName {
            let tag = CGPoint(x: topName.midX, y: topName.minY)
            let climb = wood(0).y - tag.y
            let landingTime = (0.75 + inner / 360) / playbackRate
            let landingRise = climb * 1.2
            let landing = approach + [
                Hop(from: wood(-inner), to: tag, duration: landingTime, rise: landingRise),
                Hop(from: tag, to: wood(inner), duration: landingTime, rise: landingRise)
            ] + departure

            // At the start of lateral travel the arc is already at 59% of
            // its peak. Clear the entire label, including the near edge.
            let over = Hop(from: wood(-inner), to: wood(inner),
                           duration: (0.9 + inner / 180) / playbackRate, rise: (climb + 3) / 0.59)
            // Every third crossing skips the landing. Mirror the sequence so
            // the long jump alternates directions without random timing.
            let crossing = approach + [over] + departure
            let returning = reversed(landing)
            let outbound = landing + returning + crossing
            let inbound = returning + landing + reversed(crossing)
            hops = outbound + inbound
        } else {
            let over = Hop(from: wood(-inner), to: wood(inner), duration: 1.15 / playbackRate, rise: 38)
            let path = approach + [over] + departure
            hops = path + reversed(path)
        }
        period = hops.reduce(0) { $0 + $1.duration }
    }

    func pose(at elapsed: TimeInterval) -> Pose {
        var remaining = max(0, elapsed).truncatingRemainder(dividingBy: period)
        var hop = hops[0]
        for candidate in hops {
            hop = candidate
            if remaining < candidate.duration { break }
            remaining -= candidate.duration
        }
        let phase = remaining / hop.duration
        let t = max(0, (phase - 0.39) / 0.61)
        let arc = 4 * t * (1 - t)
        // On the taller jumps lift vertically first to clear the near edge.
        let progress = hop.rise > 10 ? min(1, max(0, (t - 0.18) / 0.64)) : t
        let travel = progress * progress * (3 - 2 * progress)
        let a = hop.from
        let b = hop.to
        let squash = max(0, 1 - phase / 0.1) + max(0, 1 - abs(phase - 0.36) / 0.055)
        return Pose(
            feet: CGPoint(x: a.x + (b.x - a.x) * travel, y: a.y + (b.y - a.y) * t - hop.rise * arc),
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
