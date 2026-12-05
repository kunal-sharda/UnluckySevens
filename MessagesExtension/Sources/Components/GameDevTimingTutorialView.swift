import SwiftUI

/// A private, query-backed new-card tutorial. It cannot purchase, play or reveal a card.
struct GameDevTimingTutorialView: View {
    let panel: GameDevCardPanelModel
    let kind: GameDevCardVisualKind
    let onDismiss: () -> Void
    let onDisableTutorialPopups: () -> Void
    let onDisableTip: () -> Void
    var onEnableTip: () -> Void = {}
    var showsGeneralGuidance = false

    private var newCard: GameDevCardTileModel? {
        guard panel.newCounts.contains(where: { $0.title == kind.title && $0.count > 0 }) else {
            return nil
        }
        return panel.cards.first { $0.kind == kind }
    }

    var body: some View {
        if let card = newCard {
            ViewThatFits(in: .vertical) {
                content(card: card)
                    .padding(20)
                    .fixedSize(horizontal: false, vertical: true)
                ScrollView {
                    content(card: card)
                        .padding(20)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .frame(maxWidth: 326)
            .foregroundStyle(GamePhysicalTurnPalette.primaryText)
            .background(GameTheme.felt, in: RoundedRectangle(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(GamePhysicalTurnPalette.selectedKeyline.opacity(0.45), lineWidth: 1)
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("uls.tutorial.devTiming.surface")
        }
    }

    private func content(card: GameDevCardTileModel) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your new Dev Card")
                .font(GameTheme.titleFont)
                .accessibilityAddTraits(.isHeader)

            HStack(spacing: 16) {
                GameTabletopPortraitCardView(
                    face: .ownedDevelopment(card.kind),
                    size: CGSize(width: 54, height: 68)
                )
                VStack(alignment: .leading, spacing: 4) {
                    Text(card.kind.title)
                        .font(.headline)
                    Text(card.kind == .victoryPoint ? "Counts toward your score" : "Available from your next turn")
                        .font(.subheadline)
                        .foregroundStyle(GamePhysicalTurnPalette.primaryText.opacity(0.85))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(explanation)
                    .font(GameTheme.bodyFont)
                    .foregroundStyle(GamePhysicalTurnPalette.primaryText.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("uls.tutorial.devTiming.explanation")
            }

            if showsGeneralGuidance {
                Text("Find your Dev Cards beside your resources. Play one action card per turn, before or after rolling. New action cards wait until your next turn. VP cards count immediately.")
                    .font(.subheadline)
                    .foregroundStyle(GamePhysicalTurnPalette.primaryText.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("uls.tutorial.devTiming.generalGuidance")
            }

            VStack(spacing: 12) {
                Button(action: onDismiss) {
                    Text("Got it")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(GameTabletopActionButtonStyle(emphasis: .primary, solidBackground: true))
                .accessibilityIdentifier("uls.tutorial.devTiming.dismiss")

                GameTutorialPreferenceControls(
                    onDisableTip: onDisableTip, onDisableAll: onDisableTutorialPopups,
                    accessibilityPrefix: "uls.tutorial.devTiming",
                    disableAllIdentifier: "uls.tutorial.devTiming.disableTutorials", onEnableTip: onEnableTip
                )
            }
        }
    }

    private var explanation: String {
        switch kind {
        case .knight: "Move the robber and steal one resource card."
        case .monopoly: "Choose a resource and take all cards of that type from the other players."
        case .yearOfPlenty: "Take two resource cards of your choice from the Bank."
        case .roadBuilding: "Build up to two roads for free."
        case .victoryPoint: "Gain one hidden victory point that reveals automatically when you win."
        }
    }
}
