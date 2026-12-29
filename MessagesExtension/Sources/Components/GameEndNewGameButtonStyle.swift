import SwiftUI

struct GameEndNewGameButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(GamePhysicalTurnPalette.nameTileInk)
            .frame(minHeight: 44)
            .padding(.horizontal, 12)
            .background {
                RoundedRectangle(cornerRadius: 7)
                    .fill(GamePhysicalTurnPalette.detailInk.opacity(configuration.isPressed ? 0.16 : 0.06))
                    .overlay {
                        RoundedRectangle(cornerRadius: 7)
                            .stroke(GamePhysicalTurnPalette.detailInk.opacity(0.35), lineWidth: 1)
                    }
            }
    }
}
