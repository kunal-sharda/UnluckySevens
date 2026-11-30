import SwiftUI

struct AppSettingsView: View {
    private enum Destination: Hashable {
        case tutorialTips
        case rules
        case reliability
        case help
        case gameUpdateHelp
    }

    @State private var path: [Destination] = []
    @State private var showsStrategy = false
    @Bindable var preferences: AppPreferences
    let summary: GameSettingsSummary
    let onDismiss: () -> Void
    var loadReliabilityReport: () -> Data? = { nil }
    var clearReliabilityReports: () -> Bool = { false }
    var canResendUpdate: Bool = false
    var onResendUpdate: () -> Void = {}
    var reliabilityStorageUnavailable: () -> Bool = { false }
    var showsTutorialPopupPreviewSetting = false
    #if DEBUG
    @AppStorage("uls.preview.tutorialPopupsEnabled") private var previewTutorialPopupsEnabled = true
    #endif

    private var paperPreview: Bool { UtilityReferencePreviewStyle.isEnabled }
    private var foreground: Color { paperPreview ? UtilityReferencePreviewStyle.ink : GameTheme.surface }
    private var secondaryForeground: Color { paperPreview ? UtilityReferencePreviewStyle.secondaryInk : GameTheme.surface.opacity(0.72) }
    private var sheetFill: Color { paperPreview ? UtilityReferencePreviewStyle.paper : GameTheme.feltRaised }

