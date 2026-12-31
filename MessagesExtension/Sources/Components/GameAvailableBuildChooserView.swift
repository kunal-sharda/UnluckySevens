import SwiftUI
import ULS_CoreGame

struct GameAvailableBuildChooserView: View {
    let items: [GameBuildShelfItem]
    let playerColor: Color
    let onSelect: (GameBuildShelfItem.Kind) -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.48)
            ViewThatFits(in: .vertical) {
                choices.fixedSize(horizontal: false, vertical: true)
                ScrollView { choices }
            }
            .padding(14)
            .background(GameTheme.felt, in: RoundedRectangle(cornerRadius: 19))
            .overlay(RoundedRectangle(cornerRadius: 19).stroke(.brown, lineWidth: 3))
            .padding(12)
        }
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .buttonStyle(.plain)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.preview.build.chooser")
    }

    @Environment(\.dynamicTypeSize) private var typeSize

    private var choices: some View {
        VStack(spacing: 16) {
            HStack(spacing: 9) {
                GameBuildPiecesView(playerColor: playerColor)
                Text("Build").font(.title2.bold())
            }
            if typeSize.isAccessibilitySize {
                VStack(spacing: 8) { columns }
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 4) { columns }
                    VStack(spacing: 8) { columns }
                }
            }
        }
    }

    private var columns: some View {
        ForEach(items) { item in
            if item.isEnabled {
                Button { onSelect(item.kind) } label: { column(item) }
                    .accessibilityIdentifier("uls.preview.build.choice.\(item.kind.rawValue)")
                    .accessibilityLabel(item.title)
                    .accessibilityValue(spokenValue(item))
            } else {
                column(item)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(item.title)
                    .accessibilityValue(spokenValue(item))
                    .accessibilityIdentifier("uls.build.stock.\(item.kind.rawValue)")
            }
        }
    }

    private func spokenValue(_ item: GameBuildShelfItem) -> String {
        let detail = item.isEnabled
            ? ResourceV1.allCases.filter { item.cost.count(for: $0) > 0 }
                .map { "\(item.cost.count(for: $0)) \($0.shortLabel)" }.joined(separator: ", ")
            : item.unavailableReason ?? "Unavailable"
        return [item.remainingCount.map { "\($0) left" }, detail].compactMap { $0 }.joined(separator: ", ")
    }

    private func column(_ item: GameBuildShelfItem) -> some View {
        VStack(spacing: 7) {
            GameTabletopPiecePropView(kind: piece(item.kind), color: playerColor, isSelected: false)
                .frame(width: 44, height: 38)
                .opacity(item.isEnabled ? 1 : 0.5)
            Text(item.title).font(.subheadline.bold())
            if let count = item.remainingCount {
                Text("\(count) left").font(.caption.weight(.medium)).monospacedDigit()
            }
            if item.isEnabled {
                GameBuildCostRow(cost: item.cost).frame(minHeight: 28)
            } else {
                Text(item.unavailableReason ?? "Unavailable")
                    .font(.caption).multilineTextAlignment(.center).frame(minHeight: 28)
            }
        }
        .frame(minWidth: 90, maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(.white.opacity(item.isEnabled ? 0.08 : 0), in: RoundedRectangle(cornerRadius: 12))
        .contentShape(Rectangle())
    }

    private func piece(_ kind: GameBuildShelfItem.Kind) -> GameTabletopPiecePropView.Kind {
        switch kind {
        case .buildRoad: .road
        case .buildSettlement: .settlement
        case .buildCity: .city
        }
    }
}
