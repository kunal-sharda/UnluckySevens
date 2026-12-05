import SwiftUI

/// Keeps focused trade content above the ordinary hand position.
struct GameTradePanelViewport<Content: View>: View {
    let topInset: CGFloat
    let bottomInset: CGFloat
    private let content: Content

    init(topInset: CGFloat, bottomInset: CGFloat, @ViewBuilder content: () -> Content) {
        self.topInset = topInset
        self.bottomInset = bottomInset
        self.content = content()
    }

    var body: some View {
        GeometryReader { geometry in
            let availableHeight = max(geometry.size.height - topInset - bottomInset, 0)
            ScrollView {
                content
                    .padding(.vertical, 4)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: availableHeight)
            }
            .frame(height: availableHeight)
            .padding(.top, topInset)
        }
    }
}
