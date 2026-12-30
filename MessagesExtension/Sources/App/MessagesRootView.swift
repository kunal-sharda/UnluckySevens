import SwiftUI

struct MessagesRootView: View {
    @ObservedObject var viewModel: LobbyDriverViewModel
    @ObservedObject var hostLayoutStore: MessagesHostLayoutStore
    let onSettingsTap: () -> Void
    let onRequestExpanded: () -> Void
    @State private var gameInfoRequest = 0
    @State private var utilityRoute: AppUtilitySheetRoute?
    @State private var appPreferences: AppPreferences

    init(
        viewModel: LobbyDriverViewModel,
        hostLayoutStore: MessagesHostLayoutStore,
        onSettingsTap: @escaping () -> Void = {},
        onRequestExpanded: @escaping () -> Void = {}
    ) {
        self.viewModel = viewModel
        self.hostLayoutStore = hostLayoutStore
        self.onSettingsTap = onSettingsTap
        self.onRequestExpanded = onRequestExpanded
        _utilityRoute = State(initialValue: nil)
        _appPreferences = State(initialValue: AppPreferences())
    }

    private var showsTutorialPopupPreviewSetting: Bool {
        #if DEBUG
        viewModel.uxTestingIsActive && (
            viewModel.uxTestingSelectedFixtureID.hasPrefix("preview-cost-")
                || viewModel.uxTestingSelectedFixtureID.hasPrefix("preview-dev-timing-")
        )
        #else
        false
        #endif
    }

    var body: some View {
        // Keep the host-facing layout flexible. A fixed-size root is otherwise
        // centered when Messages temporarily proposes less space during transitions.
        GeometryReader { geometry in
            rootContent(rootInsets: geometry.safeAreaInsets)
                .frame(width: geometry.size.width, height: geometry.size.height, alignment: .topLeading)
        }
    }

