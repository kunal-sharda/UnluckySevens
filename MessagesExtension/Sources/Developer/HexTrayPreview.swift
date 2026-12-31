#if DEBUG
import ULS_CoreGame
import SwiftUI

extension EnvironmentValues {
    @Entry var previewsHexTray = false
}

struct HexTrayPreview: View {
    let color: Color

    var body: some View {
        Canvas { ctx, size in
            ctx.scaleBy(x: size.width / 56, y: size.height / 40)
            let ink = Color(red: 0.13, green: 0.075, blue: 0.04)
            let maple = Color(red: 0.94, green: 0.71, blue: 0.43)
            let walnut = Color(red: 0.49, green: 0.26, blue: 0.12)
            func shape(_ points: [(CGFloat, CGFloat)], _ fill: Color, _ width: CGFloat = 1.3) {
                var p = Path()
                p.addLines(points.map { CGPoint(x: $0.0, y: $0.1) })
                p.closeSubpath()
                ctx.fill(p, with: .color(fill))
                if width > 0 {
                    ctx.stroke(p, with: .color(ink), style: StrokeStyle(lineWidth: width, lineJoin: .round))
                }
            }
            shape([(2,20),(54,20),(54,25),(42,37),(14,37),(2,25)], walnut, 2)
            shape([(2,20),(14,8),(42,8),(54,20),(42,33),(14,33)], maple, 2)
            shape([(6,20),(16,11),(40,11),(50,20),(40,30),(16,30)], walnut, 0.8)
            shape([(8,22),(17,14),(39,14),(48,22),(40,30),(16,30)], maple.opacity(0.65), 0)
            for x in [CGFloat(9), 15, 36, 42] {
                let y: CGFloat = x == 9 || x == 42 ? 12 : 6
                shape([(x,y),(x+5,y),(x+5,y+12),(x,y+12)], color)
                shape([(x+1,y+1),(x+4,y+1),(x+4,y+3),(x+1,y+3)], .white.opacity(0.36), 0)
            }
            shape([(21,9),(27,3),(33,9),(33,13),(39,13),(39,22),(21,22)], color, 1.8)
            shape([(22,9),(27,4),(32,9),(27,6)], .white.opacity(0.35), 0)
            for x in [CGFloat(15), 29] {
                shape([(x,21),(x+6,15),(x+12,21),(x+12,28),(x,28)], color, 1.6)
                shape([(x+1,21),(x+6,16),(x+11,21),(x+6,18)], .white.opacity(0.35), 0)
                shape([(x+1,25),(x+11,25),(x+11,27),(x+1,27)], .black.opacity(0.18), 0)
            }
        }
        .frame(width: 52, height: 40)
        .shadow(color: .black.opacity(0.35), radius: 1, y: 1)
        .accessibilityHidden(true)
    }
}

struct HexTrayChoices: View {
    let items: [GameBuildShelfItem]
    let color: Color
    let select: (GameBuildShelfItem.Kind) -> Void

    private func stock(_ kind: GameBuildShelfItem.Kind) -> (GameTabletopPiecePropView.Kind, Int) {
        let fixture = UXTestFixtures.fixture(id: "long-username-players")
        let player = fixture.defaultActorID
        let state = fixture.state
        switch kind {
        case .buildRoad: return (.road, 15 - state.roadsByEdge.values.filter { $0 == player }.count)
        case .buildSettlement: return (.settlement, 5 - state.settlementsByNode.values.filter { $0 == player }.count)
        case .buildCity: return (.city, 4 - state.citiesByNode.values.filter { $0 == player }.count)
        }
    }

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 9) {
                HexTrayPreview(color: color)
                Text("Build").font(.title2.bold())
            }
            HStack(spacing: 4) {
                ForEach(items) { item in
                    if item.isEnabled {
                        Button { select(item.kind) } label: { column(item) }
                            .accessibilityIdentifier("uls.preview.build.choice.\(item.kind.rawValue)")
                            .accessibilityLabel(item.title)
                            .accessibilityHint("\(stock(item.kind).1) left")
                            .accessibilityValue(ResourceV1.allCases.filter { item.cost.count(for: $0) > 0 }
                                .map { "\(item.cost.count(for: $0)) \($0.shortLabel)" }.joined(separator: ", "))
                    } else {
                        column(item)
                    }
                }
            }
        }
        .padding(14)
        .background(GameTheme.felt, in: RoundedRectangle(cornerRadius: 19))
        .overlay(RoundedRectangle(cornerRadius: 19).stroke(.brown, lineWidth: 3))
        .padding(12)
    }

    private func column(_ item: GameBuildShelfItem) -> some View {
        let (piece, count) = stock(item.kind)
        return VStack(spacing: 7) {
            GameTabletopPiecePropView(kind: piece, color: color, isSelected: false)
                .frame(width: 44, height: 38)
                .opacity(item.isEnabled ? 1 : 0.5)
            Text(item.title).font(.subheadline.bold())
            Text("\(count) left").font(.caption.weight(.medium)).monospacedDigit()
            if item.isEnabled {
                GameBuildCostRow(cost: item.cost).frame(height: 28)
            } else {
                Text(item.unavailableReason ?? "Unavailable").font(.caption).frame(height: 28)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(.white.opacity(item.isEnabled ? 0.08 : 0), in: RoundedRectangle(cornerRadius: 12))
        .contentShape(Rectangle())
    }
}
#endif
