import SwiftUI
import ULS_CoreGame

struct GamePhysicalDevResourceSpreadView: View {
    let bank: GameBankTrayModel
    let draft: GameDevCardDraft?
    let canConfirm: Bool
    let onSelectResource: (ResourceV1) -> Void
    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            HStack(spacing: 16) {
                ForEach(bank.chips) { chip in
                    resourceButton(chip)
                }
            }
            HStack(spacing: 12) {
                Button("Cancel", action: onCancel)
                    .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(GamePhysicalTurnPalette.primaryText.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(GamePhysicalTurnPalette.primaryText.opacity(0.35)))
                    .accessibilityIdentifier("uls.physicalProps.devResourceCancel")
                Button("Play", action: onConfirm)
                    .foregroundStyle(GamePhysicalTurnPalette.cardCountInk)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(GamePhysicalTurnPalette.selectedKeyline, in: RoundedRectangle(cornerRadius: 10))
                    .disabled(!canConfirm)
                    .opacity(canConfirm ? 1 : 0.4)
                    .accessibilityIdentifier("uls.physicalProps.devResourceConfirm")
            }
            .font(.body.weight(.semibold))
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: 360, maxHeight: .infinity, alignment: .bottom)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.physicalProps.devResourceSpread")
        .accessibilityLabel("Development card resource choices")
    }

    private func selectedCount(for resource: ResourceV1) -> Int {
        switch draft {
        case let .monopoly(selected): return selected == resource ? 1 : 0
        case let .yearOfPlenty(first, second): return [first, second].filter { $0 == resource }.count
        default: return 0
        }
    }

    private func resourceButton(_ chip: GameBankChip) -> some View {
        let selectedCount = selectedCount(for: chip.resource)
        return Button {
            onSelectResource(chip.resource)
        } label: {
            GameTabletopPortraitCardView(
                face: .resource(chip.resource),
                size: CGSize(width: 44, height: 56),
                stackDepth: 1
            )
            .overlay {
                if chip.isSelected {
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(GamePhysicalTurnPalette.selectedKeyline, lineWidth: 2)
                }
            }
            .overlay(alignment: .topTrailing) {
                if selectedCount == 2 {
                    Text("×2")
                        .font(.caption2.bold())
                        .foregroundStyle(GamePhysicalTurnPalette.cardCountInk)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 3)
                        .background(GamePhysicalTurnPalette.selectedKeyline, in: Capsule())
                        .offset(x: 6, y: -6)
                }
            }
            .frame(width: 44, height: 60)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!chip.isEnabled)
        .opacity(chip.isEnabled ? 1 : 0.35)
        .accessibilityLabel(chip.resource.shortLabel + ", resource choice")
        .accessibilityValue(selectedCount > 0 ? "\(selectedCount) selected" : "Not selected")
        .accessibilityAddTraits(chip.isSelected ? .isSelected : [])
    }
}