    private func rootContent(rootInsets: EdgeInsets) -> some View {
        ZStack(alignment: .topLeading) {
            if let hostLayout = hostLayoutStore.snapshot {
                #if DEBUG
                Color.clear
                    .frame(
                        width: hostLayout.usableSize.width,
                        height: hostLayout.usableSize.height
                    )
                    .contentShape(Rectangle())
                    .allowsHitTesting(false)
                    .accessibilityElement(children: .ignore)
                    .accessibilityIdentifier("uls.host.usableCanvas")
                    .accessibilityLabel("Messages host usable canvas")
                    .accessibilityValue(hostLayout.diagnosticValue)
                    .offset(
                        x: hostLayout.safeAreaInsets.leading,
                        y: hostLayout.safeAreaInsets.top
                    )
                #endif

                if hostLayout.presentationStyle == .transcript {
                    MessagesTranscriptBridgeView(
                        model: MessagesTranscriptBridgeModel.resolve(
                            currentGameId: viewModel.gameplayShellProjection.gameId,
                            recoveredGames: viewModel.recoveredGames
                        ),
                        openGame: onRequestExpanded
                    )
                    .frame(
                        width: hostLayout.usableSize.width,
                        height: min(hostLayout.usableSize.height, 260)
                    )
                    .offset(
                        x: hostLayout.safeAreaInsets.leading,
                        y: hostLayout.safeAreaInsets.top
                    )
                } else if
                    hostLayout.presentationStyle == .compact,
                    let compactLaunchToken = viewModel.compactFreshLaunchToken
                {
                    CompactLaunchView(
                        skipsAnimations: appPreferences.skipsAnimations,
                        openLobby: viewModel.openPreparedFreshLobby
                    )
                        .id(compactLaunchToken)
                        .frame(
                            width: hostLayout.usableSize.width,
                            height: hostLayout.usableSize.height
                        )
                        .clipped()
                        .offset(
                            x: hostLayout.safeAreaInsets.leading,
                            y: hostLayout.safeAreaInsets.top
                        )
                } else {
                    ZStack {
                        switch viewModel.rootRoute {
                        case .lobby:
                            LobbyShellView(
                                viewModel: viewModel,
                                preferences: appPreferences,
                                canOfferTutorialOptIn: hostLayout.presentationStyle == .expanded && utilityRoute == nil,
                                onSettingsTap: showSettings,
                                onGamesTap: showGames,
                                pausesMotion: appPreferences.skipsAnimations || utilityRoute != nil
                            )
                        case .game:
                    #if DEBUG
                            if UserDefaults.standard.bool(forKey: "uls.debug.hostLayoutProbe") {
                                VStack {
                                    Text("Host top marker").accessibilityIdentifier("uls.host.probeTop")
                                    Button("Expand probe", action: onRequestExpanded).accessibilityIdentifier("uls.host.probeExpand")
                                    Spacer()
                                    Text("Host bottom marker").accessibilityIdentifier("uls.host.probeBottom")
                                }
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .background(.blue.opacity(0.15))
                            } else {
                            GameShellView(
                                viewModel: viewModel,
                                onSettingsTap: showGameplaySettings,
                                onGamesTap: showGames,
                                preferences: appPreferences,
                                initialMode: viewModel.uxTestingForcesCityTargets
                                    ? .buildCity
                                    : viewModel.uxTestingInitialGameMode,
                                initialRoute: viewModel.uxTestingForcesCityTargets
                                    ? .build
                                    : viewModel.uxTestingInitialGameRoute,
                                isUtilityPresented: utilityRoute != nil,
                                gameInfoRequest: gameInfoRequest,
                                expandedLayoutRevision: hostLayout.presentationStyle == .expanded ? hostLayout.revision : nil
                            )
                            .id("\(viewModel.gameShellResetToken)-\(viewModel.uxTestingForcesCityTargets)")
                            }
                    #else
                            GameShellView(
                                viewModel: viewModel,
                                onSettingsTap: showGameplaySettings,
                                onGamesTap: showGames,
                                preferences: appPreferences,
                                isUtilityPresented: utilityRoute != nil,
                                gameInfoRequest: gameInfoRequest,
                                expandedLayoutRevision: hostLayout.presentationStyle == .expanded ? hostLayout.revision : nil
                            )
                    #endif
                        }
                    }
                    .overlay(alignment: .top) {
                        if let notice = viewModel.desertNotice {
                            Text(notice)
                                .font(GameTheme.metaFont.bold())
                                .foregroundStyle(UtilityStyle.ink)
                                .padding(12)
                                .background(UtilityStyle.paper, in: RoundedRectangle(cornerRadius: 12))
                                .padding()
                                .allowsHitTesting(false)
                                .task(id: notice) {
                                    do { try await Task.sleep(for: .seconds(3)) } catch { return }
                                    viewModel.desertNotice = nil
                                }
                        }
                    }
                    .allowsHitTesting(utilityRoute == nil)
                    .accessibilityHidden(utilityRoute != nil)
                    .overlay {
                        if utilityRoute == .settings || utilityRoute == .inspectionSettings {
                            AppSettingsView(
                                preferences: appPreferences,
                                summary: viewModel.gameSettings,
                                onDismiss: dismissUtility,
                                loadReliabilityReport: viewModel.reliabilityReportData,
                                clearReliabilityReports: viewModel.clearReliabilityReports,
                                canResendUpdate: viewModel.canResendCurrentGameUpdate(),
                                onResendUpdate: viewModel.resendCurrentGameUpdate,
                                reliabilityStorageUnavailable: { viewModel.reliabilityStorageUnavailable },
                                // Game Information replaces the route holding the pre-roll Dev chooser.
                                onGameInformation: viewModel.rootRoute == .game
                                    && utilityRoute != .inspectionSettings
                                    && viewModel.gameplayShellProjection.gameScreenModel.endScreen == nil
                                    ? showGameInformation : nil,
                                showsTutorialPopupPreviewSetting: showsTutorialPopupPreviewSetting,
                                // The canvas starts inside both the hosting view and the game insets.
                                panelCenterOffset: CGSize(
                                    width: hostLayout.boundsSize.width / 2 - rootInsets.leading
                                        - hostLayout.safeAreaInsets.leading - hostLayout.usableSize.width / 2,
                                    height: hostLayout.boundsSize.height / 2 - rootInsets.top
                                        - hostLayout.safeAreaInsets.top - hostLayout.usableSize.height / 2
                                )
                            )
                            .transition(.opacity)
                            .zIndex(20)
                        }
                    }
                    .overlay {
                        if utilityRoute == .playerRecord {
                            PlayerRecordView(
                                viewModel: viewModel,
                                dismiss: dismissUtility
                            )
                            .transition(.move(edge: .leading).combined(with: .opacity))
                            .zIndex(25)
                        }
                    }
                    #if DEBUG
                    .overlay(alignment: .topTrailing) {
                        UXTestingControlsView(viewModel: viewModel)
                            .padding(.top, 48)
                            .zIndex(100)
                    }
                    .overlay(alignment: .topLeading) {
                        Color.clear
                            .frame(width: 1, height: 1)
                            .accessibilityElement(children: .ignore)
                            .accessibilityIdentifier("uls.settings.hookEvidence")
                            .accessibilityLabel("Settings hook invocations")
                            .accessibilityValue("\(viewModel.uxTestingSettingsHookInvocationCount)")
                    }
                    .overlay(alignment: .topLeading) {
                        Color.clear
                            .frame(width: 1, height: 1)
                            .allowsHitTesting(false)
                            .accessibilityElement(children: .ignore)
                            .accessibilityIdentifier("uls.gameplay.actionEvidence")
                            .accessibilityLabel("Gameplay action evidence")
                            .accessibilityValue(viewModel.uxTestingGameplayEvidence)
                    }
                    .overlay(alignment: .topLeading) {
                        Color.clear
                            .frame(width: 1, height: 1)
                            .allowsHitTesting(false)
                            .accessibilityElement(children: .ignore)
                            .accessibilityIdentifier("uls.utility.routeEvidence")
                            .accessibilityLabel("Utility route evidence")
                            .accessibilityValue(utilityRoute?.rawValue ?? "none")
                    }
                    #endif
                    .environment(
                        \.messagesHostAdditionalBottomClearance,
                        hostLayout.additionalBottomClearance
                    )
                    .frame(
                        width: hostLayout.usableSize.width,
                        height: hostLayout.usableSize.height
                    )
                    .clipped()
                    .offset(
                        x: hostLayout.safeAreaInsets.leading,
                        y: hostLayout.safeAreaInsets.top
                    )
                }

            }
        }
        .background {
            GameTheme.appBackground
                .ignoresSafeArea()
        }
        .onChange(of: viewModel.compactFreshLaunchToken) { _, token in
            if token != nil {
                utilityRoute = nil
            }
        }
    }

    private func showSettings() {
        utilityRoute = .settings
    }

    private func showGameplaySettings(inspectingBoard: Bool) {
        onSettingsTap()
        utilityRoute = inspectingBoard ? .inspectionSettings : .settings
    }

    private func showGames() {
        utilityRoute = .playerRecord
    }

    private func showGameInformation() {
        utilityRoute = nil
        gameInfoRequest += 1
    }

    private func dismissUtility() {
        utilityRoute = nil
    }

}
