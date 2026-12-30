import SwiftUI

struct GamePhysicalDicePairView: View {
    var body: some View {
        HStack(spacing: 10) {
            GamePhysicalDieView(value: 3, size: 42)
                .rotationEffect(.degrees(-7))
                .offset(y: 2)
            GamePhysicalDieView(value: 5, size: 42)
                .rotationEffect(.degrees(8))
                .offset(y: -1)
        }
        .frame(width: 108, height: 66)
        .accessibilityHidden(true)
    }
}
