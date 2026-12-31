import SwiftUI

struct AppSettingsView: View {
    private enum Destination: Hashable {
        case tutorialTips
        case rules
        case reliability
        case help
        case gameUpdateHelp
    }

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var rowsHeight: CGFloat = 0
    @State private var titleHeight: CGFloat = 52
    @State private var path: [Destination] = []
    @Bindable var preferences: AppPreferences
    let summary: GameSettingsSummary
    let onDismiss: () -> Void
    var loadReliabilityReport: () -> Data? = { nil }
    var clearReliabilityReports: () -> Bool = { false }
    var canResendUpdate: Bool = false
    var onResendUpdate: () -> Void = {}
    var reliabilityStorageUnavailable: () -> Bool = { false }
    var onGameInformation: (() -> Void)? = nil
    var showsTutorialPopupPreviewSetting = false
    var panelCenterOffset: CGSize = .zero
    private let rowInset: CGFloat = 20
    #if DEBUG
    @AppStorage("uls.preview.tutorialPopupsEnabled") private var previewTutorialPopupsEnabled = true
    #endif

    private var foreground: Color { UtilityStyle.ink }
    private var secondaryForeground: Color { UtilityStyle.secondaryInk }
    private var sheetFill: Color { UtilityStyle.paper }

    var body: some View {
        ZStack {
            Color.black.opacity(0.30)
                .ignoresSafeArea()

            NavigationStack(path: $path) {
                VStack(spacing: 0) {
                    titleBar
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { titleHeight = $0 }

                    settingsContent
                }
                .background(sheetFill)
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: Destination.self) { destination in
                    switch destination {
                    case .tutorialTips:
                        TutorialTipsSettingsView(preferences: preferences)
                            .tint(GameTheme.accent)
                    case .reliability:
                        ReliabilityReportView(
                            load: loadReliabilityReport,
                            clear: clearReliabilityReports,
                            storageUnavailable: reliabilityStorageUnavailable
                        )
                        .tint(GameTheme.accent)
                    case .rules:
                        GameRulesReferenceView(is5896: summary.is5896)
                    case .help:
                        UtilityHelpView(
                            page: .help,
                            canResendUpdate: canResendUpdate,
                            onResendUpdate: onResendUpdate,
                            onGameUpdate: { path.append(.gameUpdateHelp) },
                            onReliability: { path.append(.reliability) }
                        )
                    case .gameUpdateHelp:
                        UtilityHelpView(
                            page: .gameUpdate,
                            canResendUpdate: canResendUpdate,
                            onResendUpdate: onResendUpdate,
                            onGameUpdate: {},
                            onReliability: {}
                        )
                    }
                }
            }
            .frame(maxWidth: 420, maxHeight: sheetHeight)
            .background(sheetFill)
            .clipShape(RoundedRectangle(cornerRadius: GameTheme.mediumRadius))
            .shadow(color: .black.opacity(0.28), radius: 10, y: 6)
            .padding(16)
            // Move only the panel. Keep the dimming layer and the table stationary.
            .offset(x: min(16, max(-16, panelCenterOffset.width)),
                    y: min(16, max(-16, panelCenterOffset.height)))
        }
        .tint(UtilityStyle.accent)
        .accessibilityIdentifier("uls.settings.surface")
    }

    private var sheetHeight: CGFloat {
        if dynamicTypeSize.isAccessibilitySize { return 620 }
        return switch path.last {
        case nil: rowsHeight > 0 ? ceil(titleHeight + rowsHeight) : 642
        case .help: 488
        case .gameUpdateHelp: canResendUpdate ? 196 : 236
        case .rules, .tutorialTips, .reliability: 620
        }
    }

    private var settingsContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                skipAnimationsRow
                Toggle("Color Blind Mode", isOn: $preferences.colorBlindMode)
                    .font(GameTheme.bodyFont)
                    .foregroundStyle(foreground)
                    .frame(minHeight: 50)
                    .accessibilityHint("Adds matching symbols to players and their roads, settlements and cities on this device.")
                    .accessibilityIdentifier("uls.settings.colorBlindMode")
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
                #if DEBUG
                if showsTutorialPopupPreviewSetting {
                    Toggle("Tutorial pop-ups", isOn: $previewTutorialPopupsEnabled)
                        .font(GameTheme.bodyFont)
                        .foregroundStyle(foreground)
                        .frame(minHeight: 50)
                        .accessibilityIdentifier("uls.settings.previewTutorialPopups")
                }
                #endif
                divider.padding(.vertical, 14)
                Text("Current game")
                    .font(GameTheme.metaFont)
                    .foregroundStyle(secondaryForeground)
                currentGameFacts
                .padding(.top, 12)
                .padding(.bottom, 6)
                if let onGameInformation {
                    Button(action: onGameInformation) {
                        linkLabel("Game Information", symbol: "info.circle")
                    }
                    .accessibilityIdentifier("uls.settings.gameInformation")
                }
                divider.padding(.vertical, 14)
                rulesRow
                divider.padding(.vertical, 12)
                NavigationLink(value: Destination.help) {
                    linkLabel("Help", symbol: "questionmark.circle")
                }
                .accessibilityIdentifier("uls.settings.help")
                privacyPolicyRow
            }
            .padding(.horizontal, rowInset)
            .padding(.bottom, 6)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { rowsHeight = $0 }
        }
        .buttonStyle(.plain)
    }

    private func linkLabel(_ title: String, symbol: String, accessory: String? = "chevron.right") -> some View {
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

    private var currentGameFacts: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        return layout {
            gameFact("Rules", value: summary.rules)
            gameFact("Board", value: summary.board)
            gameFact("Victory", value: summary.victory)
        }
    }

    private func gameFact(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(GameTheme.metaFont).foregroundStyle(secondaryForeground)
            Text(value).font(GameTheme.metaFont.bold()).foregroundStyle(foreground)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var titleBar: some View {
        HStack(spacing: GameTheme.inlineSpacing) {
            Text("Settings")
                .font(GameTheme.titleFont)
                .foregroundStyle(foreground)

            Spacer()

            Button("Done", action: onDismiss)
                .font(GameTheme.bodyFont.bold())
                .foregroundStyle(UtilityStyle.accent)
                .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
        }
        .padding(.horizontal, rowInset)
        .frame(minHeight: 52)
        .background(UtilityStyle.paper)
    }

    private var skipAnimationsRow: some View {
        Toggle(isOn: $preferences.skipsAnimations) {
            Text("Skip animations")
                .font(GameTheme.bodyFont)
                .foregroundStyle(foreground)
        }
        .tint(UtilityStyle.accent)
        .padding(.vertical, 10)
        .frame(minHeight: 60)
        .accessibilityIdentifier("uls.settings.skipAnimations")
    }

    private var rulesRow: some View {
        NavigationLink(value: Destination.rules) {
            linkLabel("Rules", symbol: "book.closed")
        }
        .accessibilityIdentifier("uls.settings.showRules")
    }

    private var privacyPolicyRow: some View {
        Link(destination: AppWebLinks.privacyPolicyURL) {
            linkLabel("Privacy Policy", symbol: "hand.raised", accessory: "arrow.up.right")
        }
        .accessibilityHint("Opens in your browser")
        .accessibilityIdentifier("uls.settings.privacyPolicy")
    }

    private var divider: some View {
        Rectangle()
            .fill(UtilityStyle.divider)
            .frame(height: 1)
    }
}
