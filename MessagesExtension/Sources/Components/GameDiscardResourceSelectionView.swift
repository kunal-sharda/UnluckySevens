import SwiftUI

struct GameDiscardResourceSelectionView: View {
    let chip: GameHandChip
    let selected: Int
    let canAdd: Bool
    let onAdd: () -> Void
    let onRemove: () -> Void

    private var resourceID: String { chip.shortLabel.lowercased() }

    var body: some View {
        VStack(spacing: 0) {
            Button(action: onAdd) {
                GameTabletopPortraitCardView(face: .resource(chip.resource),
                    size: CGSize(width: 38, height: GameDiscardLayout.cardHeight), isFaded: chip.count == 0, stackDepth: 1)
                    .overlay {
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(selected > 0 ? GamePhysicalTurnPalette.selectedKeyline : .clear, lineWidth: 2.5)
                    }
                    .overlay(alignment: .topTrailing) {
                        if selected > 0 {
                            Text("\(selected)")
                                .font(.caption.weight(.bold)).monospacedDigit()
                                .foregroundStyle(GamePhysicalTurnPalette.cardCountInk)
                                .frame(width: 22, height: 22)
                                .background(GamePhysicalTurnPalette.selectedKeyline, in: Circle())
                                .offset(x: 5, y: 0)
                        }
                    }
                    .overlay(alignment: .bottomLeading) {
                        Text("\(chip.count)")
                            .font(.caption.weight(.bold)).monospacedDigit()
                            .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                            .frame(width: 20, height: 20)
                            .background(GameTheme.felt, in: Circle())
                            .offset(x: -4, y: 4)
                    }
                    .frame(width: 48, height: GameDiscardLayout.cardHeight)
                    .contentShape(Rectangle())
            }
            .buttonStyle(GameDiscardCardButtonStyle(isSelected: selected > 0))
            .disabled(!canAdd)
            .accessibilityLabel(chip.shortLabel)
            .accessibilityValue("\(chip.count) in hand, \(selected) selected")
            .accessibilityHint(canAdd ? "Adds one to the discard" : "No more can be selected")
            .accessibilityIdentifier("uls.discard.hand.\(resourceID)")

            if selected > 0 {
                Button(action: onRemove) {
                    Image(systemName: "minus")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                        .frame(width: 28, height: 28)
                        .background(GamePhysicalTurnPalette.nameTileFill, in: Circle())
                        .frame(width: 44, height: GameDiscardLayout.controlHeight)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Remove \(chip.shortLabel) from discard")
                .accessibilityValue("\(selected) selected")
                .accessibilityHint("Returns one card to your hand")
                .accessibilityIdentifier("uls.discard.selection.\(resourceID)")
            } else {
                Color.clear.frame(width: 44, height: GameDiscardLayout.controlHeight).accessibilityHidden(true)
            }
        }
        .frame(width: 48, height: GameDiscardLayout.selectionHeight, alignment: .top)
    }
}
