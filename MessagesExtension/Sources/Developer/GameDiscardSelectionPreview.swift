#if DEBUG
import SwiftUI
import ULS_CoreGame

struct GameDiscardSelectionPreview: View {
    let requiredCount: Int
    let hand: [GameHandChip]
    let selectedCounts: [ResourceV1: Int]
    let onAdd: ((ResourceV1) -> Void)?
    let onRemove: ((ResourceV1) -> Void)?
    let onSubmit: () -> Void
    let onOpenBuildCosts: () -> Void

    private var selectedCount: Int { selectedCounts.values.reduce(0, +) }

    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: 10) {
                ForEach(hand) { chip in
                    GameDiscardResourceSelectionPreview(chip: chip,
                        selected: selectedCounts[chip.resource] ?? 0,
                        canAdd: selectedCount < requiredCount && (selectedCounts[chip.resource] ?? 0) < chip.count,
                        onAdd: { onAdd?(chip.resource) }, onRemove: { onRemove?(chip.resource) })
                }
            }

            HStack(spacing: 8) {
                GameForcedBuildCostsButtonPreview(onOpen: onOpenBuildCosts)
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
                    .frame(width: 100, height: 44)
                    .disabled(selectedCount != requiredCount)
                    .opacity(selectedCount == requiredCount ? 1 : 0.46)
                    .accessibilityIdentifier("uls.discard.submit")
                    .accessibilityHint(selectedCount == requiredCount ? "Submits this discard" : "Select exactly \(requiredCount) cards first")
            }
            .frame(height: 44)
        }
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .frame(maxWidth: 316, maxHeight: .infinity, alignment: .bottom)
        .frame(maxWidth: .infinity)
    }
}
#endif
