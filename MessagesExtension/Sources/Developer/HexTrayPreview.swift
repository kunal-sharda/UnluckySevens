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
            // Match the merchant ship's ink and hull.
            let ink = Color(red: 36/255, green: 29/255, blue: 23/255)
            let wood = Color(red: 165/255, green: 102/255, blue: 50/255)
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
            piece([(5,49), (17,40), (62,40), (75,49), (63,61), (18,61)], wood)
            piece([(33,49), (33,23), (46,11), (59,23), (59,33),
                   (68,33), (68,49)], color)
            piece([(12,49), (12,35), (24,25), (36,35), (36,49)], color)
            draw(Path(roundedRect: CGRect(x: 22, y: 48, width: 36, height: 7), cornerRadius: 2), color, width: 2.5)
        }
        .frame(width: 41, height: 36)
        .modifier(TrayIllustrationFinish())
        .frame(height: 40)
    }
}

private struct TrayIllustrationFinish: ViewModifier {
    func body(content: Content) -> some View {
        content
            .shadow(color: .black.opacity(0.20), radius: 1.5, x: 0, y: 1)
            .accessibilityHidden(true)
    }
}

struct BuildCostScrollPreview: View {
    var body: some View {
        Canvas { ctx, size in
            ctx.scaleBy(x: size.width / 80, y: size.height / 70)
            let ink = Color(red: 36/255, green: 29/255, blue: 23/255)
            let paper = Color(red: 240/255, green: 232/255, blue: 216/255)
            let wood = Color(red: 165/255, green: 102/255, blue: 50/255)
            func outline(_ path: Path, _ fill: Color) {
                ctx.fill(path, with: .color(fill))
                ctx.stroke(path, with: .color(ink), style: StrokeStyle(lineWidth: 2.7, lineJoin: .round))
            }

            // Opposite curls keep the middle of the sheet clear for the price list.
            outline(Path(roundedRect: CGRect(x: 10, y: 6, width: 30, height: 13), cornerRadius: 6), wood)
            var sheet = Path()
            sheet.move(to: CGPoint(x: 16, y: 6))
            sheet.addLine(to: CGPoint(x: 55, y: 6))
            sheet.addQuadCurve(to: CGPoint(x: 63, y: 14), control: CGPoint(x: 63, y: 6))
            sheet.addLine(to: CGPoint(x: 61, y: 56))
            sheet.addLine(to: CGPoint(x: 60, y: 64))
            sheet.addLine(to: CGPoint(x: 19, y: 64))
            sheet.addQuadCurve(to: CGPoint(x: 15, y: 57), control: CGPoint(x: 15, y: 64))
            sheet.addLine(to: CGPoint(x: 19, y: 15))
            sheet.addQuadCurve(to: CGPoint(x: 16, y: 6), control: CGPoint(x: 19, y: 8))
            sheet.closeSubpath()
            outline(sheet, paper)
            var curl = Path()
            curl.move(to: CGPoint(x: 19, y: 64))
            curl.addQuadCurve(to: CGPoint(x: 26, y: 53), control: CGPoint(x: 27, y: 64))
            curl.addLine(to: CGPoint(x: 69, y: 53))
            curl.addQuadCurve(to: CGPoint(x: 61, y: 64), control: CGPoint(x: 70, y: 64))
            curl.closeSubpath()
            outline(curl, wood)
            for row in 0..<3 {
                let y = CGFloat(18 + row * 12)
                let x = CGFloat(27 - row)
                ctx.fill(Path(ellipseIn: CGRect(x: x-3, y: y-3, width: 6, height: 6)), with: .color(ink))
                ctx.fill(Path(roundedRect: CGRect(x: x+7, y: y-1.8, width: row == 2 ? 15 : 21, height: 3.6),
                              cornerRadius: 1.8), with: .color(ink))
            }
        }
        .frame(width: 41, height: 36)
        .modifier(TrayIllustrationFinish())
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
