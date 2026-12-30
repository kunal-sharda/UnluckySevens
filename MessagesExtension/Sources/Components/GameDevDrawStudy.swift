#if DEBUG
import SwiftUI
import ULS_CoreGame

enum DrawAnchor: Hashable { case deck, hand }
struct DrawLocations: PreferenceKey {
    static var defaultValue: [DrawAnchor: Anchor<CGRect>] { [:] }
    static func reduce(value: inout [DrawAnchor: Anchor<CGRect>], nextValue: () -> [DrawAnchor: Anchor<CGRect>]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

struct DrawStudy {
    var armed: Date?
    var launch: Date?
    var landed = false

    func hand(_ original: GameHandTrayModel) -> GameHandTrayModel {
        guard launch != nil else { return original }
        return GameHandTrayModel(title: original.title, chips: original.chips.map {
            GameHandChip(resource: $0.resource, count: $0.count - CoreBuildCostsV1.developmentCard.count(for: $0.resource))
        })
    }

    func cards(_ original: [GameOwnedDevCardSummary]) -> [GameOwnedDevCardSummary] {
        guard landed else { return original }
        return original + [GameOwnedDevCardSummary(kind: .knight, playableCount: 0, newCount: 1)]
    }
}

extension EnvironmentValues {
    @Entry var showsDrawCost = false
}

struct DrawCostCard: View {
    let chip: GameHandChip
    @Environment(\.showsDrawCost) private var showing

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
            .animation(.easeOut(duration: 0.16), value: highlighted)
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
#endif
