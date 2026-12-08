import SwiftUI

/// Reuses the canonical robber, registering glasses in its original 392-point geometry.
struct GameTutorialOptInMascot: View {
    let wearsGlasses: Bool

    var body: some View {
        RobberIdentityMark()
            .overlay {
                if wearsGlasses {
                    Canvas { context, size in
                        let height = min(size.height * 0.86, size.width * 1.72)
                        let scale = height / 392
                        let transform = CGAffineTransform(translationX: size.width / 2, y: size.height / 2)
                            .scaledBy(x: scale, y: scale)
                            .translatedBy(x: -260, y: -253)
                        var frames = Path()
                        frames.addRoundedRect(in: CGRect(x: 192, y: 88, width: 62, height: 58), cornerSize: CGSize(width: 12, height: 12))
                        frames.addRoundedRect(in: CGRect(x: 266, y: 88, width: 62, height: 58), cornerSize: CGSize(width: 12, height: 12))
                        let mapped = frames.applying(transform)
                        context.fill(mapped, with: .color(GameTheme.surface.opacity(0.78)))
                        context.stroke(mapped, with: .color(GameTheme.felt), lineWidth: 10 * scale)
                        var bridge = Path()
                        bridge.move(to: CGPoint(x: 254, y: 108))
                        bridge.addQuadCurve(to: CGPoint(x: 266, y: 108), control: CGPoint(x: 260, y: 99))
                        bridge.move(to: CGPoint(x: 181, y: 102))
                        bridge.addLine(to: CGPoint(x: 192, y: 107))
                        bridge.move(to: CGPoint(x: 328, y: 107))
                        bridge.addLine(to: CGPoint(x: 339, y: 102))
                        context.stroke(bridge.applying(transform), with: .color(GameTheme.felt), style: StrokeStyle(lineWidth: 9 * scale, lineCap: .round))
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityHidden(false)
            .accessibilityLabel("Unlucky Sevens mascot")
            .accessibilityValue(wearsGlasses ? "Wearing nerd glasses" : "Without glasses")
            .accessibilityIdentifier("uls.tipsOptIn.mascot")
    }
}
