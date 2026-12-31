#if DEBUG
import SwiftUI

struct LobbyEditionLetteringPreview: View {
    let style: Int
    let selected: Bool
    let still: Bool

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: still)) { time in
            let phase = still ? 0.3 : (time.date.timeIntervalSinceReferenceDate / 1.8).truncatingRemainder(dividingBy: 1)
            let sweep = phase * 2.15 - 0.28
            let pulse = still ? 0 : sin(phase * 4 * .pi)
            let gold = Color(red: 1, green: 0.69, blue: 0.13)
            let lemon = Color(red: 1, green: 0.91, blue: 0.14)
            let base = selected ? (style == 0 ? lemon : gold) : GameTheme.surfaceRaised
            lettering
                .fixedSize()
                .foregroundStyle(LinearGradient(
                    colors: [base, .yellow, .white, .white, .yellow, base],
                    startPoint: UnitPoint(x: sweep - 0.18, y: 0),
                    endPoint: UnitPoint(x: sweep + 0.18, y: 1)
                ))
                .shadow(color: Color(red: 0.42, green: 0.21, blue: 0.04), radius: 0, x: 2, y: 2)
                .shadow(color: .black.opacity(0.6), radius: 1, y: 2)
                .scaleEffect(1 + (style == 2 ? 0 : 0.045 * pulse))
                .rotationEffect(.degrees([ -9.0, -6.0, 0.0 ][style]))
        }
    }

    @ViewBuilder private var lettering: some View {
        switch style {
        case 0:
            PixelSplash().frame(width: 156, height: 18)
        case 1:
            Text("5896 Edition!")
                .font(.system(size: 25, weight: .black, design: .rounded).italic())
                .tracking(-0.8)
        default:
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("5896").font(.system(size: 28, weight: .black, design: .serif))
                Text("EDITION").font(.system(size: 14, weight: .heavy, design: .serif)).tracking(2)
            }
        }
    }
}

private struct PixelSplash: Shape {
    // Original seven-row lettering. Each row stores the lit pixels of one glyph.
    private static let letters: [(Int, [Int])] = [
        (5, [31,16,30,1,1,17,14]), (5, [14,17,17,14,17,17,14]),
        (5, [14,17,17,15,1,2,12]), (5, [6,8,16,30,17,17,14]),
        (2, []), (5, [31,16,16,30,16,16,31]), (5, [1,1,15,17,17,17,15]),
        (1, [1,0,1,1,1,1,1]), (4, [4,4,15,4,4,4,3]), (1, [1,0,1,1,1,1,1]),
        (5, [0,0,14,17,17,17,14]), (5, [0,0,30,17,17,17,17]), (1, [1,1,1,1,1,0,1])
    ]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let unit = rect.width / CGFloat(Self.letters.reduce(-1) { $0 + $1.0 + 1 })
        let height = rect.height / 7
        var x = rect.minX
        for (width, rows) in Self.letters {
            for (row, bits) in rows.enumerated() {
                for column in 0..<width where bits & (1 << (width - column - 1)) != 0 {
                    path.addRect(CGRect(x: x + CGFloat(column) * unit, y: rect.minY + CGFloat(row) * height,
                                        width: unit + 0.2, height: height + 0.2))
                }
            }
            x += CGFloat(width + 1) * unit
        }
        return path
    }
}
#endif
