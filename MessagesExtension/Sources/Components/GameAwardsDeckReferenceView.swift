import SwiftUI
import ULS_CoreGame

/// Original deck composition only; never inspects remaining or private cards.
struct GameAwardsDeckReferenceView: View {
    private enum Award: String {
        case road = "Longest Road"
        case army = "Largest Army"
    }

    static let anchor = "buildCosts.awards"
    let playerColor: Color
    let onExpand: (() -> Void)?
    @State private var isExpanded = false
    private let deck = makeDeterministicDevDeck(masterSeed: 0)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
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
                #if DEBUG
                if let onExpand {
                    illustratedAwards.onAppear(perform: onExpand)
                } else {
                    standardAwards
                }
                #else
                standardAwards
                #endif
                VStack(spacing: onExpand == nil ? 6 : 9) {
                    category("Knights", card: .knight)
                    category("Victory Points", card: .victoryPoint)
                    category("Road Building", card: .roadBuilding)
                    category("Year of Plenty", card: .yearOfPlenty)
                    category("Monopoly", card: .monopoly)
                }
                .padding(.bottom, onExpand == nil ? 0 : 8)
            }
        }
    }

    @ViewBuilder
    private var standardAwards: some View {
        award(.road, detail: "At least 5 roads in one continuous route. Branches don’t add together; another player’s settlement or city breaks the route.")
        award(.army, detail: "Play at least 3 Knights. Knights still in your hand don’t count.")
        Text("To take either award, exceed its holder’s count. The holder keeps it on a tie.")
            .font(.caption).fixedSize(horizontal: false, vertical: true)
        Divider()
        HStack {
            Text("Development deck").font(.subheadline.bold())
            Spacer()
            Text("\(deck.count) cards").font(.caption)
        }
        Text("Original totals").font(.caption)
    }

    #if DEBUG
    private var illustratedAwards: some View {
        VStack(alignment: .leading, spacing: 14) {
            illustratedAward(.road, detail: "Connect 5 roads in a row. Don’t count side branches. Another player’s settlement or city can break your route.")
            illustratedAward(.army, detail: "Play 3 Knights. Cards in your hand don’t count.")
            Text("Build a longer road or play more Knights to take the award. The current holder wins ties.")
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
            Divider()
            HStack {
                Text("Starting deck").font(.headline)
                Spacer()
                Text("\(deck.count) cards").font(.subheadline)
            }
            .padding(.top, 12)
        }
    }

    private func illustratedAward(_ award: Award, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 10) {
                illustration(award)
                    .frame(width: 68, height: 32)
                    .accessibilityHidden(true)
                Text(award.rawValue).font(.headline).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Text("2 VP").font(.subheadline.weight(.semibold))
                    .fixedSize()
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(GameTheme.accent.opacity(0.28), in: Capsule())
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
                        .frame(width: edge / 0.76, height: 34)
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
                                                 size: CGSize(width: 19, height: 26))
                }
            }
        }
    }
    #endif

    private func award(_ award: Award, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(award.rawValue).font(.subheadline.bold())
                Spacer()
                Text("2 VP").font(.caption.weight(.semibold))
            }
            Text(detail).font(.caption).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func category(_ name: String, card: DevCardV1) -> some View {
        let count = deck.filter { $0 == card }.count
        return HStack {
            #if DEBUG
            if onExpand != nil, let kind = GameDevCardVisualKind(rawValue: card.rawValue) {
                Image(systemName: kind.systemImage)
                    .foregroundStyle(GamePhysicalTurnPalette.devCardFill)
                    .frame(width: 22)
            }
            #endif
            Text(name)
            Spacer()
            Text("\(count)").monospacedDigit()
        }
        .font(onExpand == nil ? .caption : .subheadline)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name)
        .accessibilityValue("\(count)")
        .accessibilityIdentifier("uls.buildCosts.deck.\(card.rawValue)")
    }
}
