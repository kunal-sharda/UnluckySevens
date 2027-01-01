import SwiftUI

struct GameTradePendingBannerView: View {
    let text: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text("Pending trade")
                    Spacer(minLength: 0)
                    Text("Review")
                }
                .font(.caption2.weight(.semibold))
                .foregroundStyle(GamePhysicalTurnPalette.selectedKeyline)
                .lineLimit(1)

                Text(text)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                    .multilineTextAlignment(.leading)
            }
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .padding(.horizontal, GameTheme.compactPadding)
            .padding(.vertical, 5)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: GameTheme.mediumRadius)
                    .fill(GameTheme.feltRaised.opacity(0.98))
            )
            .clipShape(RoundedRectangle(cornerRadius: GameTheme.mediumRadius))
            .overlay(
                RoundedRectangle(cornerRadius: GameTheme.mediumRadius)
                    .stroke(
                        GamePhysicalTurnPalette.selectedKeyline.opacity(0.78),
                        lineWidth: 1.5
                    )
            )
            .shadow(color: GameTheme.trayShadow, radius: 7, x: 0, y: 3)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(text)
        .accessibilityHint("Opens the pending trade")
        .accessibilityIdentifier("uls.trade.pendingBanner")
    }
}
