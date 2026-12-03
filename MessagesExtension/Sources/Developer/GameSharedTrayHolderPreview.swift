#if DEBUG
import SwiftUI

/// Tapered ends and a continuous front edge give the flat holder a physical footprint.
struct GameSharedTrayHolderPreview: View {
    var body: some View {
        Canvas { context, size in
            let width = size.width
            let height = size.height
            let shell = Path { path in
                path.move(to: CGPoint(x: 15, y: 0))
                path.addLine(to: CGPoint(x: width - 15, y: 0))
                path.addQuadCurve(to: CGPoint(x: width - 8, y: 6), control: CGPoint(x: width - 10, y: 0))
                path.addLine(to: CGPoint(x: width - 1, y: height - 12))
                path.addQuadCurve(to: CGPoint(x: width - 10, y: height), control: CGPoint(x: width + 1, y: height))
                path.addLine(to: CGPoint(x: 10, y: height))
                path.addQuadCurve(to: CGPoint(x: 1, y: height - 12), control: CGPoint(x: -1, y: height))
                path.addLine(to: CGPoint(x: 8, y: 6))
                path.addQuadCurve(to: CGPoint(x: 15, y: 0), control: CGPoint(x: 10, y: 0))
                path.closeSubpath()
            }
            context.fill(shell, with: .color(Color(red: 0.38, green: 0.35, blue: 0.28)))
            context.stroke(shell, with: .color(.black.opacity(0.28)), lineWidth: 0.8)

            let well = Path { path in
                path.move(to: CGPoint(x: 16, y: 3))
                path.addLine(to: CGPoint(x: width - 16, y: 3))
                path.addQuadCurve(to: CGPoint(x: width - 11, y: 7), control: CGPoint(x: width - 12, y: 3))
                path.addLine(to: CGPoint(x: width - 6, y: height - 19))
                path.addLine(to: CGPoint(x: 6, y: height - 19))
                path.addLine(to: CGPoint(x: 11, y: 7))
                path.addQuadCurve(to: CGPoint(x: 16, y: 3), control: CGPoint(x: 12, y: 3))
                path.closeSubpath()
            }
            context.fill(well, with: .color(Color(red: 0.14, green: 0.20, blue: 0.16)))
            context.stroke(well, with: .color(Color(red: 0.58, green: 0.53, blue: 0.43)), lineWidth: 1)
        }
    }
}
#endif
