#if DEBUG
import SwiftUI

extension EnvironmentValues {
    @Entry var panelHelpPreview: Binding<SetupHelpPreviewTopic?>? = nil
}

struct ScoreHelpLink: ViewModifier {
    @Environment(\.panelHelpPreview) private var help
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let model: GamePlayerDetailsModel

    func body(content: Content) -> some View {
        if let help, model.player.isLocalPlayer, let hidden = model.hiddenVictoryPoints {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                content
                let topic = SetupHelpPreviewTopic.score(shown: model.player.victoryPoints,
                                                        hidden: hidden, total: model.totalVictoryPoints)
                PreviewHelpButton(topic: topic, animates: !reduceMotion, restingColor: GameTheme.felt) {
                    help.wrappedValue = topic
                }
                .buttonStyle(.plain)
            }
        } else {
            content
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
#endif
