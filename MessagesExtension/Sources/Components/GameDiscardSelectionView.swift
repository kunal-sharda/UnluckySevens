import SwiftUI
import ULS_CoreGame

struct GameDiscardSelectionView: View {
    let requiredCount: Int
    let hand: [GameHandChip]
    let selectedCounts: [ResourceV1: Int]
    let onAdd: ((ResourceV1) -> Void)?
    let onRemove: ((ResourceV1) -> Void)?
    let onSubmit: () -> Void
    let onOpenBuildCosts: () -> Void

    var ownedPanel: GameDevCardPanelModel? = nil
    var onInspect: () -> Void = {}

    private var selectedCount: Int { selectedCounts.values.reduce(0, +) }

    var body: some View {
        VStack(spacing: GameDiscardLayout.rowSpacing) {
            HStack(spacing: ownedPanel?.cards.isEmpty == false ? 5 : 10) {
                ForEach(hand) { chip in
                    GameDiscardResourceSelectionView(chip: chip,
                        selected: selectedCounts[chip.resource] ?? 0,
                        canAdd: selectedCount < requiredCount && (selectedCounts[chip.resource] ?? 0) < chip.count,
                        onAdd: { onAdd?(chip.resource) }, onRemove: { onRemove?(chip.resource) })
                }
                if let ownedPanel, !ownedPanel.cards.isEmpty {
                    Button(action: onInspect) {
                        GameTabletopPortraitCardView(face: .developmentBack, size: CGSize(width: 38, height: GameDiscardLayout.cardHeight),
                            count: ownedPanel.cards.reduce(0) { $0 + $1.count }, stackDepth: 2)
                            .frame(width: 44, height: GameDiscardLayout.cardHeight).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Owned Dev Cards")
                    .accessibilityValue(ownedPanel.ownedDescription)
                    .accessibilityIdentifier("uls.physicalProps.ownedDevCards")
                    .frame(height: GameDiscardLayout.selectionHeight, alignment: .top)
                }
            }

            HStack(spacing: 8) {
                GameForcedBuildCostsButtonView(onOpen: onOpenBuildCosts)
                Spacer(minLength: 0)
                VStack(spacing: 2) {
                    Text("\(selectedCount) / \(requiredCount)")
                        .font(.headline).monospacedDigit()
                        .foregroundStyle(GamePhysicalTurnPalette.selectedKeyline)
                    Text("selected").font(.caption2)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityIdentifier("uls.discard.progress")
                .accessibilityLabel("Discard selection")
                .accessibilityValue("\(selectedCount) of \(requiredCount) selected")
                Spacer(minLength: 0)
                Button("Confirm", action: onSubmit)
                    .buttonStyle(GameTabletopActionButtonStyle(emphasis: .primary, solidBackground: true))
                    .frame(width: 100, height: GameDiscardLayout.controlHeight)
                    .disabled(selectedCount != requiredCount)
                    .opacity(selectedCount == requiredCount ? 1 : 0.46)
                    .accessibilityIdentifier("uls.discard.submit")
                    .accessibilityHint(selectedCount == requiredCount ? "Submits this discard" : "Select exactly \(requiredCount) cards first")
            }
            .frame(height: GameDiscardLayout.controlHeight)
        }
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .frame(maxWidth: 316, maxHeight: .infinity, alignment: .bottom)
        .frame(maxWidth: .infinity)
    }
}
