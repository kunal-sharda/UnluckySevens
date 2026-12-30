#if DEBUG
import SwiftUI

/// Match by public roster position even when names coincide or the local tab moves.
struct OwnerMark: Shape {
    private let seat: Int
    var name: String { ["circle", "triangle", "square", "cross"][seat] }

    init?(owner: String, order: [String]) {
        guard let index = order.firstIndex(of: owner), index < 4 else { return nil }
        seat = index
    }

    func path(in rect: CGRect) -> Path {
        switch seat {
        case 0: return Path(ellipseIn: rect)
        case 1:
            var path = Path()
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
            return path
        case 2: return Path(rect)
        default:
            let cross: [CGPoint] = [
                .init(x: 3, y: 0), .init(x: 7, y: 0), .init(x: 7, y: 3), .init(x: 10, y: 3),
                .init(x: 10, y: 7), .init(x: 7, y: 7), .init(x: 7, y: 10), .init(x: 3, y: 10),
                .init(x: 3, y: 7), .init(x: 0, y: 7), .init(x: 0, y: 3), .init(x: 3, y: 3)
            ]
            var path = Path()
            path.addLines(cross.map {
                CGPoint(x: rect.minX + $0.x * rect.width / 10, y: rect.minY + $0.y * rect.height / 10)
            })
            path.closeSubpath()
            return path
        }
    }
}
#endif
