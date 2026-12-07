import SwiftUI

/// Shared, restrained actions for local development-card board drafts.
struct GameDevCardActionButtonStyle: ButtonStyle {
    var isPrimary = false
    var isQuiet = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .foregroundStyle(isPrimary ? GamePhysicalTurnPalette.cardCountInk : GamePhysicalTurnPalette.primaryText)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background {
                if isPrimary {
                    RoundedRectangle(cornerRadius: 10).fill(GamePhysicalTurnPalette.selectedKeyline)
                } else if !isQuiet {
                    RoundedRectangle(cornerRadius: 10).fill(GamePhysicalTurnPalette.primaryText.opacity(0.08))
                }
            }
            .overlay {
                if !isPrimary && !isQuiet {
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(GamePhysicalTurnPalette.primaryText.opacity(0.35))
                }
            }
            .contentShape(Rectangle())
            .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.4)
    }
}
