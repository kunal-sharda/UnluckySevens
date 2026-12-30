import SwiftUI
import ULS_CoreGame

enum DrawAnchor: Hashable { case deck, hand }
struct DrawLocations: PreferenceKey {
    static var defaultValue: [DrawAnchor: Anchor<CGRect>] { [:] }
    static func reduce(value: inout [DrawAnchor: Anchor<CGRect>], nextValue: () -> [DrawAnchor: Anchor<CGRect>]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

/// A single tap inspects. A second tap only confirms the same unchanged table.
struct DevDeckIntent {
    let stateHash: String
    let started = ContinuousClock.now

    func confirms(_ hash: String) -> Bool {
        stateHash == hash && started.duration(to: .now) < .seconds(2)
    }
}

extension EnvironmentValues {
    @Entry var showsDrawCost = false
    @Entry var animatesDrawCost = true
}

struct DrawCostCard: View {
    let chip: GameHandChip
    @Environment(\.showsDrawCost) private var showing

    @Environment(\.animatesDrawCost) private var animates

    var body: some View {
        let price = CoreBuildCostsV1.developmentCard.count(for: chip.resource)
        let highlighted = showing && price > 0
        let missing = chip.count < price
        GamePhysicalResourceHandCardView(chip: chip, isFaded: !highlighted)
            .overlay {
                if highlighted {
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(missing ? Color(red: 1, green: 0.42, blue: 0.35) : GamePhysicalTurnPalette.selectedKeyline,
                                lineWidth: 2)
                        .padding(-1)
                }
            }
            .shadow(color: .black.opacity(highlighted ? 0.26 : 0), radius: 3, y: 3)
            .offset(y: highlighted && !missing ? -6 : 0)
            .animation(animates ? .easeOut(duration: 0.16) : nil, value: highlighted)
    }
}

struct DrawFlight: View {
    let locations: [DrawAnchor: Anchor<CGRect>]
    let start: Date
    var body: some View {
        GeometryReader { geo in
            if let deck = locations[.deck], let hand = locations[.hand] {
                let source = geo[deck]
                let target = geo[hand]
                TimelineView(.animation) { tick in
                    let t = min(1.0, max(0.0, tick.date.timeIntervalSince(start) / 0.78))
                    let p = t * t * (3 - 2 * t)
                    let lift = sin(.pi * p)
                    GameTabletopPortraitCardView(face: .developmentBack, size: CGSize(width: 36, height: 48))
                        .shadow(color: .black.opacity(0.36), radius: 2 + 7 * lift, y: 2 + 8 * lift)
                        .scaleEffect(0.84 + 0.16 * p + 0.78 * lift)
                        .rotationEffect(.degrees(8 * p - 16 * lift))
                        .position(x: source.midX + (target.midX + 7 - source.midX) * p - 60 * lift,
                                  y: source.midY + (target.midY - source.midY) * p)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
