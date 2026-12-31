import SwiftUI

/// Resolve the actual nameplate bounds in table coordinates after layout.
struct LobbyNameBounds: PreferenceKey {
    static var defaultValue: [Int: Anchor<CGRect>] { [:] }

    static func reduce(value: inout [Int: Anchor<CGRect>], nextValue: () -> [Int: Anchor<CGRect>]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

struct LobbyRobberRoute {
    struct Stop {
        let feet: CGPoint
        let seat: Int?
    }

    struct Pose {
        let feet: CGPoint
        let lift: CGFloat
        let squash: CGFloat
    }

    let stops: [Stop]
    let height: CGFloat
    private let side: CGFloat

    init(board: CGRect, tags: [Int: CGRect]) {
        side = board.width
        height = min(36, board.width * 0.125)
        let rim = board.insetBy(dx: 5, dy: 5)
        var path: [Stop] = []
        func wood(_ x: CGFloat, _ y: CGFloat) {
            path.append(Stop(feet: CGPoint(x: x, y: y), seat: nil))
        }
        func tag(_ index: Int) {
            guard let frame = tags[index] else { return }
            // Land towards the inside end of side tags so the next arc clears the name.
            let inset = min(16, frame.width / 2)
            let x = index == 1 ? frame.maxX - inset : index == 2 ? frame.minX + inset : frame.midX
            path.append(Stop(feet: CGPoint(x: x, y: frame.minY), seat: index))
        }

        // The straight wood begins after each 13% corner cut. Very wide tags
        // can cover that edge, so use the midpoint of the bevel instead.
        func corner(right: Bool, bottom: Bool) {
            let frame = tags[bottom ? 3 : 0]
            let clearance = board.width * 0.30
            let covered = (frame?.width ?? 0) / 2 + 10 > clearance
            let bevel = board.width * 0.075
            let dx = covered ? board.width / 2 - bevel : clearance
            let dy = covered ? bevel : 5
            wood(board.midX + (right ? dx : -dx), bottom ? board.maxY - dy : board.minY + dy)
        }
        corner(right: false, bottom: false)
        tag(0)
        corner(right: true, bottom: false)
        tag(2)
        wood(rim.maxX, board.midY + board.height * 0.06)
        wood(rim.maxX, board.midY + board.height * 0.30)
        corner(right: true, bottom: true)
        tag(3)
        corner(right: false, bottom: true)
        wood(rim.minX, board.midY + board.height * 0.30)
        wood(rim.minX, board.midY + board.height * 0.06)
        tag(1)
        stops = path
    }

    func pose(at elapsed: TimeInterval) -> Pose {
        let step = elapsed / 1.25
        let index = Int(step) % stops.count
        let a = stops[index].feet
        let b = stops[(index + 1) % stops.count].feet
        let phase = step - floor(step)
        // Hold the landing, then follow a ballistic arc. Feet stay planted
        // during the brief compression on impact and before takeoff.
        let t = max(0, (phase - 0.39) / 0.61)
        let arc = 4 * t * (1 - t)
        let squash = max(0, 1 - phase / 0.1) + max(0, 1 - abs(phase - 0.36) / 0.055)
        let dx = b.x - a.x
        let dy = b.y - a.y
        let rise: CGFloat
        // For a side tag the piece has to clear its inner edge before
        // falling past the text. Mirror that same path on the way up.
        let next = stops[(index + 1) % stops.count]
        let x: CGFloat
        if stops[index].seat == 2 || next.seat == 1 {
            // At 0.42 times the drop, the arc crosses the takeoff
            // height again at 40% of the flight, after clearing the lip.
            rise = abs(dy) * 0.42
            let descending = stops[index].seat == 2
            let u = descending ? t : 1 - t
            let tag = descending ? a : b
            let wood = descending ? b : a
            let clearance = tag.x + (descending ? -1 : 1) * (16 + height * 0.42)
            let out = min(1, u / 0.36)
            let turn = max(0.74, 0.94 - side * 0.00055)
            let back = max(0, (u - turn) / (1 - turn))
            x = tag.x + (clearance - tag.x) * out * (2 - out)
                + (wood.x - clearance) * back * back
        } else {
            rise = min(43, max(24, abs(dx) * 0.23, abs(dy) * 0.40))
            let skipsOpenSeat = abs(dy) > side * 0.45
            let bend = skipsOpenSeat ? (dy > 0 ? -1.0 : 1.0) * min(42, side * 0.15) : 0
            x = a.x + dx * t + bend * arc
        }
        return Pose(
            feet: CGPoint(x: x, y: a.y + dy * t - rise * arc),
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
