import SwiftUI

/// User-approved brand lettering exception; ordinary interface text remains SF Pro.
struct LobbyBrandTitle: View {
    var body: some View {
        Text("Unlucky\nSevens")
            .font(.system(size: 30, weight: .bold, design: .serif))
            .tracking(-0.6)
            .lineSpacing(-5)
            .multilineTextAlignment(.center)
            .foregroundStyle(GameTheme.surface)
            .frame(width: 220, height: 100)
            .accessibilityLabel("Unlucky Sevens")
            .accessibilityIdentifier("uls.lobby.inviteTitle")
    }
}
