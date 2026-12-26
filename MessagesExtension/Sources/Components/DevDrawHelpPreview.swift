#if DEBUG
import SwiftUI

/// Visual checkpoint on the existing private, accepted-purchase path.
struct DevDrawHelpPreview: View {
    let kind: GameDevCardVisualKind
    let firstDraw: Bool
    let dismiss: () -> Void
    let disable: () -> Void

    private var effect: String {
        switch kind {
        case .knight: "Move the robber and steal a random resource card. The 7 discard rule doesn’t apply to Knights."
        case .monopoly: "Pick a resource. Everyone else gives you all their cards of that type."
        case .victoryPoint: "This adds one hidden VP to your total. If you ever hit 10 VPs with the inclusion of these cards, they get automatically played!"
        case .roadBuilding: "Build up to two roads for free. The usual placement rules still apply."
        case .yearOfPlenty: "Take any two resources from the Bank. You can take two of the same kind."
        }
    }

    var body: some View {
        VStack(spacing: 16) {
            ViewThatFits(in: .vertical) {
                lesson.fixedSize(horizontal: false, vertical: true)
                ScrollView { lesson }.scrollBounceBehavior(.basedOnSize)
            }
            VStack(spacing: 4) {
                Button(action: dismiss) {
                    Text("Got it")
                        .font(.headline)
                        .foregroundStyle(GameTheme.surface)
                        .frame(maxWidth: .infinity, minHeight: 46)
                        .background(GameTheme.felt, in: RoundedRectangle(cornerRadius: 9))
                }
                .accessibilityIdentifier("uls.tutorial.devTiming.dismiss")
                Button("Turn off tips", action: disable)
                    .font(.subheadline.weight(.medium))
                    .frame(minHeight: 44)
                    .accessibilityIdentifier("uls.tutorial.devTiming.disableTutorials")
            }
            .buttonStyle(.plain)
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
            HStack(spacing: 16) {
                GameTabletopPortraitCardView(face: .ownedDevelopment(kind), size: CGSize(width: 64, height: 86))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 6) {
                    Text(kind.title)
                        .font(.title3.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text(effect)
                        .font(.body)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("uls.tutorial.devTiming.explanation")
                }
            }
            if firstDraw {
                Divider()
                VStack(alignment: .leading, spacing: 12) {
                    rule("calendar", "New action cards are ready next turn. You can play one per turn, before or after you roll.")
                    if kind != .victoryPoint {
                        rule("star.fill", "VP cards count right away.")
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
#endif
