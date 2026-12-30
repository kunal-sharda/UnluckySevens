import SwiftUI

struct GameDevelopmentHelp: View {
    let kind: GameDevCardVisualKind
    let firstDraw: Bool
    let dismiss: () -> Void
    let disable: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            ViewThatFits(in: .vertical) {
                lesson.fixedSize(horizontal: false, vertical: true)
                ScrollView { lesson }.scrollBounceBehavior(.basedOnSize)
            }
            GameHelpActions(close: dismiss, disable: disable, isDraw: true)
        }
        .foregroundStyle(GameTheme.felt)
        .padding(.horizontal, 22)
        .padding(.top, 22)
        .padding(.bottom, 10)
        .frame(maxWidth: 350)
        .background(GameTheme.surface, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 8)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityIdentifier("uls.tutorial.devTiming.surface")
    }

    private var lesson: some View {
        VStack(spacing: 18) {
            if firstDraw {
                Text("Development Cards")
                    .font(.title3.bold())
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
            }
            GameDevelopmentEffect(kind: kind, compact: false)
            if firstDraw {
                Divider()
                VStack(alignment: .leading, spacing: 12) {
                    rule("rectangle.stack", "Find new cards in your hand. Tap the blue stack to see them.")
                    rule("calendar", GameHelpTopic.development.text)
                    rule("person.crop.circle", "Tap any player’s name to see which Development Cards they’ve played.")
                    if kind != .victoryPoint {
                        rule("star.fill", "VP cards count immediately.")
                    }
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("uls.tutorial.devTiming.generalGuidance")
            }
        }
    }

    private func rule(_ icon: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(Color(red: 0.56, green: 0.32, blue: 0.07))
                .frame(width: 20)
                .accessibilityHidden(true)
            Text(text).fixedSize(horizontal: false, vertical: true)
        }
        .font(.subheadline)
    }
}

struct GameDevelopmentEffect: View {
    let kind: GameDevCardVisualKind
    let compact: Bool

    private var effect: String {
        switch kind {
        case .knight: "Move the robber and steal a random resource card. The 7 discard rule doesn’t apply to Knights."
        case .monopoly: "Pick a resource. Everyone else gives you all their cards of that type."
        case .victoryPoint: "This adds 1 hidden VP. If you have 10+ points on your turn, your VP cards reveal automatically."
        case .roadBuilding: "Build two roads for free. The usual placement rules still apply."
        case .yearOfPlenty: "Take any two resources from the Bank. You can take two of the same kind."
        }
    }

    var body: some View {
        HStack(spacing: 16) {
            GameTabletopPortraitCardView(face: .ownedDevelopment(kind), size: compact ? CGSize(width: 36, height: 48) : CGSize(width: 64, height: 86))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text(kind.title)
                    .font(compact ? .headline : .title3.bold())
                    .accessibilityAddTraits(.isHeader)
                Text(effect)
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("uls.tutorial.devTiming.explanation")
            }
        }
    }
}
