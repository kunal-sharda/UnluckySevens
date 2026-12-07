import SwiftUI

struct GameEndNewGameButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("New game")
                .font(.subheadline)
                .bold()
                .fixedSize(horizontal: true, vertical: false)
        }
            .buttonStyle(GameEndNewGameButtonStyle())
            .accessibilityIdentifier("uls.endScreen.newGame")
    }
}
