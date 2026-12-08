import SwiftUI

/// First-open teaching choice. Persistence belongs to the presenting flow.
struct GameTutorialOptInView: View {
    let onShowTips: () -> Void
    let onDecline: () -> Void

    var body: some View {
        ViewThatFits(in: .vertical) {
            content.fixedSize(horizontal: false, vertical: true)
            ScrollView { content }
                .scrollBounceBehavior(.basedOnSize)
        }
        .padding(24)
        .frame(maxWidth: 350)
        .foregroundStyle(GameTheme.felt)
        .background(GameTheme.surface, in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityIdentifier("uls.tipsOptIn.surface")
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Want tips as you play?")
                .font(.title2.bold())
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("uls.tipsOptIn.title")
            Text("Learn unfamiliar rules and pick up a little strategy when it’s useful.")
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "info.circle")
                    .font(.title3)
                    .accessibilityHidden(true)
                Text("Tap the info button beside an instruction for rules and advice, even with tips off.")
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("uls.tipsOptIn.info")
            }
            VStack(spacing: 8) {
                Button("Show tips", action: onShowTips)
                    .buttonStyle(GameTabletopActionButtonStyle(emphasis: .primary, solidBackground: true))
                    .accessibilityIdentifier("uls.tipsOptIn.accept")
                Button("No thanks", action: onDecline)
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
                    .accessibilityIdentifier("uls.tipsOptIn.decline")
                Text("Change this in Settings.")
                    .font(.footnote)
                    .frame(maxWidth: .infinity)
            }
        }
        .buttonStyle(.plain)
    }
}
