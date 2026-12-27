#if DEBUG
import SwiftUI

extension EnvironmentValues {
    @Entry var panelHelpPreview: Binding<SetupHelpPreviewTopic?>? = nil
}

struct ScoreHelpLink: ViewModifier {
    @Environment(\.panelHelpPreview) private var help
    let model: GamePlayerDetailsModel

    func body(content: Content) -> some View {
        if help != nil, model.player.isLocalPlayer, let hidden = model.hiddenVictoryPoints {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                content
                ReferenceHelpLink(topic: .score(shown: model.player.victoryPoints, hidden: hidden,
                                                 total: model.totalVictoryPoints))
            }
        } else {
            content
        }
    }
}

/// Reference panels are cream, so keep the info glyph dark after its first cue.
struct ReferenceHelpLink: View {
    @Environment(\.panelHelpPreview) private var help
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let topic: SetupHelpPreviewTopic

    var body: some View {
        if let help {
            PreviewHelpButton(topic: topic, animates: !reduceMotion, restingColor: GameTheme.felt) {
                help.wrappedValue = topic
            }
            .buttonStyle(.plain)
        }
    }
}

struct ScoreHelpExample: View {
    let shown: Int
    let hidden: Int
    let total: Int

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            amount(shown, label: "Shown")
            Text("+")
            amount(hidden, label: "Hidden")
            Text("=")
            amount(total, label: "Total VP")
        }
        .font(.title2.weight(.medium))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Your score")
        .accessibilityValue("\(total) VP, \(shown) shown, \(hidden) hidden")
        .accessibilityIdentifier("uls.setupHelp.score")
    }

    private func amount(_ value: Int, label: String) -> some View {
        VStack(spacing: 5) {
            Text("\(value)").font(.largeTitle.bold()).monospacedDigit()
            Text(label).font(.subheadline.weight(.medium))
        }
        .frame(maxWidth: 76)
    }
}

struct LongestRoadHelpExample: View {
    let color: Color

    var body: some View {
        // Each road ends at the next corner of a point-up hex.
        let edge: CGFloat = 46
        let run = edge * sqrt(3) / 2
        HStack(spacing: 0) {
            ForEach(0..<5, id: \.self) { index in
                GameTabletopPiecePropView(kind: .road, color: color, isSelected: false)
                    .frame(width: edge / 0.76, height: 44)
                    .rotationEffect(.degrees(index.isMultiple(of: 2) ? -30 : 30))
                    .frame(width: run)
            }
        }
        .frame(height: 58)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Five roads in a single route")
        .accessibilityIdentifier("uls.setupHelp.longestRoad")
    }
}

struct LargestArmyHelpExample: View {
    var body: some View {
        HStack(spacing: 10) {
            ForEach(0..<3, id: \.self) { _ in
                GameTabletopPortraitCardView(face: .ownedDevelopment(.knight), size: CGSize(width: 50, height: 68))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Three Knights played")
        .accessibilityIdentifier("uls.setupHelp.largestArmy")
    }
}
#endif
