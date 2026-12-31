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
            let ink = Color(red: 0.15, green: 0.10, blue: 0.07)
            let maple = Color(red: 0.87, green: 0.68, blue: 0.45)

            func shape(_ points: [(CGFloat, CGFloat)], fill: Color, stroke: CGFloat) {
                var path = Path()
                path.addLines(points.map { CGPoint(x: $0.0, y: $0.1) })
                path.closeSubpath()
                ctx.fill(path, with: .color(fill))
                ctx.stroke(path, with: .color(ink), style: StrokeStyle(lineWidth: stroke, lineJoin: .round))
            }

            // A single plane of wood with the same silhouettes as the board.
            shape([(3,20), (15,3), (41,3), (53,20), (41,37), (15,37)], fill: maple, stroke: 2.2)
            shape([(12,17), (17.5,11.5), (23,17), (23,23), (12,23)], fill: color, stroke: 1.6)
            shape([(26,14), (32,8.5), (38,14), (38,17), (44,17), (44,23), (26,23)],
                  fill: color, stroke: 1.6)
            let road = Path(roundedRect: CGRect(x: 17, y: 26, width: 22, height: 5), cornerRadius: 1.8)
            ctx.fill(road, with: .color(color))
            ctx.stroke(road, with: .color(ink), lineWidth: 1.5)
        }
        .frame(width: 48, height: 37)
        .frame(height: 40)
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
