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

    private var selectedCount: Int { selectedCounts.values.reduce(0, +) }

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 10) {
                ForEach(hand) { chip in
                    GameDiscardResourceSelectionPreview(chip: chip,
                        selected: selectedCounts[chip.resource] ?? 0,
                        canAdd: selectedCount < requiredCount && (selectedCounts[chip.resource] ?? 0) < chip.count,
                        onAdd: { onAdd?(chip.resource) }, onRemove: { onRemove?(chip.resource) })
                }
            }

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(selectedCount == requiredCount ? "Ready to discard" : "Choose exactly \(requiredCount) cards")
                        .font(.footnote.weight(.semibold))
                    Text("\(selectedCount) / \(requiredCount) selected")
                        .font(.caption).monospacedDigit()
                        .foregroundStyle(GamePhysicalTurnPalette.selectedKeyline)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityIdentifier("uls.discard.progress")
                .accessibilityLabel("Discard selection")
                .accessibilityValue("\(selectedCount) of \(requiredCount) selected")
                Spacer(minLength: 0)
                Button("Confirm", action: onSubmit)
                    .buttonStyle(GameTabletopActionButtonStyle(emphasis: .primary, solidBackground: true))
                    .frame(width: 110, height: 44)
                    .disabled(selectedCount != requiredCount)
                    .opacity(selectedCount == requiredCount ? 1 : 0.46)
                    .accessibilityIdentifier("uls.discard.submit")
                    .accessibilityHint(selectedCount == requiredCount ? "Submits this discard" : "Select exactly \(requiredCount) cards first")
            }
            .frame(height: 44)
        }
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .frame(maxWidth: 316, maxHeight: .infinity)
        .frame(maxWidth: .infinity)
    }
}
#endif
