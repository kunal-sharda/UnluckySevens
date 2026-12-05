#if DEBUG
import SwiftUI

struct GameDiscardCardButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    let isSelected: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.8 : (isEnabled || isSelected ? 1 : 0.45))
    }
}
#endif
