import SwiftUI

/// The shared shallow felt surface for development-card board actions.
struct GameDevCardFooterPanel<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(12)
            .frame(maxWidth: 350)
            .background {
                RoundedRectangle(cornerRadius: 12)
                    .fill(GameTheme.felt)
                    .overlay {
                        RoundedRectangle(cornerRadius: 12).fill(.black.opacity(0.18))
                    }
            }
    }
}
