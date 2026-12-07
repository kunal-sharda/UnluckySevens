import SwiftUI

/// Local draft actions; progress stays in the table header.
struct GameRoadBuildingControls: View {
    let draft: GameRoadBuildingDraft
    let onUndo: () -> Void
    let onCancel: () -> Void
    let onConfirm: () -> Void
    var accessibilityPrefix = "uls.roads"
    var isSending = false
    var confirmationHint = "Confirm and send both pending roads together."

    var body: some View {
        GameDevCardFooterPanel {
        VStack(spacing: 12) {
            if let guidance = draft.guidance {
                Text(guidance)
                    .font(.subheadline)
                    .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 12) {
                Button("Cancel", action: onCancel)
                    .buttonStyle(GameDevCardActionButtonStyle())
                    .accessibilityIdentifier("\(accessibilityPrefix).cancel")
                    .accessibilityHint("Discard both pending roads without playing the card.")
                Button("Undo", action: onUndo)
                    .buttonStyle(GameDevCardActionButtonStyle(isQuiet: true))
                    .disabled(draft.pendingEdgeIDs.isEmpty)
                    .accessibilityIdentifier("\(accessibilityPrefix).undo")
                    .accessibilityHint("Remove the most recently selected road.")
                Button("Play", action: onConfirm)
                    .buttonStyle(GameDevCardActionButtonStyle(isPrimary: true))
                    .disabled(!draft.isReady)
                    .accessibilityIdentifier("\(accessibilityPrefix).confirm")
                    .accessibilityHint(confirmationHint)
            }
        }
        }
        .disabled(isSending)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(accessibilityPrefix).controls")
        .accessibilityValue(draft.guidance ?? draft.progress)
        .accessibilityHint(draft.isReady
            ? "Road Building. Both numbered roads are pending. Tap a highlighted edge to change Road 2."
            : "Road Building places two roads together. Select a highlighted edge.")
    }
}