    var body: some View {
        ZStack {
            Color.black.opacity(0.30)
                .ignoresSafeArea()

            NavigationStack(path: $path) {
                VStack(spacing: 0) {
                    titleBar

                    if paperPreview {
                        previewSettingsContent
                    } else {
                        ScrollView(.vertical, showsIndicators: true) {
                            VStack(alignment: .leading, spacing: 0) {
                                skipAnimationsRow
                                divider
                                Toggle("Tutorial pop-ups", isOn: $preferences.tutorialPopupsEnabled)
                                    .font(paperPreview ? GameTheme.bodyFont : GameTheme.headingFont)
                                    .foregroundStyle(foreground)
                                    .padding(.vertical, paperPreview ? 10 : 18)
                                    .accessibilityIdentifier("uls.settings.tutorialPopups")
                                NavigationLink("Choose which tips appear", value: Destination.tutorialTips)
                                    .font(paperPreview ? GameTheme.bodyFont : GameTheme.headingFont)
                                    .foregroundStyle(foreground)
                                    .frame(minHeight: 44)
                                    .accessibilityIdentifier("uls.settings.chooseTutorialTips")
                                #if DEBUG
                                if showsTutorialPopupPreviewSetting {
                                    divider
                                    Toggle("Tutorial pop-ups", isOn: $previewTutorialPopupsEnabled)
                                        .font(paperPreview ? GameTheme.bodyFont : GameTheme.headingFont)
                                        .foregroundStyle(foreground)
                                        .padding(.vertical, paperPreview ? 10 : 18)
                                        .accessibilityIdentifier("uls.settings.previewTutorialPopups")
                                }
                                #endif
                                divider
                                currentGameSection
                                if canResendUpdate {
                                    divider
                                    Button("Resend Game Update", systemImage: "arrow.clockwise", action: onResendUpdate)
                                        .font(paperPreview ? GameTheme.bodyFont : GameTheme.headingFont)
                                        .foregroundStyle(foreground)
                                        .frame(minHeight: 60)
                                        .accessibilityIdentifier("uls.settings.resendUpdate")
                                }
                                divider
                                rulesRow
                                divider
                                NavigationLink(value: Destination.reliability) {
                                    Label("Reliability Report", systemImage: "doc.text.magnifyingglass")
                                        .font(paperPreview ? GameTheme.bodyFont : GameTheme.headingFont)
                                        .foregroundStyle(foreground)
                                        .frame(minHeight: 60)
                                }
                                .accessibilityIdentifier("uls.settings.reliability")
                                divider
                                privacyPolicyRow
                            }
                            .padding(16)
                        }
                    }
                }
                .background(sheetFill)
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: Destination.self) { destination in
                    switch destination {
                    case .tutorialTips:
                        TutorialTipsSettingsView(preferences: preferences)
                    case .reliability:
                        ReliabilityReportView(
                            load: loadReliabilityReport,
                            clear: clearReliabilityReports,
                            storageUnavailable: reliabilityStorageUnavailable
                        )
                    case .rules:
                        GameRulesReferenceView {
                            if !paperPreview { showsStrategy = true }
                        }
                    case .help:
                        UtilityHelpPreviewView(
                            page: .help,
                            canResendUpdate: canResendUpdate,
                            onResendUpdate: onResendUpdate,
                            onGameUpdate: { path.append(.gameUpdateHelp) },
                            onReliability: { path.append(.reliability) }
                        )
                    case .gameUpdateHelp:
                        UtilityHelpPreviewView(
                            page: .gameUpdate,
                            canResendUpdate: canResendUpdate,
                            onResendUpdate: onResendUpdate,
                            onGameUpdate: {},
                            onReliability: {}
                        )
                    }
                }
            }
            .frame(maxWidth: 420, maxHeight: paperPreview ? previewSheetHeight : 440)
            .background(sheetFill)
            .clipShape(RoundedRectangle(cornerRadius: GameTheme.mediumRadius))
            .overlay {
                RoundedRectangle(cornerRadius: GameTheme.mediumRadius)
                    .stroke(paperPreview ? .clear : GameTheme.surface.opacity(0.16), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.28), radius: 10, y: 6)
            .padding(paperPreview ? 16 : 24)
            .opacity(paperPreview && showsStrategy ? 0 : 1)
            .allowsHitTesting(!showsStrategy)
            .accessibilityHidden(showsStrategy)

            if showsStrategy && !paperPreview {
                GameTutorialStrategyCardView(showsBackdrop: !paperPreview, onDismiss: dismissStrategy)
                    .zIndex(1)
            }
        }
        .tint(paperPreview ? UtilityReferencePreviewStyle.accent : GameTheme.accent)
        .accessibilityIdentifier("uls.settings.surface")
    }

    private var previewSheetHeight: CGFloat {
        switch path.last {
        case nil: 544
        case .help: 232
        case .gameUpdateHelp: canResendUpdate ? 232 : 272
        case .rules, .tutorialTips, .reliability: 620
        }
    }

    private var previewSettingsContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                skipAnimationsRow
                Toggle("Tutorial pop-ups", isOn: $preferences.tutorialPopupsEnabled)
                    .font(GameTheme.bodyFont)
                    .foregroundStyle(foreground)
                    .frame(minHeight: 50)
                    .accessibilityIdentifier("uls.settings.tutorialPopups")
                NavigationLink(value: Destination.tutorialTips) {
                    HStack {
                        Text("Choose which tips appear")
                        Spacer(minLength: 8)
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                    }
                    .font(GameTheme.metaFont)
                    .foregroundStyle(secondaryForeground)
                    .frame(minHeight: 44)
                    .padding(.leading, 18)
                    .contentShape(Rectangle())
                }
                .accessibilityIdentifier("uls.settings.chooseTutorialTips")
                divider.padding(.vertical, 14)
                Text("Current game")
                    .font(GameTheme.metaFont)
                    .foregroundStyle(secondaryForeground)
                HStack(alignment: .top, spacing: 12) {
                    previewFact("Rules", value: summary.rules)
                    previewFact("Board", value: summary.board)
                    previewFact("Victory", value: summary.victory)
                }
                .padding(.top, 12)
                .padding(.bottom, 6)
                divider.padding(.vertical, 14)
                rulesRow
                divider.padding(.vertical, 12)
                NavigationLink(value: Destination.help) {
                    previewLinkLabel("Help", symbol: "questionmark.circle")
                }
                .accessibilityIdentifier("uls.settings.help")
                privacyPolicyRow
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
        .buttonStyle(.plain)
    }

    private func previewLinkLabel(_ title: String, symbol: String, accessory: String? = "chevron.right") -> some View {
        HStack(spacing: 10) {
            Label(title, systemImage: symbol)
            Spacer(minLength: 8)
            if let accessory {
                Image(systemName: accessory)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(secondaryForeground)
            }
        }
        .font(GameTheme.bodyFont)
        .foregroundStyle(foreground)
        .frame(minHeight: 48)
        .contentShape(Rectangle())
    }

    private func previewFact(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(GameTheme.metaFont).foregroundStyle(secondaryForeground)
            Text(value).font(GameTheme.metaFont.bold()).foregroundStyle(foreground)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func dismissStrategy() {
        showsStrategy = false
    }

    private var titleBar: some View {
        HStack(spacing: GameTheme.inlineSpacing) {
            Text("Settings")
                .font(GameTheme.titleFont)
                .foregroundStyle(foreground)

            Spacer()

            Button("Done", action: onDismiss)
                .font(GameTheme.bodyFont.bold())
                .foregroundStyle(paperPreview ? UtilityReferencePreviewStyle.accent : GameTheme.accent)
                .frame(minWidth: 44, minHeight: 44)
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 52)
        .background(paperPreview ? UtilityReferencePreviewStyle.paper : GameTheme.felt)
    }

    private var skipAnimationsRow: some View {
        Toggle(isOn: $preferences.skipsAnimations) {
            Text("Skip animations")
                .font(paperPreview ? GameTheme.bodyFont : GameTheme.headingFont)
                .foregroundStyle(foreground)
        }
        .tint(paperPreview ? UtilityReferencePreviewStyle.accent : GameTheme.accent)
        .padding(.vertical, paperPreview ? 10 : 18)
        .frame(minHeight: 60)
        .accessibilityIdentifier("uls.settings.skipAnimations")
    }

    private var currentGameSection: some View {
        settingsSection(title: "Current game") {
            VStack(spacing: 0) {
                factRow("Rules", value: summary.rules)
                divider
                factRow("Board", value: summary.board)
                divider
                factRow("Victory", value: summary.victory)
            }
        }
    }

    private var rulesRow: some View {
        NavigationLink(value: Destination.rules) {
            if paperPreview {
                previewLinkLabel("Rules", symbol: "book.closed")
            } else {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Rules")
                            .font(paperPreview ? GameTheme.bodyFont : GameTheme.headingFont)
                            .foregroundStyle(foreground)
                        if !paperPreview {
                            Text("Setup, turns, trading, and winning")
                                .font(GameTheme.metaFont)
                                .foregroundStyle(secondaryForeground)
                        }
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(paperPreview ? UtilityReferencePreviewStyle.secondaryInk : GameTheme.surface.opacity(0.58))
                }
                .frame(minHeight: paperPreview ? 48 : 60)
                .padding(.vertical, paperPreview ? 0 : 10)
                .contentShape(Rectangle())
            }
        }
        .accessibilityIdentifier("uls.settings.showRules")
    }

    private var privacyPolicyRow: some View {
        Link(destination: AppWebLinks.privacyPolicyURL) {
            if paperPreview {
                previewLinkLabel("Privacy Policy", symbol: "hand.raised", accessory: "arrow.up.right")
            } else {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Privacy Policy")
                            .font(paperPreview ? GameTheme.bodyFont : GameTheme.headingFont)
                            .foregroundStyle(foreground)
                        if !paperPreview {
                            Text("How Unlucky Sevens handles your data")
                                .font(GameTheme.metaFont)
                                .foregroundStyle(secondaryForeground)
                        }
                    }
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(paperPreview ? UtilityReferencePreviewStyle.secondaryInk : GameTheme.surface.opacity(0.58))
                }
                .frame(minHeight: paperPreview ? 48 : 60)
                .padding(.vertical, paperPreview ? 0 : 10)
                .contentShape(Rectangle())
            }
        }
        .accessibilityHint("Opens in your browser")
        .accessibilityIdentifier("uls.settings.privacyPolicy")
    }

    private func settingsSection<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(GameTheme.metaFont.bold())
                .foregroundStyle(GameTheme.surface.opacity(0.68))
            content()
        }
        .padding(.vertical, 10)
    }

    private func factRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(GameTheme.surface.opacity(0.84))
            Spacer()
            Text(value)
                .font(GameTheme.bodyFont.bold())
                .foregroundStyle(foreground)
        }
        .font(GameTheme.bodyFont)
        .frame(minHeight: 40)
    }

    private var divider: some View {
        Rectangle()
            .fill(paperPreview ? UtilityReferencePreviewStyle.divider : GameTheme.surface.opacity(0.14))
            .frame(height: 1)
    }
}
