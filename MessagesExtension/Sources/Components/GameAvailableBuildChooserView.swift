import SwiftUI
import ULS_CoreGame

struct GameAvailableBuildChooserView: View {
    let items: [GameBuildShelfItem]
    let playerColor: Color
    let onSelect: (GameBuildShelfItem.Kind) -> Void

    #if DEBUG
    @Environment(\.previewsHexTray) private var previewsHexTray
    #endif

    var body: some View {
        ZStack {
            Color.black.opacity(0.48)
            #if DEBUG
            if previewsHexTray {
                HexTrayChoices(items: items, color: playerColor, select: onSelect)
            } else { standardChoices }
            #else
            standardChoices
            #endif
        }
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .buttonStyle(.plain)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.preview.build.chooser")
    }

    private var standardChoices: some View {
            VStack(spacing: 22) {
                Text("Build").font(.title2.weight(.semibold))
                HStack(spacing: 20) {
                    ForEach(items.filter(\.isEnabled)) { item in
                        Button { onSelect(item.kind) } label: {
                            VStack(spacing: 10) {
                                GameTabletopPiecePropView(kind: piece(item.kind), color: playerColor, isSelected: false)
                                    .frame(width: 52, height: 44)
                                Text(item.title).font(.subheadline.weight(.semibold))
                                GameBuildCostRow(cost: item.cost)
                            }
                            .frame(minWidth: 86, minHeight: 120)
                            .contentShape(Rectangle())
                        }
                        .accessibilityIdentifier("uls.preview.build.choice.\(item.kind.rawValue)")
                        .accessibilityLabel(item.title)
                        .accessibilityValue(ResourceV1.allCases.filter { item.cost.count(for: $0) > 0 }
                            .map { "\(item.cost.count(for: $0)) \($0.shortLabel)" }.joined(separator: ", "))
                    }
                }
                if !items.contains(where: \.isEnabled) {
                    Text("No builds available right now.").font(.subheadline)
                }
            }
            .padding(22)
            .background(GameTheme.felt, in: RoundedRectangle(cornerRadius: 16))
            .padding(12)
    }

    private func piece(_ kind: GameBuildShelfItem.Kind) -> GameTabletopPiecePropView.Kind {
        switch kind {
        case .buildRoad: .road
        case .buildSettlement: .settlement
        case .buildCity: .city
        }
    }
}
