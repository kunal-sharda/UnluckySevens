import SwiftUI

/// First-open teaching choice. Persistence belongs to the presenting flow.
struct GameTutorialOptInView: View {
    let onShowTips: () -> Void
    let onDecline: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var showsExample = false
    @State private var wearsGlasses = false

    private var beginnerPreview: Bool {
        #if DEBUG
        UserDefaults.standard.bool(forKey: "uls.debug.beginnerPreview")
        #else
        false
        #endif
    }

    var body: some View {
        ViewThatFits(in: .vertical) {
            composition.fixedSize(horizontal: false, vertical: true)
            ScrollView { composition }
                .scrollBounceBehavior(.basedOnSize)
        }
        .frame(maxWidth: 350)
        .foregroundStyle(GameTheme.felt)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityIdentifier("uls.tipsOptIn.surface")
    }

    private var composition: some View {
        VStack(spacing: -7) {
            GameTutorialOptInMascot(wearsGlasses: wearsGlasses)
                .frame(width: 64, height: 96)
                .zIndex(1)
            content
                .padding(22)
                .background(GameTheme.surface, in: RoundedRectangle(cornerRadius: 16))
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(beginnerPreview ? "New to the game?" : "Want tips as you play?")
                    .font(.title2.bold())
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("uls.tipsOptIn.title")
                Button {
                    showsExample.toggle()
                    wearsGlasses = true
                } label: {
                    Text(Image(systemName: "info.circle"))
                        .font(.title3)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(showsExample ? "Hide example tip" : "Show example tip")
                .accessibilityValue(showsExample ? "Expanded" : "Collapsed")
                .accessibilityIdentifier("uls.tipsOptIn.exampleToggle")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if showsExample {
                Text(beginnerPreview ? "More dots under a number mean it’s more likely to roll." : "This is an example tip, but why did you click this?")
                    .font(.subheadline.weight(.medium))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("uls.tipsOptIn.example")
            }
            Text(beginnerPreview ? "Beginner Mode shows short, illustrated tips the first time you try something new." : "Learn unfamiliar rules and pick up a little strategy when it’s useful.")
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)
            Text(beginnerPreview ? "Tap ⓘ beside an instruction for help, even with tips off." : "Even when tips are off, you can press the info button next to the instruction heading in the game to see rules and advice.")
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("uls.tipsOptIn.info")
            VStack(spacing: 10) {
                let layout = beginnerPreview || dynamicTypeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(spacing: 10))
                    : AnyLayout(HStackLayout(spacing: 10))
                layout {
                    choice(beginnerPreview ? "Teach me as I play" : "Show tips", primary: true, identifier: "accept", action: onShowTips)
                    choice(beginnerPreview ? "I know how to play" : "No thanks", primary: false, identifier: "decline", action: onDecline)
                }
                Text("Change anytime in Settings")
                    .font(.caption)
                    .foregroundStyle(GameTheme.felt.opacity(0.75))
                    .frame(maxWidth: .infinity)
            }
            .padding(.top, 2)
        }
        .buttonStyle(.plain)
    }

    private func choice(_ title: String, primary: Bool, identifier: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .foregroundStyle(primary ? GameTheme.surface : GameTheme.felt)
                .background(primary ? GameTheme.felt : Color.clear, in: RoundedRectangle(cornerRadius: 8))
                .overlay {
                    if !primary {
                        RoundedRectangle(cornerRadius: 8).stroke(GameTheme.felt.opacity(0.3), lineWidth: 1)
                    }
                }
                .contentShape(Rectangle())
        }
        .accessibilityIdentifier("uls.tipsOptIn.\(identifier)")
    }
}
