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
            ctx.scaleBy(x: size.width / 80, y: size.height / 70)
            // Match merchant_ship_colored's ink, hull and sails.
            let ink = Color(red: 36/255, green: 29/255, blue: 23/255)
            let wood = Color(red: 165/255, green: 102/255, blue: 50/255)
            let cream = Color(red: 240/255, green: 232/255, blue: 216/255)
            func draw(_ path: Path, _ fill: Color, width: CGFloat = 2.7) {
                ctx.fill(path, with: .color(fill))
                ctx.stroke(path, with: .color(ink), style: StrokeStyle(lineWidth: width, lineJoin: .round))
            }
            func piece(_ points: [(CGFloat, CGFloat)], _ fill: Color) {
                var path = Path()
                path.addLines(points.map { CGPoint(x: $0.0, y: $0.1) })
                path.closeSubpath()
                draw(path, fill)
            }

            // Low cut corners keep the wooden tray visible under the skyline.
            piece([(5,51), (17,42), (62,42), (75,51), (63,63), (18,63)], wood)
            piece([(33,48), (33,27), (46,16), (59,27), (59,36),
                   (68,36), (68,51), (33,51)], cream)
            piece([(12,51), (12,38), (24,28), (36,38), (36,51)], cream)
            var mast = Path()
            mast.move(to: CGPoint(x: 46, y: 16))
            mast.addLine(to: CGPoint(x: 46, y: 4))
            ctx.stroke(mast, with: .color(ink), lineWidth: 2.6)
            var flag = Path()
            flag.move(to: CGPoint(x: 46, y: 5))
            flag.addCurve(to: CGPoint(x: 65, y: 7), control1: CGPoint(x: 54, y: 1), control2: CGPoint(x: 58, y: 10))
            flag.addQuadCurve(to: CGPoint(x: 60, y: 13), control: CGPoint(x: 63, y: 11))
            flag.addCurve(to: CGPoint(x: 46, y: 12), control1: CGPoint(x: 55, y: 14), control2: CGPoint(x: 52, y: 9))
            flag.closeSubpath()
            draw(flag, color, width: 2.2)
            draw(Path(roundedRect: CGRect(x: 22, y: 50, width: 36, height: 7), cornerRadius: 2), color, width: 2.3)
        }
        .frame(width: 41, height: 36)
        .shadow(color: .black.opacity(0.20), radius: 1.5, y: 1)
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
