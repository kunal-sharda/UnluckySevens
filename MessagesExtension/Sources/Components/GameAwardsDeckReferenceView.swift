import SwiftUI
import ULS_CoreGame

/// Original deck composition only; never inspects remaining or private cards.
struct GameAwardsDeckReferenceView: View {
    @Environment(\.panelHelp) private var help
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private enum Award: String {
        case road = "Longest Road"
        case army = "Largest Army"
    }

    static let anchor = "buildCosts.awards"
    let playerColor: Color
    let onExpand: () -> Void
    @State private var isExpanded = false
    private let deck = makeDeterministicDevDeck(masterSeed: 0)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Divider()
            Button { isExpanded.toggle() } label: {
                HStack {
                    Text("Awards & development cards").font(.subheadline.weight(.semibold))
                    Spacer(minLength: 4)
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down").font(.caption.bold())
                }.frame(minHeight: 44).contentShape(Rectangle())
            }
            .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")
            .accessibilityIdentifier("uls.buildCosts.extras")
            if isExpanded {
                illustratedAwards.onAppear(perform: onExpand)
                VStack(spacing: 9) {
                    category("Knights", card: .knight)
                    category("Victory Points", card: .victoryPoint)
                    category("Road Building", card: .roadBuilding)
                    category("Year of Plenty", card: .yearOfPlenty)
                    category("Monopoly", card: .monopoly)
                }
                .foregroundStyle(GameTheme.ink)
                .padding(.bottom, 8)
            }
        }
    }

    private var illustratedAwards: some View {
        VStack(alignment: .leading, spacing: 11) {
            illustratedAward(.road, detail: "Connect 5 roads in a row. Don’t count side branches. Another player’s settlement or city can break your route.")
            illustratedAward(.army, detail: "Play 3 Knights. Cards in your hand don’t count.")
            sharedAwardRule
            HStack {
                Text("Starting deck").font(.headline.bold())
                if let help {
                    GameHelpButton(topic: .development, animates: !reduceMotion, onPaper: true) {
                        help.wrappedValue = .development
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
                Text("\(deck.count) cards").font(.subheadline.weight(.semibold))
            }
            .padding(.top, 8)
        }
        .foregroundStyle(GameTheme.ink)
    }

    private var sharedAwardRule: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("Taking either award")
                .font(.subheadline.bold())
                .foregroundStyle(GameTheme.noteHeading)
                .accessibilityAddTraits(.isHeader)
            Text("Build a longer road or play more Knights. The current holder wins ties.")
                .font(.subheadline)
                .foregroundStyle(GameTheme.felt)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(GameTheme.noteFill, in: RoundedRectangle(cornerRadius: 8))
    }

    private func illustratedAward(_ award: Award, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 10) {
                illustration(award)
                    .frame(width: 68, height: 32)
                    .saturation(1.2)
                    .contrast(1.1)
                    .accessibilityHidden(true)
                Text(award.rawValue).font(.headline.bold()).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Text("2 VP").font(.subheadline.bold())
                    .fixedSize()
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(GameTheme.accent, in: Capsule())
            }
            Text(detail).font(.subheadline).fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private func illustration(_ award: Award) -> some View {
        switch award {
        case .road:
            // Draw at double size to keep the outlines proportional on short roads.
            let edge: CGFloat = 28
            HStack(spacing: 0) {
                ForEach(0..<5, id: \.self) { index in
                    GameTabletopPiecePropView(kind: .road, color: playerColor, isSelected: false)
                        .frame(width: edge / 0.76, height: 42)
                        .rotationEffect(.degrees(index.isMultiple(of: 2) ? -30 : 30))
                        .frame(width: edge * sqrt(3) / 2)
                }
            }
            .fixedSize()
            .scaleEffect(0.5)
        case .army:
            HStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { _ in
                    GameTabletopPortraitCardView(face: .ownedDevelopment(.knight),
                                                 size: CGSize(width: 20, height: 28))
                }
            }
        }
    }

    private func category(_ name: String, card: DevCardV1) -> some View {
        let count = deck.filter { $0 == card }.count
        return HStack {
            if let kind = GameDevCardVisualKind(rawValue: card.rawValue) {
                Image(systemName: kind.systemImage)
                    .foregroundStyle(GamePhysicalTurnPalette.devCardFill)
                    .saturation(1.25)
                    .contrast(1.15)
                    .frame(width: 22)
            }
            Text(name)
            Spacer()
            Text("\(count)").monospacedDigit()
                .fontWeight(.bold)
        }
        .font(.subheadline)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name)
        .accessibilityValue("\(count)")
        .accessibilityIdentifier("uls.buildCosts.deck.\(card.rawValue)")
    }
}
