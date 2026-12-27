import SwiftUI
import ULS_CoreGame

/// Original deck composition only; never inspects remaining or private cards.
struct GameAwardsDeckReferenceView: View {
    private enum Award: String {
        case road = "Longest Road"
        case army = "Largest Army"
    }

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
                VStack(spacing: 6) {
                    category("Knights", card: .knight)
                    category("Victory Points", card: .victoryPoint)
                    category("Road Building", card: .roadBuilding)
                    category("Year of Plenty", card: .yearOfPlenty)
                    category("Monopoly", card: .monopoly)
                }
            }
        }
    }

    private func award(_ award: Award, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(award.rawValue).font(.subheadline.bold())
                #if DEBUG
                ReferenceHelpLink(topic: award == .road ? .longestRoad : .largestArmy)
                #endif
                Spacer()
                Text("2 VP").font(.caption.weight(.semibold))
            }
            Text(detail).font(.caption).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func category(_ name: String, card: DevCardV1) -> some View {
        let count = deck.filter { $0 == card }.count
        return HStack {
            Text(name)
            Spacer()
            Text("\(count)").monospacedDigit()
        }
        .font(.caption)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name)
        .accessibilityValue("\(count)")
        .accessibilityIdentifier("uls.buildCosts.deck.\(card.rawValue)")
    }
}
