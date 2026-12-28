import SwiftUI

extension EnvironmentValues {
    @Entry var panelHelp: Binding<GameHelpTopic?>? = nil
}

struct ScoreHelpLink: ViewModifier {
    @Environment(\.panelHelp) private var help
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let model: GamePlayerDetailsModel

    func body(content: Content) -> some View {
        if let help, model.player.isLocalPlayer, let hidden = model.hiddenVictoryPoints {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                content
                let topic = GameHelpTopic.score(shown: model.player.victoryPoints,
                                                        hidden: hidden, total: model.totalVictoryPoints)
                GameHelpButton(topic: topic, animates: !reduceMotion, onPaper: true) {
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
