import SwiftUI

/// Keep the accepted card legible while repeat selection is disabled.
struct GameStealCardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { configuration.label }
}
