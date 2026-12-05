import Combine
import SwiftUI
import ULS_CoreGame

struct GameShellView: View {
    @State private var selectedPlayerID: String?
    @State private var playerDetailsReturnToRoster = false

    private var designPreviewID: String {
        #if DEBUG
        return viewModel.uxTestingIsActive ? viewModel.uxTestingSelectedFixtureID : ""
        #else
        return ""
        #endif
    }

    #if DEBUG
    @AppStorage("uls.debug.buildSupplyVariant") private var buildSupplyVariant = 0
    @AppStorage("uls.preview.tutorialPopupsEnabled") private var previewTutorialPopupsEnabled = true
    @State private var devTimingPreviewDismissed = false
    @State private var roadPreviewDraft = GameRoadBuildingPreviewDraft()
    @State private var roadPreviewAcknowledgment: String?
    @State private var previewToolsExpanded = false

    private static var roadPreviewFixture: UXTestFixture {
        UXTestFixtures.all.first { $0.id == "preview-road-building" }!
    }

    private var roadPreviewOverlay: GameBoardOverlayModel {
        let fixture = Self.roadPreviewFixture
        var overlay = GameBoardOverlayModel(
            legalTileIDs: [], legalNodeIDs: [],
            legalEdgeIDs: roadPreviewAcknowledgment == nil
                ? roadPreviewDraft.legalEdges(in: fixture.state, actor: fixture.defaultActorID) : [],
            anchorNodeID: nil, selectedTarget: nil
        )
        overlay.pendingEdgeIDs = roadPreviewDraft.pendingEdgeIDs
        return overlay
    }

    private var roadPreviewRail: some View {
        VStack(spacing: 8) {
            if let roadPreviewAcknowledgment {
                Text(roadPreviewAcknowledgment)
                    .font(.subheadline)
                    .accessibilityIdentifier("uls.preview.roads.acknowledgment")
                Button("Try Again") {
                    roadPreviewDraft.reset()
                    self.roadPreviewAcknowledgment = nil
                }
                .buttonStyle(GameTabletopActionButtonStyle(emphasis: .primary, solidBackground: true))
                .accessibilityIdentifier("uls.preview.roads.restart")
            } else {
                GameRoadBuildingPreviewControls(
                    draft: roadPreviewDraft,
                    onUndo: { roadPreviewDraft.undo() },
                    onStartOver: { roadPreviewDraft.reset() },
                    onCancel: {
                        roadPreviewDraft.reset()
                        roadPreviewAcknowledgment = "Canceled. No card played."
                    },
                    onConfirm: {
                        let fixture = Self.roadPreviewFixture
                        guard roadPreviewDraft.reviewedDraft(in: fixture.state, actor: fixture.defaultActorID) != nil else { return }
                        roadPreviewDraft.reset()
                        roadPreviewAcknowledgment = "Preview confirmed both roads. No move sent."
                    }
                )
            }
        }
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .padding(8)
        .frame(maxWidth: 366)
        .background(GameTheme.felt)
    }
    #endif

    // Table identity is shared across phases; action eligibility stays phase-specific.
    private var usesSharedTablePreview: Bool {
        #if DEBUG
        viewModel.uxTestingIsActive
            && UserDefaults.standard.bool(forKey: "uls.debug.cornerPlayerTabs")
        #else
        false
        #endif
    }

    private var usesBuildBowlPreview: Bool {
        #if DEBUG
        viewModel.uxTestingIsActive && viewModel.isNormalPostRollActiveTurn
            && UserDefaults.standard.bool(forKey: "uls.debug.buildBowl")
        #else
        false
        #endif
    }

    private var usesPlayerActionRowPreview: Bool {
        #if DEBUG
        usesBuildBowlPreview && UserDefaults.standard.bool(forKey: "uls.debug.playerActionRow")
        #else
        false
        #endif
    }

    private var preservesTradeHandPreview: Bool {
        guard usesBuildBowlPreview || usesIncomingTradePreview else { return false }
        switch shellRoute.tradeOverlayRoute {
        case .playerDraft, .maritime: return true
        case .liveOffer: return usesIncomingTradePreview
        default: return false
        }
    }

    private var usesIncomingTradePreview: Bool {
        #if DEBUG
        viewModel.uxTestingIsActive
            && viewModel.physicalNotPrimaryPlayerContext == .incomingTrade
            && UserDefaults.standard.bool(forKey: "uls.debug.cornerPlayerTabs")
        #else
        false
        #endif
    }

    private var usesFloatingRosterPreview: Bool {
        #if DEBUG
        usesPlayerActionRowPreview && UserDefaults.standard.bool(forKey: "uls.debug.floatingRoster")
        #else
        false
        #endif
    }

    private var usesPlayerSeatsPreview: Bool {
        #if DEBUG
        usesSharedTablePreview || (usesFloatingRosterPreview && UserDefaults.standard.bool(forKey: "uls.debug.playerSeats"))
        #else
        false
        #endif
    }

    private var usesPlayerDetailsPreview: Bool {
        #if DEBUG
        usesSharedTablePreview || (usesPlayerSeatsPreview && UserDefaults.standard.bool(forKey: "uls.debug.playerDetails"))
        #else
        false
        #endif
    }

    private var usesCornerPlayerTabsPreview: Bool {
        #if DEBUG
        usesSharedTablePreview
        #else
        false
        #endif
    }

    private var cornerPreviewOceanExtension: CGFloat { usesCornerPlayerTabsPreview ? 48 : 0 }

    #if DEBUG
    private var previewHiddenPoints: Int {
        guard let local = shellProjection.gameScreenModel.gameInfo.players.first(where: \.isLocalPlayer) else { return 0 }
        return viewModel.playerHiddenPoints(for: local.id)
    }

    #endif

    private var selectedPlayerDetails: GamePlayerDetailsModel? {
        selectedPlayerID.flatMap { viewModel.playerDetails(for: $0) }
    }

    private func openPlayerDetails(_ player: GameInfoPlayerSummary, fromRoster: Bool = false) {
        guard viewModel.playerDetails(for: player.id) != nil else { return }
        selectedPlayerID = player.id
        playerDetailsReturnToRoster = fromRoster
        shellRoute = .gameInfo
    }

    private func closePlayerDetails() {
        selectedPlayerID = nil
        if !playerDetailsReturnToRoster { handleGameInfoToggle() }
    }

    private func cancelBuildBowlPreview() {
        currentMode = .idle
        shellRoute = .none
        devCardDraft = nil
        clearBoardSelection()
        isHandOpen = true
    }

    private var usesPlayerMatPreview: Bool {
        #if DEBUG
        viewModel.uxTestingIsActive && viewModel.isNormalPostRollActiveTurn
            && UserDefaults.standard.bool(forKey: "uls.debug.playerToolMat")
        #else
        false
        #endif
    }

    private var playerMatIsTucked: Bool {
        #if DEBUG
        usesPlayerMatPreview && !previewToolsExpanded
        #else
        false
        #endif
    }

    private func setPreviewToolsExpanded(_ expanded: Bool) {
        #if DEBUG
        withAnimation(motionPolicy.resolvedAnimation(GameTheme.quickAnimation)) {
            previewToolsExpanded = expanded
        }
        #endif
    }

    private var usesPieceChooserPreview: Bool {
        #if DEBUG
        viewModel.uxTestingIsActive && UserDefaults.standard.bool(forKey: "uls.debug.setupBuildChooser")
        #else
        false
        #endif
    }

    private var usesGroupedBuildSupplyPreview: Bool {
        #if DEBUG
        viewModel.uxTestingIsActive && UserDefaults.standard.bool(forKey: "uls.debug.groupedBuildSupply")
        #else
        false
        #endif
    }

    private var activeBuildSupplyVariant: Int {
        #if DEBUG
        usesGroupedBuildSupplyPreview ? buildSupplyVariant : 0
        #else
        0
        #endif
    }

    private var usesSharedPropTrayPreview: Bool {
        #if DEBUG
        viewModel.uxTestingIsActive && viewModel.isNormalPostRollActiveTurn
            && UserDefaults.standard.bool(forKey: "uls.debug.sharedPropTray")
        #else
        false
        #endif
    }

    private var usesGatheredSupplyPreview: Bool {
        #if DEBUG
        viewModel.uxTestingIsActive && viewModel.isNormalPostRollActiveTurn
            && UserDefaults.standard.bool(forKey: "uls.debug.gatheredSupply")
        #else
        false
        #endif
    }

    #if DEBUG
    @State private var showsSetupChooserPreview = true
    #endif

    private static let displayCoordinateSpaceName = "uls.gameShell.display"

    let viewModel: LobbyDriverViewModel
    let onSettingsTap: () -> Void
    let onGamesTap: () -> Void
    let preferences: AppPreferences
    private let initialModeOnReset: GameMode
    private let initialRouteOnReset: GameShellRoute
    private let minimumActionSurfaceHeight: CGFloat?
    private let tutorialTradeTarget: GameTutorialTarget?
    private let tutorialHeaderTitle: String?

    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.messagesHostAdditionalBottomClearance) private var hostBottomClearance
    @State private var shellProjection: GameShellProjection
    @State private var currentMode: GameMode = .idle
    @State private var selectedBoardTarget: GameBoardTarget?
    @State private var boardCommitDraft: GameBoardCommitDraft?
    @State private var boardHintText: String?
    @State private var discardDraft: ResourceHandV1 = .zero
    @State private var devCardDraft: GameDevCardDraft?
    @State private var shellRoute: GameShellRoute = .none
    @State private var isHandOpen = true
    @State private var physicalBankCountsRevealed = false
    @State private var isInspectingPreRollBoard = false
    @State private var normalTurnContextSnapshot: GameNormalTurnContextSnapshot
    @State private var physicalBoardCenteringOffset: CGFloat = 0
    @State private var physicalBoardMeasuredFrame: CGRect = .zero
    @State private var physicalDiceRollResult: GameDiceRollResult?
    @State private var physicalDiceCompletionGate = GameDiceRollCompletionGate()
    @State private var showsPhysicalTradeRecipients = false
    @State private var showsDevPurchase = false
    @State private var showsDevTeaching = false
    @State private var showsBuildReference = false
    @State private var buildReferenceHasTeaching = false
    private let isUtilityPresented: Bool
    @State private var isSendingGameUpdate = false
    @State private var roadSubmissionHash: String?
    @State private var purchasedDevKind: GameDevCardVisualKind?

    private var roadDraft: GameRoadBuildingDraft {
        if case let .roadBuilding(first, second) = devCardDraft {
            return GameRoadBuildingDraft(firstEdgeID: first, secondEdgeID: second)
        }
        return GameRoadBuildingDraft()
    }

    private func reviseRoadDraft(undo: Bool) {
        var draft = roadDraft
        if undo { draft.undo() } else { draft.reset() }
        devCardDraft = draft.devCardDraft
        currentMode = draft.mode
        clearBoardSelection()
    }

    init(
        viewModel: LobbyDriverViewModel,
        onSettingsTap: @escaping () -> Void = {},
        onGamesTap: @escaping () -> Void = {},
        preferences: AppPreferences,
        initialMode: GameMode = .idle,
        initialRoute: GameShellRoute = .none,
        minimumActionSurfaceHeight: CGFloat? = nil,
        tutorialTradeTarget: GameTutorialTarget? = nil,
        tutorialHeaderTitle: String? = nil,
        isUtilityPresented: Bool = false
    ) {
        self.viewModel = viewModel
        self.onSettingsTap = onSettingsTap
        self.onGamesTap = onGamesTap
        self.preferences = preferences
        initialModeOnReset = initialMode
        initialRouteOnReset = initialRoute
        self.minimumActionSurfaceHeight = minimumActionSurfaceHeight
        self.tutorialTradeTarget = tutorialTradeTarget
        self.tutorialHeaderTitle = tutorialHeaderTitle
        self.isUtilityPresented = isUtilityPresented
        let initialProjection = viewModel.gameplayShellProjection
        _shellProjection = State(initialValue: initialProjection)
        _isSendingGameUpdate = State(initialValue: viewModel.isSendingGameUpdate)
        _currentMode = State(initialValue: initialMode)
        _shellRoute = State(initialValue: initialRoute)
        _isHandOpen = State(initialValue: initialRoute == .none)
        _normalTurnContextSnapshot = State(
            initialValue: GameNormalTurnContextSnapshot(
                projection: initialProjection,
                isLocalActivePostRoll: viewModel.isNormalPostRollActiveTurn
            )
        )
    }

    var body: some View {
        let projection = shellProjection
        let screenModel = projection.gameScreenModel
        let isGameOver = projection.phase == PhaseV1.gameOver.rawValue
        let isNormalPostRollTurn = viewModel.isNormalPostRollActiveTurn
        let isNormalPreRollTurn = viewModel.isNormalPreRollActiveTurn
        let notPrimaryPlayerContext = viewModel.physicalNotPrimaryPlayerContext
        let setupPlacementModel = projection.setupPlacementModel
        let isSetup = setupPlacementModel != nil
        let resolvedMode = GameModeResolver.normalized(
            currentMode: currentMode,
            availability: screenModel.modeAvailability
        )
        let isShelfPresented = false
        let activeTradeRoute = shellRoute.tradeOverlayRoute
        let bankTrayModel = viewModel.makeBankTrayModel(
            mode: resolvedMode,
            draft: devCardDraft
        )
        let devCardPanelModel = viewModel.makeDevCardPanelModel(
            mode: resolvedMode,
            draft: devCardDraft
        )
        let productionOverlayModel = viewModel.makeBoardOverlayModel(
            mode: resolvedMode,
            devCardDraft: devCardDraft,
            selectedTarget: selectedBoardTarget
        )
        #if DEBUG
        let overlayModel = designPreviewID == "preview-road-building" ? roadPreviewOverlay : productionOverlayModel
        let boardInteractionMode = designPreviewID == "preview-road-building" ? roadPreviewDraft.mode : resolvedMode
        #else
        let overlayModel = productionOverlayModel
        let boardInteractionMode = resolvedMode
        #endif
        let headerModel = GameHeaderModel(
            statusLine: screenModel.header.statusLine,
            metaText: ""
        )
        let boardModel = selectedBoardModel(screenModel: screenModel, mode: resolvedMode)
        let selectionText = resolvedBoardHintText(
            mode: resolvedMode,
            overlayModel: overlayModel
        )
        let selectedDockKind = shellRoute.selectedDockKind
        let selectedDiscardHandCounts = GameResourceHandDraftTransform.countMap(for: discardDraft)
        let isGameInfoOpen = shellRoute == .gameInfo
        let hasPendingTrade = projection.tradePanelModel?.activeOffer != nil
        let visibleBoardSelectionText = resolvedMode.usesPhysicalHeaderTargetPrompt
            ? nil
            : selectionText
        let isPhysicalSetup = isSetup
        let isPhysicalStartTurn = isNormalPreRollTurn
        let isPhysicalNotPrimaryPlayer = notPrimaryPlayerContext != nil
        let isPhysicalDiscard = resolvedMode == .discard
        let isPhysicalRobberFlow = resolvedMode == .robberMove || resolvedMode == .robberVictim
        let isActionablePhysicalDiscard = isPhysicalDiscard
            && projection.discardPanelModel?.action != nil
        let hasForcedTableAction = isPhysicalDiscard || isPhysicalRobberFlow
            || notPrimaryPlayerContext?.isWaitingForDiscard == true
        let showsSharedTableHand = usesSharedTablePreview
            && !isSetup && !isGameOver && !isPhysicalStartTurn && !isActionablePhysicalDiscard
            && (resolvedMode == .idle || isPhysicalRobberFlow || notPrimaryPlayerContext?.isWaitingForDiscard == true)
            && (shellRoute == .none || shellRoute == .gameInfo)
        let isPhysicalGameOver = isGameOver && screenModel.endScreen != nil
        // Every production game phase uses the canonical physical-tabletop shell.
        let isPhysicalGameplayTurn = true
        let showsPhysicalPublicRail = true
        let physicalHeaderPrompt: GamePhysicalTurnHeaderPrompt? = if isPhysicalStartTurn {
            nil
        } else if let notPrimaryPlayerContext {
            notPrimaryPlayerContext.headerPrompt
        } else {
            GamePhysicalTurnHeaderPromptResolver.prompt(
                route: shellRoute,
                mode: resolvedMode,
                hasBoardCommitDraft: boardCommitDraft != nil,
                devCardDraft: devCardDraft
            )
        }
        let physicalHeaderTitle = isPhysicalGameOver
            ? "Game over"
            : isActionablePhysicalDiscard
            ? "Discard cards"
            : notPrimaryPlayerContext?.headerTitle(
                fallback: headerModel.statusLine.title,
                discardPanel: projection.discardPanelModel
            ) ?? headerModel.statusLine.title
        let physicalPlayerColor = screenModel.gameInfo.players
            .first(where: \.isLocalPlayer)
            .map { tint in
                Color(
                    red: tint.playerTint.red,
                    green: tint.playerTint.green,
                    blue: tint.playerTint.blue
                )
            } ?? GameTheme.accent

        let shell = ZStack {
            GameTheme.appBackground
                .ignoresSafeArea()

            GeometryReader { geometry in
                let shellSize = geometry.size
                let physicalDisplayFrame = CGRect(
                    x: 0,
                    y: 0,
                    width: shellSize.width,
                    height: shellSize.height + geometry.safeAreaInsets.bottom
                )
                let physicalLayout = GamePhysicalTurnLayout.resolve(
                    availableSize: shellSize,
                    additionalBottomClearance: hostBottomClearance
                )
                let tabletopSectionSpacing = physicalLayout.interZoneSpacing
                let shellLayout = GameShellLayoutMetrics.resolve(
                    availableSize: shellSize,
                    spacing: GameTheme.sectionSpacing,
                    overlayKind: .utility
                )
                let lowerRailWidth = min(
                    GameShellLayoutMetrics.lowerRailWidth(
                        for: max(shellSize.width - (GameTheme.shellPadding * 2), 0)
                    ),
                    max(shellSize.width - (GameTheme.shellPadding * 2), 0)
                )
                let tradePanelHeight = GameTradeOverlayLayout.panelHeight(
                    for: lowerRailWidth,
                    route: activeTradeRoute
                )
                let actionSurfaceHeight = max(
                    physicalLayout.actionSpreadHeight,
                    minimumActionSurfaceHeight ?? 0
                )
                let isTradePanelPresented = projection.tradePanelModel != nil
                    && activeTradeRoute != nil
                let shouldShowPendingTradeBanner = !isTradePanelPresented
                    && !isNormalPostRollTurn
                    && projection.tradePanelModel?.pendingBannerText != nil
                let endScreenHeight = GameShellLayoutMetrics.endResultRailHeight(
                    availableHeight: shellSize.height,
                    isAccessibilitySize: dynamicTypeSize.isAccessibilitySize
                )
                let bottomTrayHeight = isPhysicalGameOver
                    ? endScreenHeight
                    : physicalLayout.propRailHeight
                let reservedTrayHeight = bottomTrayHeight + physicalLayout.bottomRailPadding
                let recoveredToolMatHeight = playerMatIsTucked ? max(bottomTrayHeight - 20, 0) : 0
                let previewActionSurfaceHeight = actionSurfaceHeight + recoveredToolMatHeight
                let previewReservedTrayHeight = reservedTrayHeight - recoveredToolMatHeight
                let physicalDiscardSurfaceHeight = usesSharedTablePreview
                    ? max(actionSurfaceHeight + reservedTrayHeight, 144 * physicalLayout.contentScale)
                    : actionSurfaceHeight + reservedTrayHeight
                let physicalTradeSurfaceHeight = notPrimaryPlayerContext == .incomingTrade
                    ? max(actionSurfaceHeight, GamePhysicalIncomingTradeView.minimumHeight)
                    : actionSurfaceHeight
                let usesExpandedPhysicalTradeOverlay = shouldUseExpandedPhysicalTradeOverlay(
                    route: activeTradeRoute
                )
                let recipientScrimTopInset = GameTheme.shellPadding
                    + physicalLayout.topBarHeight
                    + tabletopSectionSpacing
                let physicalTradeBottomPadding = GameTheme.shellPadding
                    + reservedTrayHeight
                    + (notPrimaryPlayerContext == .incomingTrade ? 6 : 0)
                // The 44-point handle extends six points beyond the legacy
                // 38-point visual width; reserve that clearance above the tray.
                let baseBoardPresentationHeight = visibleBoardHeight(
                    layout: shellLayout,
                    bottomTrayHeight: reservedTrayHeight
                ) + max(
                    shellLayout.headerHeight - physicalLayout.topBarHeight,
                    0
                )
                let feltToolSurfaceReservation = GameTabletopBoardBudget.actionSurfaceReservation(
                    actionSurfaceHeight: actionSurfaceHeight,
                    sectionSpacing: tabletopSectionSpacing,
                    isGameOver: isPhysicalGameOver
                )
                let endBoardContractCorrection = isPhysicalGameOver
                    ? max(
                        actionSurfaceHeight
                            + tabletopSectionSpacing
                            - (bottomTrayHeight - physicalLayout.propRailHeight),
                        0
                    )
                    : 0
                let boardPresentationHeight = max(
                    baseBoardPresentationHeight
                        - feltToolSurfaceReservation
                        - endBoardContractCorrection,
                    0
                )
                let publicRailHeight: CGFloat = showsPhysicalPublicRail
                    ? physicalLayout.publicRailHeight - (usesPlayerSeatsPreview ? 28 : 0)
                    : 0
                let boardCanvasPresentationHeight = max(
                    boardPresentationHeight
                        - publicRailHeight
                        - (usesPlayerSeatsPreview ? 28 : 0)
                        - (showsPhysicalPublicRail ? tabletopSectionSpacing : 0),
                    0
                )
                let boardHostPresentationHeight = max(
                    boardCanvasPresentationHeight
                        - (physicalLayout.boardFrameVerticalInset * 2),
                    0
                )
                let boardViewportLayout = GameBoardViewportLayout.fit(
                    availableSize: CGSize(
                        width: max(
                            shellSize.width
                                - (GameTheme.shellPadding * 2)
                                + (physicalLayout.boardHorizontalOverflow * 2),
                            0
                        ),
                        height: boardHostPresentationHeight
                    )
                )
                let boardBottomOcclusionHeight = isGameInfoOpen
                    ? GameTurnGameInfoView.boardClearanceHeight
                    : CGFloat.zero
                let boardHintBottomInset = resolvedBoardHintBottomInset(
                    isShelfPresented: isShelfPresented,
                    isTradePanelPresented: isTradePanelPresented,
                    shouldShowPendingTradeBanner: shouldShowPendingTradeBanner,
                    shellLayout: shellLayout,
                    tradePanelHeight: tradePanelHeight
                )

                ZStack(alignment: .topLeading) {
                    #if DEBUG
                    Color.clear
                        .frame(width: shellSize.width, height: shellSize.height)
                        .contentShape(Rectangle())
                        .allowsHitTesting(false)
                        .accessibilityElement(children: .ignore)
                        .accessibilityIdentifier("uls.tabletop.shell")
                        .accessibilityLabel("Tabletop shell")
                        .accessibilityValue(
                            "size=\(shellSize.width)x\(shellSize.height);bottomClearance=\(physicalLayout.bottomRailPadding)"
                        )
                    #endif

                    ZStack(alignment: .bottom) {
                        VStack(alignment: .leading, spacing: tabletopSectionSpacing) {
                            Group {
                                if let setupPlacementModel, isPhysicalSetup {
                                        GamePhysicalSetupTopBarView(
                                            model: setupPlacementModel,
                                            onSettingsTap: onSettingsTap,
                                            onGameInfoTap: handleGameInfoToggle
                                        )
                                } else if isPhysicalGameOver,
                                              let endScreen = screenModel.endScreen {
                                        GameEndTopTableauView(model: endScreen)
                                } else {
                                        if let tutorialHeaderTitle {
                                            GamePhysicalTurnPromptView(text: tutorialHeaderTitle)
                                                .frame(maxWidth: .infinity, minHeight: 44)
                                                .accessibilityElement(children: .ignore)
                                                .accessibilityLabel(tutorialHeaderTitle)
                                                .accessibilityValue("Tutorial")
                                                .accessibilityIdentifier("uls.tutorial.progress")
                                        } else {
                                            Group {
                                                #if DEBUG
                                                if usesPlayerMatPreview {
                                                    GamePlayerMatHeaderPreview(
                                                        players: screenModel.gameInfo.players,
                                                        subtitle: headerModel.statusLine.subtitle,
                                                        onSettings: onSettingsTap,
                                                        onPlayers: handleGameInfoToggle,
                                                        onEndTurn: {
                                                            setPreviewToolsExpanded(true)
                                                            handleActionSelection(.endTurn, currentMode: resolvedMode,
                                                                availability: screenModel.modeAvailability, actionDock: screenModel.actionDock)
                                                        }
                                                    )
                                                } else {
                                            GamePhysicalTurnTopBarView(
                                                title: physicalHeaderTitle,
                                                subtitle: headerModel.statusLine.subtitle,
                                                prompt: physicalHeaderPrompt,
                                                isGameInfoOpen: isGameInfoOpen,
                                                onSettingsTap: onSettingsTap,
                                                onGameInfoTap: handleGameInfoToggle,
                                                onEndTurn: usesPlayerActionRowPreview ? {
                                                    handleActionSelection(.endTurn, currentMode: resolvedMode,
                                                        availability: screenModel.modeAvailability, actionDock: screenModel.actionDock)
                                                } : nil,
                                                emphasizesEndTurn: usesFloatingRosterPreview
                                            )
                                                }
                                                #else
                                            GamePhysicalTurnTopBarView(
                                                title: physicalHeaderTitle,
                                                subtitle: headerModel.statusLine.subtitle,
                                                prompt: physicalHeaderPrompt,
                                                isGameInfoOpen: isGameInfoOpen,
                                                onSettingsTap: onSettingsTap,
                                                onGameInfoTap: handleGameInfoToggle
                                            )
                                                #endif
                                            }
                                        }
                                }
                            }
                            .frame(
                                height: isPhysicalGameOver
                                    ? (
                                        dynamicTypeSize.isAccessibilitySize
                                            ? GamePhysicalTurnLayout.accessibilityEndTopBarHeight
                                            : physicalLayout.topBarHeight
                                    )
                                        + tabletopSectionSpacing
                                        + publicRailHeight
                                    : (usesPlayerMatPreview ? 84 : physicalLayout.topBarHeight),
                                alignment: .center
                            )
                            .allowsHitTesting(!isPhysicalStartTurn)
                            .accessibilityHidden(isPhysicalStartTurn)

                            if showsPhysicalPublicRail && !isPhysicalGameOver {
                                Group {
                                    if let setupPlacementModel, isPhysicalSetup {
                                        GamePhysicalSetupOrderRailView(model: setupPlacementModel)
                                    } else {
                                        #if DEBUG
                                        if usesPlayerSeatsPreview {
                                            GameCompactPublicRackPreview(bank: bankTrayModel,
                                                revealsBankCounts: physicalBankCountsRevealed,
                                                developmentDeckCount: screenModel.devDeckCount,
                                                onBank: { physicalBankCountsRevealed.toggle() },
                                                onDevelopment: handlePublicDevDeckPurchase)
                                        } else {
                                        GamePhysicalPublicRackView(
                                            bank: bankTrayModel,
                                            revealsBankCounts: physicalBankCountsRevealed || isTradePanelPresented,
                                            isTradeShowingSupply: isTradePanelPresented,
                                            previewDiscoverability: true,
                                            developmentDeckCount: screenModel.devDeckCount,
                                            canBuyDevelopmentCard: screenModel.canBuyDevCard,
                                            onToggleBankCounts: {
                                                withAnimation(motionPolicy.resolvedAnimation(GameTheme.quickAnimation)) {
                                                    physicalBankCountsRevealed.toggle()
                                                }
                                            },
                                        onBuyDevelopmentCard: handlePublicDevDeckPurchase
                                    )
                                    .scaleEffect(physicalLayout.contentScale)
                                        }
                                        #else
                                        GamePhysicalPublicRackView(bank: bankTrayModel,
                                            revealsBankCounts: physicalBankCountsRevealed || isTradePanelPresented,
                                            isTradeShowingSupply: isTradePanelPresented,
                                            previewDiscoverability: true,
                                            developmentDeckCount: screenModel.devDeckCount,
                                            canBuyDevelopmentCard: screenModel.canBuyDevCard,
                                            onToggleBankCounts: {
                                                withAnimation(motionPolicy.resolvedAnimation(GameTheme.quickAnimation)) {
                                                    physicalBankCountsRevealed.toggle()
                                                }
                                            }, onBuyDevelopmentCard: handlePublicDevDeckPurchase)
                                            .scaleEffect(physicalLayout.contentScale)
                                        #endif
                                    }
                                }
                                .frame(height: publicRailHeight)
                                .frame(maxWidth: .infinity)
                                .allowsHitTesting(!isPhysicalStartTurn)
                                .accessibilityHidden(isPhysicalStartTurn)
                                .accessibilityElement(children: .contain)
                                .accessibilityIdentifier(
                                    isPhysicalSetup
                                        ? "uls.setup.orderRail"
                                        : "uls.turn.publicRail"
                                )
                            }

                            BoardContainerView(
                                model: boardModel,
                                renderModel: screenModel.boardRenderModel,
                                overlayModel: overlayModel,
                                interactionMode: boardInteractionMode,
                                selectionText: visibleBoardSelectionText,
                                hintBottomInset: boardHintBottomInset,
                                showsCreamFrame: false,
                                boardContentVerticalOffset: isPhysicalSetup
                                    ? 0
                                    : (usesPlayerSeatsPreview ? 0 : physicalBoardCenteringOffset),
                                bottomOcclusionHeight: boardBottomOcclusionHeight,
                                onInteractionChanged: nil,
                                onTargetTap: { target, tapCount in
                                    #if DEBUG
                                    if designPreviewID == "preview-road-building" {
                                        if case let .edge(edgeID) = target, roadPreviewAcknowledgment == nil {
                                            let fixture = Self.roadPreviewFixture
                                            roadPreviewDraft.select(edgeID, in: fixture.state, actor: fixture.defaultActorID)
                                        }
                                        return
                                    }
                                    #endif
                                    guard !isInspectingPreRollBoard else { return }
                                    handleBoardTap(target, mode: resolvedMode, tapCount: tapCount)
                                }
                            )
                            .frame(
                                width: boardViewportLayout.size.width,
                                height: boardViewportLayout.size.height + cornerPreviewOceanExtension
                            )
                            .allowsHitTesting(!isGameInfoOpen && !showsBuildReference && !showsDevPurchase)
                            .overlay {
                                #if DEBUG
                                if usesBuildBowlPreview, shellRoute == .build, resolvedMode == .idle {
                                    GameAvailableBuildChooserPreview(
                                        items: screenModel.actionDock.buildShelfItems,
                                        playerColor: physicalPlayerColor,
                                        onSelect: handleBuildShelfSelection
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: GameTheme.largeRadius + 8))
                                }
                                #endif
                            }
                            .gameTutorialTarget(.board)
                            .accessibilityHidden(isPhysicalStartTurn && !isInspectingPreRollBoard && designPreviewID != "preview-map-inspection")
                            .clipShape(RoundedRectangle(cornerRadius: GameTheme.largeRadius + 8))
                            .overlay(alignment: .bottom) {
                                #if DEBUG
                                if usesCornerPlayerTabsPreview {
                                    GameCornerPlayerTabsPreview(players: screenModel.gameInfo.players,
                                        hiddenPoints: previewHiddenPoints, onSelect: { openPlayerDetails($0) })
                                        .allowsHitTesting(!isGameInfoOpen && !showsBuildReference && !showsDevPurchase)
                                } else if usesPlayerDetailsPreview {
                                    GamePlayerTablePreview(players: screenModel.gameInfo.players,
                                        hiddenPoints: previewHiddenPoints, onSelect: { openPlayerDetails($0) })
                                        .padding(.horizontal, 8)
                                        .offset(y: 76)
                                        .allowsHitTesting(!isGameInfoOpen && !showsBuildReference && !showsDevPurchase)
                                } else if usesPlayerSeatsPreview {
                                    GameBottomRosterPreview(players: screenModel.gameInfo.players, onPlayers: handleGameInfoToggle)
                                        .padding(.horizontal, 8)
                                        .offset(y: screenModel.gameInfo.players.count <= 3 ? 36 : 60)
                                        .allowsHitTesting(!isGameInfoOpen && !showsBuildReference && !showsDevPurchase)
                                } else if usesFloatingRosterPreview {
                                    GameFloatingRosterPreview(players: screenModel.gameInfo.players,
                                        onPlayers: handleGameInfoToggle)
                                        .padding(.horizontal, 12)
                                        .offset(y: 46)
                                        .allowsHitTesting(!isGameInfoOpen && !showsBuildReference && !showsDevPurchase)
                                }
                                #endif
                            }
                            .background {
                                GeometryReader { boardGeometry in
                                    Color.clear.preference(
                                        key: GamePhysicalBoardFramePreferenceKey.self,
                                        value: boardGeometry.frame(
                                            in: .named(Self.displayCoordinateSpaceName)
                                        )
                                    )
                                }
                            }
                            .padding(.bottom, -cornerPreviewOceanExtension)
                            .padding(
                                .top,
                                physicalLayout.boardFrameVerticalInset
                                    + physicalLayout.boardFrameVerticalOffset
                            )
                            .padding(
                                .bottom,
                                max(
                                    physicalLayout.boardFrameVerticalInset
                                        - physicalLayout.boardFrameVerticalOffset,
                                    0
                                )
                            )
                            .frame(
                                maxWidth: .infinity,
                                maxHeight: boardCanvasPresentationHeight,
                                alignment: .center
                            )
                            .frame(height: boardCanvasPresentationHeight, alignment: .center)
                            .padding(
                                .horizontal,
                                -physicalLayout.boardHorizontalOverflow
                            )
                            .onPreferenceChange(GamePhysicalBoardFramePreferenceKey.self) { boardFrame in
                                updatePhysicalBoardCentering(
                                    boardFrame: boardFrame,
                                    displayFrame: physicalDisplayFrame,
                                    layout: physicalLayout
                                )
                            }
                            .onChange(of: physicalDisplayFrame) { _, newDisplayFrame in
                                updatePhysicalBoardCentering(
                                    boardFrame: physicalBoardMeasuredFrame,
                                    displayFrame: newDisplayFrame,
                                    layout: physicalLayout
                                )
                            }
                            .transaction { transaction in
                                transaction.animation = nil
                            }
                            .offset(
                                y: isPhysicalGameOver
                                    ? -GameTheme.inlineSpacing
                                    : 0
                            )
                        }
                        .frame(
                            width: max(
                                shellSize.width - (GameTheme.shellPadding * 2),
                                0
                            ),
                            alignment: .topLeading
                        )
                        .padding(GameTheme.shellPadding)
                        .offset(y: usesPlayerSeatsPreview ? -4 : 0)
                        .frame(
                            width: shellSize.width,
                            height: shellSize.height,
                            alignment: .topLeading
                        )
                        .contentShape(Rectangle())

                        if !isGameOver, !isPhysicalStartTurn, !isActionablePhysicalDiscard,
                           !(usesSharedTablePreview && hasForcedTableAction),
                           resolvedMode != .devCardRoadBuildingFirst, resolvedMode != .devCardRoadBuildingSecond {
                            Group {
                                if let setupPlacementModel, isPhysicalSetup {
                                    let setupRail = GamePhysicalSetupPieceRailView(
                                        model: setupPlacementModel,
                                        playerColor: physicalPlayerColor
                                    )
                                    Group {
                                        #if DEBUG
                                        if usesPieceChooserPreview {
                                            GameSetupBuildDockPreview(
                                                playerColor: physicalPlayerColor,
                                                isOpen: showsSetupChooserPreview,
                                                onToggle: { showsSetupChooserPreview.toggle() }
                                            )
                                        } else { setupRail }
                                        #else
                                        setupRail
                                        #endif
                                    }
                                    .scaleEffect(physicalLayout.contentScale, anchor: .bottom)
                                } else {
                                    Group {
                                        #if DEBUG
                                        if usesBuildBowlPreview || usesSharedTablePreview {
                                            GameBuildBowlFooterPreview(
                                                isBuilding: shellRoute == .build,
                                                playerColor: physicalPlayerColor,
                                                canBuild: isNormalPostRollTurn && screenModel.actionDock.buildShelfItems.contains(where: \.isEnabled),
                                                onBuild: {
                                                    handleActionSelection(.build, currentMode: resolvedMode,
                                                        availability: screenModel.modeAvailability, actionDock: screenModel.actionDock)
                                                },
                                                onCosts: openBuildReference,
                                                onTrade: {
                                                    handleActionSelection(.trade, currentMode: resolvedMode,
                                                        availability: screenModel.modeAvailability, actionDock: screenModel.actionDock)
                                                },
                                                onEnd: {
                                                    handleActionSelection(.endTurn, currentMode: resolvedMode,
                                                        availability: screenModel.modeAvailability, actionDock: screenModel.actionDock)
                                                },
                                                onCancel: cancelBuildBowlPreview,
                                                localPlayer: usesPlayerActionRowPreview ? screenModel.gameInfo.players.first(where: \.isLocalPlayer) : nil,
                                                onPlayers: handleGameInfoToggle,
                                                hasFloatingRoster: usesFloatingRosterPreview || usesSharedTablePreview,
                                                canTrade: screenModel.actionDock.primaryItems.contains { $0.kind == .trade && $0.isEnabled }
                                                    || screenModel.actionDock.utilityItems.contains { $0.kind == .trade && $0.isEnabled }
                                            )
                                        } else if playerMatIsTucked {
                                            Button(action: { setPreviewToolsExpanded(true) }) {
                                                VStack(spacing: 3) {
                                                    Image(systemName: "chevron.up").font(.caption.weight(.semibold))
                                                    Capsule().fill(GamePhysicalTurnPalette.primaryText.opacity(0.35))
                                                        .frame(width: 64, height: 3)
                                                }
                                                .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                                                .frame(width: 88, height: 44)
                                                .contentShape(Rectangle())
                                            }
                                            .buttonStyle(.plain)
                                            .accessibilityLabel("Show tools")
                                            .accessibilityIdentifier("uls.preview.tools.show")
                                        } else {
                                    GamePhysicalTurnPropRailView(
                                        actionDock: screenModel.actionDock,
                                        selectedDockKind: selectedDockKind,
                                        isHandOpen: isHandOpen,
                                        handCount: screenModel.handTray.totalCount,
                                        hasPendingTrade: hasPendingTrade,
                                        playerColor: physicalPlayerColor,
                                        centersAvailableProps: isPhysicalNotPrimaryPlayer
                                            || isPhysicalDiscard
                                            || isPhysicalRobberFlow,
                                        isHandInteractive: !isPhysicalDiscard
                                            && !isPhysicalRobberFlow
                                            && notPrimaryPlayerContext?.isWaitingForDiscard != true,
                                        onSelectDock: { actionKind in
                                            if usesPlayerMatPreview { setPreviewToolsExpanded(actionKind == .trade) }
                                            handleActionSelection(
                                                actionKind,
                                                currentMode: resolvedMode,
                                                availability: screenModel.modeAvailability,
                                                actionDock: screenModel.actionDock
                                            )
                                        },
                                        onToggleHand: {
                                            if usesPlayerMatPreview { setPreviewToolsExpanded(isHandOpen) }
                                            handleHandToggle()
                                        },
                                        previewsGroupedBuildSupply: usesGroupedBuildSupplyPreview,
                                        buildSupplyVariant: activeBuildSupplyVariant,
                                        separatesBuildSupply: usesGatheredSupplyPreview,
                                        previewsSharedTray: usesSharedPropTrayPreview,
                                        previewsFlatMat: usesPlayerMatPreview,
                                        onTuckTools: { setPreviewToolsExpanded(false) }
                                    )
                                    .scaleEffect(physicalLayout.contentScale, anchor: .bottom)
                                        }
                                        #else
                                    GamePhysicalTurnPropRailView(
                                        actionDock: screenModel.actionDock,
                                        selectedDockKind: selectedDockKind,
                                        isHandOpen: isHandOpen,
                                        handCount: screenModel.handTray.totalCount,
                                        hasPendingTrade: hasPendingTrade,
                                        playerColor: physicalPlayerColor,
                                        centersAvailableProps: isPhysicalNotPrimaryPlayer
                                            || isPhysicalDiscard
                                            || isPhysicalRobberFlow,
                                        isHandInteractive: !isPhysicalDiscard
                                            && !isPhysicalRobberFlow
                                            && notPrimaryPlayerContext?.isWaitingForDiscard != true,
                                        onSelectDock: { actionKind in
                                            if usesPlayerMatPreview { setPreviewToolsExpanded(actionKind == .trade) }
                                            handleActionSelection(
                                                actionKind,
                                                currentMode: resolvedMode,
                                                availability: screenModel.modeAvailability,
                                                actionDock: screenModel.actionDock
                                            )
                                        },
                                        onToggleHand: {
                                            if usesPlayerMatPreview { setPreviewToolsExpanded(isHandOpen) }
                                            handleHandToggle()
                                        },
                                        previewsGroupedBuildSupply: usesGroupedBuildSupplyPreview,
                                        buildSupplyVariant: activeBuildSupplyVariant,
                                        separatesBuildSupply: usesGatheredSupplyPreview,
                                        previewsSharedTray: usesSharedPropTrayPreview,
                                        previewsFlatMat: usesPlayerMatPreview,
                                        onTuckTools: { setPreviewToolsExpanded(false) }
                                    )
                                    .scaleEffect(physicalLayout.contentScale, anchor: .bottom)
                                        #endif
                                    }
                                }
                            }
                            .frame(
                                height: bottomTrayHeight,
                                alignment: .bottom
                            )
                            .frame(maxWidth: lowerRailWidth)
                            .padding(.horizontal, GameTheme.shellPadding)
                            .padding(
                                .bottom,
                                physicalLayout.bottomRailPadding
                            )
                            .allowsHitTesting(!showsBuildReference && !showsDevPurchase)
                            .accessibilityHidden(showsBuildReference || showsDevPurchase)
                            .zIndex(0.5)
                        }

                        if isPhysicalGameOver, let endScreen = screenModel.endScreen {
                            GameEndResultRailView(
                                model: endScreen,
                                onNewGame: viewModel.prepareNewGame,
                                onSettings: onSettingsTap
                            )
                                .frame(height: bottomTrayHeight)
                                .frame(maxWidth: lowerRailWidth)
                                .padding(.horizontal, GameTheme.shellPadding)
                                .padding(
                                    .bottom,
                                    physicalLayout.bottomRailPadding + GameTheme.inlineSpacing
                                )
                                .offset(y: GameTheme.inlineSpacing)
                                .zIndex(1)
                        }

#if DEBUG
                        if usesGatheredSupplyPreview, !isHandOpen, resolvedMode == .idle,
                           shellRoute == .none || shellRoute == .build {
                            GameGatheredBuildSupplyPreview(
                                items: screenModel.actionDock.buildShelfItems,
                                playerColor: physicalPlayerColor,
                                isOpen: shellRoute == .build,
                                motionPolicy: motionPolicy,
                                onToggle: {
                                    handleActionSelection(
                                        .build, currentMode: resolvedMode,
                                        availability: screenModel.modeAvailability,
                                        actionDock: screenModel.actionDock
                                    )
                                },
                                onSelect: handleBuildShelfSelection,
                                onOpenCosts: openBuildReference
                            )
                            .scaleEffect(physicalLayout.contentScale)
                            .frame(height: actionSurfaceHeight)
                            .frame(maxWidth: lowerRailWidth)
                            .padding(.horizontal, GameTheme.shellPadding)
                            .padding(.bottom, GameTheme.shellPadding + reservedTrayHeight)
                            .allowsHitTesting(!showsBuildReference && !showsDevPurchase)
                            .accessibilityHidden(showsBuildReference || showsDevPurchase)
                            .zIndex(0.75)
                        }
                        if usesPieceChooserPreview, isPhysicalSetup,
                           let setupPlacementModel, showsSetupChooserPreview {
                            GamePieceChooserPreview(
                                setup: setupPlacementModel, buildItems: [],
                                playerColor: physicalPlayerColor,
                                onSelect: { _ in showsSetupChooserPreview = true },
                                onOpenBuildCosts: {}
                            )
                            .scaleEffect(physicalLayout.contentScale)
                            .frame(height: actionSurfaceHeight)
                            .frame(maxWidth: lowerRailWidth)
                            .padding(.horizontal, GameTheme.shellPadding)
                            .padding(.bottom, GameTheme.shellPadding + reservedTrayHeight)
                            .zIndex(0.75)
                        }
                        if !isGameOver, isPhysicalGameplayTurn {
                            Rectangle()
                                .fill(Color.clear)
                                .frame(height: previewActionSurfaceHeight)
                                .frame(maxWidth: lowerRailWidth)
                                .contentShape(Rectangle())
                                .allowsHitTesting(false)
                                .padding(.horizontal, GameTheme.shellPadding)
                                .padding(
                                    .bottom,
                                    GameTheme.shellPadding + previewReservedTrayHeight
                                )
                                .accessibilityElement(children: .ignore)
                                .accessibilityIdentifier("uls.turn.actionWell")
                                .accessibilityLabel("Reserved turn action well")
                                .zIndex(0.6)

                        }
#endif

                        #if DEBUG
                        if usesSharedTablePreview, !isGameOver, hasForcedTableAction, !isActionablePhysicalDiscard {
                            HStack {
                                GameForcedBuildCostsButtonPreview(onOpen: openBuildReference)
                                Spacer(minLength: 0)
                            }
                            .frame(maxWidth: 316)
                            .padding(.horizontal, GameTheme.shellPadding)
                            .padding(.bottom, max(physicalLayout.bottomRailPadding, GameTheme.shellPadding + 2))
                            .allowsHitTesting(!isGameInfoOpen && !showsBuildReference && !showsDevPurchase)
                            .accessibilityHidden(isGameInfoOpen || showsBuildReference || showsDevPurchase)
                            .zIndex(0.75)
                        }
                        #endif

                        if !isGameOver,
                           !isPhysicalStartTurn,
                           !isPhysicalSetup,
                           (notPrimaryPlayerContext?.isWaitingForDiscard != true || usesSharedTablePreview) {
                            if isPhysicalDiscard && (!usesSharedTablePreview || isActionablePhysicalDiscard) {
                                GameDiscardComposerView(
                                    panel: projection.discardPanelModel,
                                    fallbackMessage: "Discard resolution is required.",
                                    selectedCountsByResource: selectedDiscardHandCounts,
                                    onAddResource: addDiscardResource,
                                    onRemoveResource: removeDiscardResource,
                                    onSubmit: {
                                        guard viewModel.handleDiscardFlowAction(discarded: discardDraft) else { return }
                                        discardDraft = .zero
                                        selectedBoardTarget = nil
                                    },
                                    previewsTableSelection: usesSharedTablePreview,
                                    onOpenBuildCosts: openBuildReference
                                )
                                .gameTutorialTarget(.discardSurface)
                                .scaleEffect(physicalLayout.contentScale)
                                .frame(height: physicalDiscardSurfaceHeight)
                                .frame(maxWidth: lowerRailWidth)
                                .padding(.horizontal, GameTheme.shellPadding)
                                .padding(.bottom, GameTheme.shellPadding + (usesSharedTablePreview ? 2 : 0))
                                .transition(.opacity)
                                .allowsHitTesting(!showsBuildReference && !showsDevPurchase)
                                .accessibilityHidden(showsBuildReference || showsDevPurchase)
                                .zIndex(0.75)
                            } else if isHandOpen || showsSharedTableHand {
                                let handSpread = GamePhysicalTurnActionSpreadView(
                                    content: .hand,
                                    hand: screenModel.handTray,
                                    ownedDevelopmentCards: screenModel.ownedDevCards,
                                    buildItems: screenModel.actionDock.buildShelfItems,
                                    devCardPanel: devCardPanelModel,
                                    canOpenDevCards: !hasForcedTableAction && !screenModel.ownedDevCards.isEmpty,
                                    playerColor: physicalPlayerColor,
                                    onSelectBuild: handleBuildShelfSelection,
                                    onOpenDevCards: {
                                        handleActionSelection(
                                            .devCards,
                                            currentMode: resolvedMode,
                                            availability: screenModel.modeAvailability,
                                            actionDock: screenModel.actionDock
                                        )
                                    },
                                    onSelectDevCard: handleDevCardSelection
                                )
                                Group {
                                    #if DEBUG
                                    if playerMatIsTucked {
                                        GameToolMatActionPreview(baseHeight: actionSurfaceHeight,
                                            putAwayLabel: "Put away cards", onPutAway: {
                                                setPreviewToolsExpanded(true)
                                                handleHandToggle()
                                            }) { handSpread }
                                    } else { handSpread }
                                    #else
                                    handSpread
                                    #endif
                                }
                                .scaleEffect(physicalLayout.contentScale)
                                .accessibilityIdentifier(usesSharedTablePreview ? "uls.preview.tableHand" : "uls.physicalProps.actionSpread")
                                .frame(height: previewActionSurfaceHeight)
                                .frame(maxWidth: lowerRailWidth)
                                .padding(.horizontal, GameTheme.shellPadding)
                                .padding(.bottom, GameTheme.shellPadding + previewReservedTrayHeight)
                                .transition(.opacity)
                                .allowsHitTesting(!showsBuildReference && !showsDevPurchase && !hasForcedTableAction)
                                .accessibilityHidden((showsBuildReference && !usesBuildBowlPreview) || showsDevPurchase)
                                .zIndex(0.75)
                            } else if shellRoute == .build, resolvedMode == .idle, !usesGatheredSupplyPreview, !usesBuildBowlPreview {
                                let buildSpread = GamePhysicalTurnActionSpreadView(
                                    content: .build,
                                    hand: screenModel.handTray,
                                    ownedDevelopmentCards: screenModel.ownedDevCards,
                                    buildItems: screenModel.actionDock.buildShelfItems,
                                    devCardPanel: devCardPanelModel,
                                    canOpenDevCards: false,
                                    playerColor: physicalPlayerColor,
                                    onSelectBuild: handleBuildShelfSelection,
                                    onOpenDevCards: {},
                                    onSelectDevCard: handleDevCardSelection,
                                    onOpenBuildCosts: openBuildReference
                                )
                                Group {
                                    #if DEBUG
                                    if playerMatIsTucked {
                                        GameToolMatActionPreview(baseHeight: actionSurfaceHeight,
                                            putAwayLabel: "Put away pieces", onPutAway: {
                                                setPreviewToolsExpanded(true)
                                                handleActionSelection(.build, currentMode: resolvedMode,
                                                    availability: screenModel.modeAvailability, actionDock: screenModel.actionDock)
                                            }) { buildSpread }
                                    } else if usesPieceChooserPreview {
                                        GamePieceChooserPreview(
                                            setup: nil,
                                            buildItems: screenModel.actionDock.buildShelfItems,
                                            playerColor: physicalPlayerColor,
                                            onSelect: handleBuildShelfSelection,
                                            onOpenBuildCosts: openBuildReference
                                        )
                                    } else { buildSpread }
                                    #else
                                    buildSpread
                                    #endif
                                }
                                .scaleEffect(physicalLayout.contentScale)
                                .frame(height: previewActionSurfaceHeight)
                                .frame(maxWidth: lowerRailWidth)
                                .padding(.horizontal, GameTheme.shellPadding)
                                .padding(.bottom, GameTheme.shellPadding + previewReservedTrayHeight)
                                .transition(.opacity)
                                .allowsHitTesting(!showsBuildReference && !showsDevPurchase)
                                .accessibilityHidden(showsBuildReference || showsDevPurchase)
                                .zIndex(0.75)
                            } else if shellRoute == .devCards, resolvedMode == .playDevCard {
                                GamePhysicalTurnActionSpreadView(
                                    content: .devCards,
                                    hand: screenModel.handTray,
                                    ownedDevelopmentCards: screenModel.ownedDevCards,
                                    buildItems: screenModel.actionDock.buildShelfItems,
                                    devCardPanel: devCardPanelModel,
                                    canOpenDevCards: true,
                                    playerColor: physicalPlayerColor,
                                    onSelectBuild: handleBuildShelfSelection,
                                    onOpenDevCards: {},
                                    onSelectDevCard: handleDevCardSelection
                                )
                                .scaleEffect(physicalLayout.contentScale)
                                .frame(height: actionSurfaceHeight)
                                .frame(maxWidth: lowerRailWidth)
                                .padding(.horizontal, GameTheme.shellPadding)
                                .padding(.bottom, GameTheme.shellPadding + reservedTrayHeight)
                                .transition(.opacity)
                                .allowsHitTesting(!showsBuildReference && !showsDevPurchase)
                                .accessibilityHidden(showsBuildReference || showsDevPurchase)
                                .zIndex(0.75)
                            } else if shellRoute == .devCards,
                                      resolvedMode == .devCardMonopoly
                                        || resolvedMode == .devCardYearOfPlenty {
                                GamePhysicalDevResourceSpreadView(
                                    bank: bankTrayModel,
                                    confirmTitle: devCardPanelModel?.confirmTitle,
                                    canConfirm: devCardPanelModel?.canConfirm ?? false,
                                    onSelectResource: {
                                        handleBankResourceSelection($0, mode: resolvedMode)
                                    },
                                    onConfirm: handleConfirmDevCardDraft
                                )
                                .scaleEffect(physicalLayout.contentScale)
                                .frame(height: actionSurfaceHeight)
                                .frame(maxWidth: lowerRailWidth)
                                .padding(.horizontal, GameTheme.shellPadding)
                                .padding(.bottom, GameTheme.shellPadding + reservedTrayHeight)
                                .transition(.opacity)
                                .allowsHitTesting(!showsBuildReference && !showsDevPurchase)
                                .accessibilityHidden(showsBuildReference || showsDevPurchase)
                                .zIndex(0.75)
                            }
                        }

                        if !isGameOver,
                           isPhysicalGameplayTurn,
                           shellRoute == .gameInfo {
                            ZStack {
                                GamePhysicalTurnPalette.focusVeil
                                    .opacity(0.8)
                                    .accessibilityHidden(true)

                                Group {
                                    if let details = selectedPlayerDetails {
                                        GamePlayerDetailsView(model: details, onClose: closePlayerDetails)
                                    } else {
                                GameTurnGameInfoView(
                                    model: screenModel.gameInfo,
                                    canClaimVictory: viewModel.canClaimVictoryInCurrentGame(),
                                    onClaimVictory: viewModel.claimVictoryInCurrentGame,
                                    canResendUpdate: viewModel.canResendCurrentGameUpdate(),
                                    onResendUpdate: viewModel.resendCurrentGameUpdate,
                                    canProposeDraw: viewModel.canProposeDrawInCurrentGame(),
                                    canVoteOnDraw: viewModel.canVoteOnDrawInCurrentGame(),
                                    canResign: viewModel.canResignCurrentGame(),
                                    canHostEnd: viewModel.canHostEndCurrentGame(),
                                    lifecycleUnavailableMessage: viewModel.currentGameLifecycleUnavailableMessage(),
                                    shouldOfferDrawBeforeHostEnd: viewModel.shouldOfferDrawBeforeEndingCurrentGame(),
                                    onPlayerRecordTap: onGamesTap,
                                    onPlayerTap: { openPlayerDetails($0, fromRoster: true) },
                                    onProposeDraw: viewModel.proposeDrawInCurrentGame,
                                    onVoteOnDraw: viewModel.voteOnDrawInCurrentGame,
                                    onResign: viewModel.resignCurrentGame,
                                    onHostEnd: viewModel.hostEndCurrentGame,
                                    onClose: handleGameInfoToggle
                                )
                                    }
                                }
                                .gameTutorialTarget(.gameInfo)
                                .frame(maxWidth: 346)
                                .padding(.horizontal, 20)
                            }
                            .frame(
                                width: shellSize.width,
                                height: shellSize.height + geometry.safeAreaInsets.bottom
                            )
                            .padding(.bottom, -geometry.safeAreaInsets.bottom)
                            .ignoresSafeArea(edges: .bottom)
                            .zIndex(3)
                        }

                        if !isGameOver,
                           isNormalPostRollTurn,
                           shellRoute == .endTurnConfirmation {
                            GameTurnEndConfirmationView(
                                onCancel: handleEndTurnConfirmationCancel,
                                onConfirm: handleEndTurnConfirmationConfirm
                            )
                            .gameTutorialTarget(.endTurnConfirmation)
                            .frame(height: actionSurfaceHeight)
                            .frame(maxWidth: lowerRailWidth)
                            .padding(.horizontal, GameTheme.shellPadding)
                            .padding(
                                .bottom,
                                GameTheme.shellPadding
                                    + reservedTrayHeight
                            )
                            .zIndex(1)
                        }

                        if preservesTradeHandPreview {
                            GamePhysicalTurnPalette.focusVeil
                                .opacity(0.8)
                                .frame(width: shellSize.width,
                                       height: shellSize.height + geometry.safeAreaInsets.bottom)
                                .padding(.bottom, -geometry.safeAreaInsets.bottom)
                                .ignoresSafeArea(edges: .bottom)
                                .accessibilityHidden(true)
                                .zIndex(2.5)
                        } else if showsPhysicalTradeRecipients, usesExpandedPhysicalTradeOverlay {
                            GamePhysicalTurnPalette.focusVeil
                                .frame(
                                    width: shellSize.width,
                                    height: shellSize.height + geometry.safeAreaInsets.bottom
                                )
                                .mask {
                                    GeometryReader { scrimGeometry in
                                        Rectangle()
                                            .fill(Color.white)
                                            .frame(
                                                width: scrimGeometry.size.width,
                                                height: max(
                                                    scrimGeometry.size.height - recipientScrimTopInset,
                                                    0
                                                )
                                            )
                                            .offset(y: recipientScrimTopInset)
                                    }
                                }
                                .padding(.bottom, -geometry.safeAreaInsets.bottom)
                                .ignoresSafeArea(edges: .bottom)
                                .accessibilityHidden(true)
                                .zIndex(2.5)
                        }

                        if !isGameOver, let pendingBannerText = projection.tradePanelModel?.pendingBannerText, shouldShowPendingTradeBanner {
                            GameTradePendingBannerView(text: pendingBannerText) {
                                openTradePanel()
                            }
                            .frame(maxWidth: lowerRailWidth)
                            .padding(.horizontal, GameTheme.shellPadding)
                            .padding(
                                .bottom,
                                tradePanelBottomPadding(
                                    isShelfPresented: isShelfPresented,
                                    shellLayout: shellLayout
                                )
                            )
                            .zIndex(2)
                        }

                        if !isGameOver,
                           let tradePanelModel = projection.tradePanelModel,
                           let tradeOverlayRoute = activeTradeRoute,
                           isTradePanelPresented {
                            GameTradeOverlayView(
                                route: tradeOverlayRoute,
                                panelModel: tradePanelModel,
                                bankChips: bankTrayModel.chips,
                                handChips: screenModel.handTray.chips,
                                recipientSummaries: screenModel.opponents,
                                tutorialScrollTarget: tutorialTradeTarget,
                                showsRecipients: $showsPhysicalTradeRecipients,
                                recipientScrimTopInset: recipientScrimTopInset,
                                composerTopInset: recipientScrimTopInset + physicalLayout.publicRailHeight + tabletopSectionSpacing,
                                composerBottomInset: physicalTradeBottomPadding
                                    + (preservesTradeHandPreview ? actionSurfaceHeight + 12 : 0),
                                preservesHand: preservesTradeHandPreview,
                                onClose: {
                                    closeTradePanel(resetDraft: true)
                                },
                                onChoosePlayerTrade: {
                                    startPlayerTradeDraft()
                                },
                                onChooseMaritimeTrade: {
                                    startMaritimeTrade()
                                },
                                onReplaceOffer: {
                                    startPlayerTradeDraft()
                                },
                                onStartCounterDraft: {
                                    startCounterTradeDraft(using: tradePanelModel)
                                },
                                onSendDraft: {
                                    submitTradeDraft()
                                },
                                onBackDraftStep: {
                                    stepBackTradeDraft()
                                },
                                onAddGiveResource: { resource in
                                    addGiveResource(resource)
                                },
                                onRemoveGiveResource: { resource in
                                    removeGiveResource(resource)
                                },
                                onAddWantResource: { resource in
                                    addWantResource(resource)
                                },
                                onRemoveWantResource: { resource in
                                    removeWantResource(resource)
                                },
                                onToggleRecipient: { playerID in
                                    toggleTradeRecipient(playerID)
                                },
                                onAcceptOffer: {
                                    guard viewModel.sendAcceptTradeResponse() else { return }
                                    closeTradePanel(resetDraft: true)
                                },
                                onDeclineOffer: {
                                    guard viewModel.sendDeclineTradeResponse() else { return }
                                    closeTradePanel(resetDraft: true)
                                },
                                onSendMaritimeTrade: { option in
                                    let give = GameResourceHandDraftTransform.resourceHand(from: option.give)
                                    let receive = GameResourceHandDraftTransform.resourceHand(from: option.receive)
                                    guard viewModel.publishMaritimeTrade(give: give, receive: receive) else { return }
                                    closeTradePanel(resetDraft: true)
                                }
                            )
                            .frame(
                                height: usesExpandedPhysicalTradeOverlay
                                    ? shellSize.height + geometry.safeAreaInsets.bottom
                                    : physicalTradeSurfaceHeight,
                                alignment: .top
                            )
                            .clipped()
                            .frame(
                                maxWidth: usesExpandedPhysicalTradeOverlay
                                    ? shellSize.width
                                    : lowerRailWidth
                            )
                            .padding(
                                .horizontal,
                                usesExpandedPhysicalTradeOverlay ? 0 : GameTheme.shellPadding
                            )
                            .padding(
                                .bottom,
                                usesExpandedPhysicalTradeOverlay
                                    ? -geometry.safeAreaInsets.bottom
                                    : physicalTradeBottomPadding
                            )
                            .zIndex(3)
                        }

                        if !isGameOver,
                           usesExpandedPhysicalTradeOverlay,
                           activeTradeRoute == .maritime || preservesTradeHandPreview {
                            GamePhysicalTurnActionSpreadView(
                                content: .hand,
                                hand: screenModel.handTray,
                                ownedDevelopmentCards: screenModel.ownedDevCards,
                                buildItems: screenModel.actionDock.buildShelfItems,
                                devCardPanel: devCardPanelModel,
                                canOpenDevCards: false,
                                playerColor: physicalPlayerColor,
                                onSelectBuild: handleBuildShelfSelection,
                                onOpenDevCards: {},
                                onSelectDevCard: handleDevCardSelection
                            )
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel("Resource hand")
                            .accessibilityValue("Shown in the normal turn position")
                            .accessibilityIdentifier(preservesTradeHandPreview
                                ? "uls.physicalTrade.persistentHandSpread"
                                : "uls.physicalTrade.maritimeHandSpread")
                            .scaleEffect(physicalLayout.contentScale)
                            .frame(height: actionSurfaceHeight)
                            .frame(maxWidth: lowerRailWidth)
                            .padding(.horizontal, GameTheme.shellPadding)
                            .padding(.bottom, GameTheme.shellPadding + reservedTrayHeight)
                            .allowsHitTesting(!preservesTradeHandPreview)
                            .zIndex(preservesTradeHandPreview ? 2 : 3.5)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

                    if designPreviewID != "preview-map-inspection", !isGameOver, isPhysicalStartTurn, physicalDiceRollResult == nil,
                       resolvedMode == .idle || resolvedMode == .playDevCard {
                        GamePreRollInspectionView(
                            devCardPanel: devCardPanelModel?.executableSelectionOnly(),
                            canPlayDevCards: screenModel.actionDock.primaryItems.contains {
                                $0.kind == .devCards && $0.isEnabled
                            },
                            canRoll: screenModel.actionDock.primaryItems.contains {
                                $0.kind == .roll && $0.isEnabled
                            },
                            contentScale: physicalLayout.contentScale,
                            isInspectingBoard: isInspectingPreRollBoard,
                            isDevChooserOpen: shellRoute == .devCards
                                && resolvedMode == .playDevCard,
                            onInspect: {
                                isInspectingPreRollBoard = true
                                viewModel.onRequestExpanded?()
                            },
                            onReturn: { isInspectingPreRollBoard = false },
                            onToggleDevCards: {
                                handleActionSelection(
                                    .devCards,
                                    currentMode: resolvedMode,
                                    availability: screenModel.modeAvailability,
                                    actionDock: screenModel.actionDock
                                )
                            },
                            onSelectDevCard: handleDevCardSelection,
                            onRoll: beginPhysicalDiceRoll
                        )
                        .frame(width: shellSize.width, height: shellSize.height)
                        .transition(.opacity)
                        .zIndex(4)
                    }

                    if isPhysicalStartTurn || physicalDiceRollResult != nil {
                        GamePhysicalDiceRollOverlayView(
                            result: physicalDiceRollResult,
                            skipsAnimations: preferences.skipsAnimations,
                            onComplete: completePhysicalDiceRoll
                        )
                        .frame(width: shellSize.width, height: shellSize.height)
                        .zIndex(physicalDiceRollResult == nil ? 3.9 : 5)
                        .allowsHitTesting(physicalDiceRollResult != nil)
                        .accessibilityHidden(physicalDiceRollResult == nil)
                    }

                    if !isGameOver, !designPreviewID.hasPrefix("preview-") {
                        if (showsBuildReference && !previewsPortraitReference) || showsDevPurchase {
                            ZStack(alignment: .bottom) {
                                Group {
                                    if showsBuildReference {
                                        GameBuildCostReferenceView(
                                            items: screenModel.actionDock.buildShelfItems, playerColor: physicalPlayerColor,
                                            canBuy: screenModel.canBuyDevCard, buyUnavailableReason: viewModel.devPurchaseUnavailableReason(),
                                            showsTutorialControls: buildReferenceHasTeaching,
                                            onBuild: handleBuildShelfSelection, onDev: handlePublicDevDeckPurchase,
                                            onClose: closeTableCard,
                                            onDisableTip: { preferences.setTip(.buildCosts, enabled: false) },
                                            onEnableTip: { preferences.setTip(.buildCosts, enabled: true) },
                                            onDisableAll: { preferences.tutorialPopupsEnabled = false; closeTableCard() })
                                    } else {
                                        GamePurchaseTutorialView(
                                            canBuy: screenModel.canBuyDevCard,
                                            unavailableReason: viewModel.devPurchaseUnavailableReason(),
                                            tutorialsEnabled: showsDevTeaching,
                                            onBuy: confirmPublicDevDeckPurchase,
                                            onClose: closeTableCard,
                                            onDisable: { preferences.tutorialPopupsEnabled = false; showsDevTeaching = false },
                                            onDisableTip: { preferences.setTip(.devPurchase, enabled: false) },
                                            onEnableTip: { preferences.setTip(.devPurchase, enabled: true) })
                                    }
                                }
                                .padding(.horizontal, 12)
                                .padding(.top, physicalLayout.topBarHeight + publicRailHeight + 20
                                    + (usesPlayerSeatsPreview ? 16 : 0))
                                .padding(.bottom, bottomTrayHeight + physicalLayout.bottomRailPadding + 12
                                    + (usesBuildBowlPreview && showsBuildReference ? actionSurfaceHeight + 12 : 0)
                                    + (usesPlayerDetailsPreview ? (UserDefaults.standard.bool(forKey: "uls.debug.sixPlayerRoster") ? 124 : 94) : (usesPlayerSeatsPreview ? (screenModel.gameInfo.players.count <= 3 ? 86 : 118) : (usesFloatingRosterPreview ? 24 : 0))))
                                .transition(motionPolicy.animatesSpatialMotion ? .move(edge: .bottom).combined(with: .opacity) : .opacity)
                            }
                            .frame(width: shellSize.width, height: shellSize.height)
                            .transition(motionPolicy.animatesSpatialMotion ? .move(edge: .bottom).combined(with: .opacity) : .opacity)
                            .zIndex(6)
                        } else if let purchasedDevKind,
                                  let panel = viewModel.devPurchaseTutorialPanel {
                            ZStack {
                                Color.black.opacity(0.3)
                                GameDevTimingTutorialView(panel: panel, kind: purchasedDevKind,
                                    onDismiss: { self.purchasedDevKind = nil },
                                    onDisableTutorialPopups: {
                                        preferences.tutorialPopupsEnabled = false
                                        self.purchasedDevKind = nil
                                    },
                                    onDisableTip: {
                                        preferences.setTip(.newCard(purchasedDevKind), enabled: false)
                                    },
                                    onEnableTip: { preferences.setTip(.newCard(purchasedDevKind), enabled: true) }).padding(12)
                            }.frame(width: shellSize.width, height: shellSize.height).zIndex(6)
                        }
                        if resolvedMode == .devCardRoadBuildingFirst || resolvedMode == .devCardRoadBuildingSecond {
                            VStack {
                                Spacer()
                                GameRoadBuildingControls(draft: roadDraft,
                                    onUndo: { reviseRoadDraft(undo: true) },
                                    onStartOver: { reviseRoadDraft(undo: false) },
                                    onCancel: dismissDevCardFlow,
                                    onConfirm: handleConfirmDevCardDraft,
                                    isSending: isSendingGameUpdate)
                                    .padding(.horizontal, 12)
                                    .padding(.bottom, hostBottomClearance)
                            }.frame(width: shellSize.width, height: shellSize.height).zIndex(3)
                        }
                    }

                    #if DEBUG
                    if designPreviewID.hasPrefix("preview-cost-"), previewTutorialPopupsEnabled {
                        GamePurchaseCostPreviewView(
                            screen: designPreviewID == "preview-cost-build" ? .build : designPreviewID == "preview-cost-dev" ? .devAvailable : .devUnavailable,
                            onDisableTutorialPopups: { previewTutorialPopupsEnabled = false }
                        )
                            .frame(width: shellSize.width, height: shellSize.height)
                            .zIndex(6)
                    } else if designPreviewID.hasPrefix("preview-dev-timing-"),
                              previewTutorialPopupsEnabled, !devTimingPreviewDismissed,
                              let panel = viewModel.makeDevCardPanelModel(mode: .playDevCard, draft: nil) {
                        GameDevTimingPreviewView(
                            panel: panel,
                            kind: designPreviewID.hasSuffix("-vp") ? .victoryPoint : .knight,
                            onDismiss: { devTimingPreviewDismissed = true },
                            onDisableTutorialPopups: { previewTutorialPopupsEnabled = false }
                        )
                        .frame(width: shellSize.width, height: shellSize.height)
                        .zIndex(6)
                    } else if designPreviewID == "preview-map-inspection" {
                        GameMapInspectionPreviewView(
                            devCardPanel: devCardPanelModel?.executableSelectionOnly(),
                            canPlayDevCards: screenModel.actionDock.primaryItems.contains { $0.kind == .devCards && $0.isEnabled },
                            canRoll: screenModel.actionDock.primaryItems.contains { $0.kind == .roll && $0.isEnabled },
                            contentScale: physicalLayout.contentScale
                        )
                        .frame(width: shellSize.width, height: shellSize.height)
                        .zIndex(6)
                    } else if designPreviewID == "preview-road-building" {
                        roadPreviewRail
                            .padding(.horizontal, 12)
                            .padding(.bottom, 8)
                            .frame(width: shellSize.width, height: shellSize.height, alignment: .bottom)
                            .zIndex(6)
                    } else if designPreviewID == "preview-lifecycle" {
                        ZStack {
                            GameTheme.felt.opacity(0.48).ignoresSafeArea()
                            GameLifecycleDesignPreviewView(isHost: true, onClose: {})
                                .frame(maxHeight: 440)
                                .padding(.horizontal, 20)
                        }
                        .frame(width: shellSize.width, height: shellSize.height)
                        .zIndex(6)
                    }
                    #endif

                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                #if DEBUG
                .overlayPreferenceValue(BuildReferenceAnchor.self) { anchor in
                    if previewsPortraitReference, let anchor {
                        GeometryReader { canvas in
                            GamePortraitReferencePreview(origin: canvas[anchor], size: canvas.size,
                                lifted: showsBuildReference, policy: motionPolicy,
                                items: screenModel.actionDock.buildShelfItems, playerColor: physicalPlayerColor,
                                onBuild: handleBuildShelfSelection, onDev: handlePublicDevDeckPurchase,
                                onClose: closeTableCard)
                        }
                        .allowsHitTesting(showsBuildReference)
                    }
                }
                #endif
                }
                #if DEBUG
                .overlay(alignment: .topLeading) {
                    Text("Motion")
                        .font(.system(size: 1))
                        .opacity(0.01)
                        .frame(width: 1, height: 1)
                        .accessibilityIdentifier("uls.tabletop.motionPolicy")
                        .accessibilityValue("reduceMotion=\(accessibilityReduceMotion);spatial=\(motionPolicy.animatesSpatialMotion)")
                        .allowsHitTesting(false)
                }
                #endif
                .coordinateSpace(.named(Self.displayCoordinateSpaceName))
        }
        return shell
        .onAppear {
            if shellRoute == .build, !usesBuildBowlPreview, !previewsPortraitReference, preferences.shouldShowTip(.buildCosts) { openBuildReference() }
            synchronizeMode(with: screenModel.modeAvailability)
            synchronizeBoardSelection(mode: resolvedMode)
            synchronizeHandTrayVisibility(for: resolvedMode)
            if notPrimaryPlayerContext != nil {
                isHandOpen = false
            }
            boardHintText = nil
            if !resolvedMode.isDevCardMode {
                devCardDraft = nil
            }
        }
        .task(id: devTeachingRequest) {
            guard preferences.claimDevPurchaseTeaching(context: devTeachingRequest.context,
                canBuy: devTeachingRequest.canBuy, isBusy: devTeachingRequest.isBusy) else { return }
            withAnimation(motionPolicy.resolvedAnimation()) {
                showsDevTeaching = true
                showsDevPurchase = true
            }
        }
        .animation(motionPolicy.resolvedAnimation(), value: showsBuildReference)
        .animation(motionPolicy.resolvedAnimation(), value: showsDevPurchase)
        .onReceive(viewModel.$isSendingGameUpdate.removeDuplicates()) { isSendingGameUpdate = $0 }
        .onReceive(viewModel.$devPurchaseTutorialToken.dropFirst()) { _ in
            showsDevPurchase = false
            if let kind = viewModel.devPurchaseTutorialKind, preferences.shouldShowTip(.newCard(kind)) {
                purchasedDevKind = kind
            } else {
                purchasedDevKind = nil
            }
        }
        .onReceive(viewModel.$gameplayShellProjection.removeDuplicates()) { projection in
            if shellProjection.gameId != projection.gameId || shellProjection.stateHash != projection.stateHash {
                isInspectingPreRollBoard = false
            }
            let draftContextChanged = shellProjection.gameId != projection.gameId
                || shellProjection.stateHash != projection.stateHash
                || shellProjection.gameScreenModel.handTray != projection.gameScreenModel.handTray
            if roadSubmissionHash == nil, projection.stateHash != shellProjection.stateHash,
               case .roadBuilding = devCardDraft {
                devCardDraft = .roadBuilding(firstEdgeID: nil, secondEdgeID: nil)
                currentMode = .devCardRoadBuildingFirst
                clearBoardSelection()
            }
            if let anchor = roadSubmissionHash, projection.stateHash != anchor {
                roadSubmissionHash = nil
                dismissDevCardFlow()
            }
            shellProjection = projection
            synchronizeNormalTurnContext(with: projection)
            synchronizeTradeOverlay(with: projection, draftContextChanged: draftContextChanged)
            synchronizeDiscardDraft(with: projection.discardPanelModel)
        }
        .onChange(of: screenModel.modeAvailability) { _, availability in
            synchronizeMode(with: availability)
            reconcileNormalTurnRoute(with: projection)
        }
        .onChange(of: notPrimaryPlayerContext) { _, newContext in
            guard newContext != nil else { return }
            isHandOpen = false
            shellRoute = .none
            clearBoardSelection()
        }
        .onChange(of: viewModel.gameShellResetToken) { _, _ in
            resetLocalShellInteractionState()
            currentMode = initialModeOnReset
            shellRoute = initialRouteOnReset
            if initialRouteOnReset != .none {
                isHandOpen = false
            }
        }
        .onChange(of: resolvedMode) { _, newMode in
            if newMode != .idle && newMode != .playDevCard { isInspectingPreRollBoard = false }
            handleResolvedModeChange(newMode)
        }
        .onChange(of: preferences.tutorialPopupsEnabled) { _, enabled in
            if !enabled {
                if buildReferenceHasTeaching { showsBuildReference = false }
                buildReferenceHasTeaching = false
                showsDevTeaching = false
                purchasedDevKind = nil
            }
        }
        .onChange(of: shellRoute) { _, newRoute in
            if newRoute != .gameInfo { selectedPlayerID = nil }
            if usesBuildBowlPreview && newRoute == .none { isHandOpen = true }
            if newRoute == .build, !usesBuildBowlPreview, !previewsPortraitReference, preferences.shouldShowTip(.buildCosts) { openBuildReference() }
            if newRoute != .build { showsBuildReference = false }
            NotificationCenter.default.post(
                name: .gameBoardPanelOcclusionChanged,
                object: nil,
                userInfo: [
                    "height": newRoute == .gameInfo
                        ? GameTurnGameInfoView.boardClearanceHeight
                        : CGFloat.zero
                ]
            )
        }
        .onChange(of: screenModel.boardRenderModel) { _, _ in
            synchronizeBoardSelection(mode: resolvedMode)
        }
        .onDisappear {
            NotificationCenter.default.post(
                name: .gameBoardPanelOcclusionChanged,
                object: nil,
                userInfo: ["height": CGFloat.zero]
            )
        }
        .transaction { transaction in
            if preferences.skipsAnimations {
                transaction.disablesAnimations = true
                transaction.animation = nil
            }
        }
    }

    private var motionPolicy: GameMotionPolicy {
        GameMotionPolicy(
            skipsAnimations: preferences.skipsAnimations,
            reducesMotion: accessibilityReduceMotion
        )
    }

    private func handleResolvedModeChange(_ newMode: GameMode) {
        if !GameBoardCommitCoordinator.handles(mode: newMode) {
            boardCommitDraft = nil
        }
        boardHintText = nil
        synchronizeBoardSelection(mode: newMode)
        if !newMode.isDevCardMode {
            devCardDraft = nil
        }
        if newMode != .discard {
            discardDraft = .zero
        }
        if newMode.isForcedBoardMode {
            shellRoute = .none
        }
        synchronizeHandTrayVisibility(for: newMode)
    }

    private func updatePhysicalBoardCentering(
        boardFrame: CGRect,
        displayFrame: CGRect,
        layout: GamePhysicalTurnLayout
    ) {
        guard boardFrame.height > 0 else { return }
        physicalBoardMeasuredFrame = boardFrame
        let correction = layout.boardCenteringCorrection(
            boardGlobalFrame: boardFrame,
            displayGlobalFrame: displayFrame
        )
        let resolvedOffset = min(max(correction, -48), 48)
        guard abs(resolvedOffset - physicalBoardCenteringOffset) > (1.0 / 3.0) else {
            return
        }
        physicalBoardCenteringOffset = resolvedOffset
    }

    private func shouldUseExpandedPhysicalTradeOverlay(
        route: GameTradeOverlayRoute?
    ) -> Bool {
        switch route {
        case .playerDraft, .maritime:
            return true
        case .liveOffer:
            return usesIncomingTradePreview
        case .chooser, nil:
            return false
        }
    }

    private func selectedBoardModel(
        screenModel: GameScreenModel,
        mode: GameMode
    ) -> GameBoardPlaceholderModel {
        guard mode != .idle else {
            return screenModel.board
        }

        return GameBoardPlaceholderModel(
            title: mode.title,
            subtitle: mode == .setup
                ? (shellProjection.setupGuidanceText ?? mode.subtitle)
                : mode.subtitle
        )
    }

    private func tabletopCommandTitle(
        mode: GameMode,
        statusLine: GameShellStatusLine,
        overlayModel: GameBoardOverlayModel
    ) -> String {
        switch mode {
        case .setup:
            if !overlayModel.legalNodeIDs.isEmpty {
                return "Place settlement"
            }
            if !overlayModel.legalEdgeIDs.isEmpty {
                return "Place road"
            }
            return "Finish setup"
        case .buildRoad, .devCardRoadBuildingFirst, .devCardRoadBuildingSecond:
            return "Place road"
        case .buildSettlement:
            return "Place settlement"
        case .buildCity:
            return "Upgrade city"
        case .robberMove, .devCardKnightMove:
            return "Move robber"
        case .robberVictim, .devCardKnightVictim:
            return "Choose player"
        case .discard:
            return "Discard cards"
        case .trade:
            return "Trade cards"
        case .playDevCard,
             .devCardMonopoly,
             .devCardYearOfPlenty:
            return "Choose a Dev Card"
        case .idle:
            return statusLine.title
        }
    }

    private func tabletopProgressIndex(
        mode: GameMode,
        overlayModel: GameBoardOverlayModel
    ) -> Int? {
        guard mode == .setup else {
            return nil
        }

        if !overlayModel.legalNodeIDs.isEmpty {
            return 0
        }
        if !overlayModel.legalEdgeIDs.isEmpty {
            return 1
        }
        return 2
    }

    private func resolvedBoardHintText(
        mode: GameMode,
        overlayModel: GameBoardOverlayModel
    ) -> String? {
        if let boardCommitDraft {
            return boardCommitDraft.hintText
        }

        if let selectedTarget = overlayModel.selectedTarget {
            return selectedTarget.selectionLabel(for: mode)
        }

        if let boardHintText {
            return boardHintText
        }

        switch mode {
        case .setup:
            if !overlayModel.legalNodeIDs.isEmpty {
                return "Tap node"
            }
            if !overlayModel.legalEdgeIDs.isEmpty {
                return "Tap road"
            }
            return "Continue setup"
        case .buildRoad:
            return "Tap road"
        case .buildSettlement:
            return "Tap node"
        case .buildCity:
            return "Tap city"
        case .robberMove, .devCardKnightMove:
            return "Tap tile"
        case .robberVictim, .devCardKnightVictim:
            return "Pick victim"
        case .devCardRoadBuildingFirst:
            return "Tap road"
        case .devCardRoadBuildingSecond:
            return "Pick 2nd road"
        case .idle, .trade, .playDevCard, .devCardMonopoly, .devCardYearOfPlenty, .discard:
            return nil
        }
    }

    private func handleActionSelection(
        _ actionKind: GameActionDockItem.Kind,
        currentMode: GameMode,
        availability: GameModeAvailability,
        actionDock: GameActionDockModel
    ) {
        if actionKind == .endTurn, viewModel.isNormalPostRollActiveTurn {
            clearBoardSelection()
            isHandOpen = false
            self.currentMode = .idle
            devCardDraft = nil
            shellRoute = shellRoute == .endTurnConfirmation
                ? .none
                : .endTurnConfirmation
            return
        }

        if actionKind == .roll || actionKind == .endTurn {
            clearBoardSelection()
        }

        if viewModel.publishTurnState(for: actionKind) {
            self.currentMode = .idle
            self.shellRoute = .none
            clearBoardSelection()
            self.devCardDraft = nil
            return
        }

        clearBoardSelection()
        switch actionKind {
        case .build:
            isHandOpen = false
            guard !actionDock.buildShelfItems.isEmpty else {
                self.currentMode = .idle
                self.shellRoute = .none
                self.devCardDraft = nil
                return
            }

            if shellRoute == .build {
                self.currentMode = .idle
                self.shellRoute = .none
                self.devCardDraft = nil
            } else {
                self.currentMode = .idle
                self.shellRoute = .build
                self.devCardDraft = nil
            }
        case .devCards:
            isHandOpen = false
            if shellRoute == .devCards {
                dismissDevCardFlow()
                return
            }
            let nextMode = GameModeResolver.nextMode(
                for: actionKind,
                currentMode: currentMode,
                availability: availability
            )
            self.currentMode = nextMode
            self.devCardDraft = nil
            self.shellRoute = nextMode.isDevCardMode ? .devCards : .none
        case .trade:
            isHandOpen = false
            if case .trade = shellRoute {
                closeTradePanel(resetDraft: true)
            } else {
                openTradePanel()
            }
        case .roll, .endTurn:
            self.currentMode = .idle
            self.shellRoute = .none
            self.devCardDraft = nil
        }
    }

    private func beginPhysicalDiceRoll() {
        guard physicalDiceRollResult == nil else { return }
        clearBoardSelection()
        guard let result = viewModel.previewDiceRoll() else { return }
        currentMode = .idle
        shellRoute = .none
        devCardDraft = nil
        physicalDiceCompletionGate = GameDiceRollCompletionGate()
        physicalDiceRollResult = result

        Task { @MainActor in
            await Task.yield()
            guard physicalDiceRollResult == result else { return }
            guard viewModel.publishDiceRoll() == result else {
                physicalDiceRollResult = nil
                return
            }
            if preferences.skipsAnimations {
                completePhysicalDiceRoll()
            }
        }
    }

    private func completePhysicalDiceRoll() {
        physicalDiceCompletionGate.complete {
            physicalDiceRollResult = nil
        }
    }

    private func handleHandToggle() {
        if viewModel.isNormalPostRollActiveTurn {
            if isHandOpen {
                withAnimation(motionPolicy.resolvedAnimation(GameTheme.quickAnimation)) {
                    isHandOpen = false
                }
                clearBoardSelection()
                return
            }

            if case .trade = shellRoute {
                closeTradePanel(resetDraft: true)
            } else {
                currentMode = .idle
                shellRoute = .none
                devCardDraft = nil
                clearBoardSelection()
            }

            withAnimation(motionPolicy.resolvedAnimation(GameTheme.quickAnimation)) {
                isHandOpen = true
            }
            return
        }

        withAnimation(motionPolicy.resolvedAnimation(GameTheme.quickAnimation)) {
            isHandOpen.toggle()
        }
        clearBoardSelection()
    }

    private func handleGameInfoToggle() {
        closeTableCard()
        if shellRoute == .gameInfo {
            GameBoardPanelOcclusionController.setHeight(0)
            NotificationCenter.default.post(
                name: .gameBoardPanelOcclusionChanged,
                object: nil,
                userInfo: ["height": CGFloat.zero]
            )
            shellRoute = .none
        } else {
            if case .trade = shellRoute {
                closeTradePanel(resetDraft: true)
            }
            currentMode = .idle
            devCardDraft = nil
            isHandOpen = false
            GameBoardPanelOcclusionController.setHeight(
                GameTurnGameInfoView.boardClearanceHeight
            )
            NotificationCenter.default.post(
                name: .gameBoardPanelOcclusionChanged,
                object: nil,
                userInfo: ["height": GameTurnGameInfoView.boardClearanceHeight]
            )
            shellRoute = .gameInfo
        }
        clearBoardSelection()
    }

    private func handlePublicDevDeckPurchase() {
        #if DEBUG
        if designPreviewID.hasPrefix("preview-cost-") { return }
        #endif
        purchasedDevKind = nil
        showsBuildReference = false
        shellRoute = .none
        showsDevTeaching = preferences.shouldShowTip(.devPurchase)
        // A manually opened eligible tip counts for this turn too; closing it must not summon it again.
        _ = preferences.claimDevPurchaseTeaching(context: shellProjection.devPurchaseTeachingContext,
            canBuy: shellProjection.gameScreenModel.canBuyDevCard, isBusy: false)
        showsDevPurchase = true
    }

    private var previewsPortraitReference: Bool {
        #if DEBUG
        UserDefaults.standard.bool(forKey: "uls.debug.portraitReference")
        #else
        false
        #endif
    }

    private func openBuildReference() {
        buildReferenceHasTeaching = !previewsPortraitReference && preferences.shouldShowTip(.buildCosts)
        showsBuildReference = true
    }

    private func closeTableCard() {
        showsBuildReference = false
        showsDevPurchase = false
        showsDevTeaching = false
    }

    private var devTeachingRequest: GameDevTeachingRequest {
        GameDevTeachingRequest(context: shellProjection.devPurchaseTeachingContext,
            canBuy: shellProjection.gameScreenModel.canBuyDevCard && preferences.shouldShowTip(.devPurchase),
            isBusy: isUtilityPresented || tutorialHeaderTitle != nil || designPreviewID.hasPrefix("preview-")
                || currentMode != .idle || shellRoute != .none || physicalDiceRollResult != nil
                || showsDevPurchase || showsBuildReference || purchasedDevKind != nil || isSendingGameUpdate)
    }

    private func confirmPublicDevDeckPurchase() {
        guard viewModel.handleDevCardAction(.buyDevCard) else { return }
        // The accepted local handoff emits the private tutorial event.
        currentMode = .idle
        shellRoute = .none
        isHandOpen = true
        devCardDraft = nil
        clearBoardSelection()
    }

    private func handleEndTurnConfirmationCancel() {
        shellRoute = .none
        clearBoardSelection()
    }

    private func handleEndTurnConfirmationConfirm() {
        guard viewModel.publishTurnState(for: .endTurn) else { return }
        currentMode = .idle
        shellRoute = .none
        isHandOpen = true
        devCardDraft = nil
        clearBoardSelection()
    }

    private func openTradePanel() {
        guard shellProjection.tradePanelModel != nil else {
            return
        }

        currentMode = .idle
        devCardDraft = nil
        if shellProjection.tradePanelModel?.activeOffer != nil {
            shellRoute = .trade(.liveOffer)
        } else {
            shellRoute = .trade(.chooser)
        }
        clearBoardSelection()
    }

    private func closeTradePanel(resetDraft: Bool) {
        currentMode = .idle
        showsPhysicalTradeRecipients = false
        if resetDraft {
            shellRoute = .none
        }
        clearBoardSelection()
    }

    private func startPlayerTradeDraft() {
        showsPhysicalTradeRecipients = false
        shellRoute = .trade(.playerDraft(
            GameTradeDraft(
                kind: .offer,
                give: .zero,
                receive: .zero,
                recipients: []
            )
        ))
        clearBoardSelection()
    }

    private func startCounterTradeDraft(using panelModel: GameTradePanelModel) {
        guard let offer = panelModel.activeOffer else {
            return
        }

        shellRoute = .trade(.playerDraft(
            GameTradeDraft(
                kind: .counter(originalProposerID: offer.proposerPlayerID),
                give: .zero,
                receive: .zero,
                recipients: [offer.proposerPlayerID]
            )
        ))
        clearBoardSelection()
    }

    private func startMaritimeTrade() {
        showsPhysicalTradeRecipients = false
        shellRoute = .trade(.maritime)
        clearBoardSelection()
    }

    private func stepBackTradeDraft() {
        switch shellRoute.tradeOverlayRoute {
        case .chooser, nil:
            closeTradePanel(resetDraft: true)
        case .maritime:
            shellRoute = .trade(.chooser)
        case .playerDraft:
            closeTradePanel(resetDraft: true)
        case .liveOffer:
            closeTradePanel(resetDraft: true)
        }
        clearBoardSelection()
    }

    private func submitTradeDraft() {
        guard case let .trade(.playerDraft(draft)) = shellRoute else {
            return
        }

        let didSend: Bool
        switch draft.kind {
        case .offer:
            didSend = viewModel.publishTradeOffer(
                give: draft.give,
                receive: draft.receive,
                targetPlayers: draft.recipients
            )
        case .counter:
            didSend = viewModel.sendCounterTradeResponse(
                give: draft.give,
                receive: draft.receive
            )
        }

        guard didSend else {
            return
        }

        if viewModel.isNormalPostRollActiveTurn {
            shellRoute = .trade(.liveOffer)
            isHandOpen = false
        } else {
            closeTradePanel(resetDraft: true)
        }
        selectedBoardTarget = nil
    }

    private func addGiveResource(_ resource: ResourceV1) {
        guard case let .trade(.playerDraft(draft)) = shellRoute else {
            return
        }
        let available = GameResourceHandDraftTransform.resourceCount(
            resource,
            in: shellProjection.gameScreenModel.handTray.chips
        )
        let selected = GameResourceHandDraftTransform.resourceCount(resource, in: draft.give)
        guard selected < available else {
            return
        }

        mutateTradeDraft { draft in
            draft.give = GameResourceHandDraftTransform.updating(
                resource: resource,
                in: draft.give,
                delta: 1
            )
        }
    }

    private func removeGiveResource(_ resource: ResourceV1) {
        mutateTradeDraft { draft in
            draft.give = GameResourceHandDraftTransform.updating(
                resource: resource,
                in: draft.give,
                delta: -1
            )
        }
    }

    private func addWantResource(_ resource: ResourceV1) {
        mutateTradeDraft { draft in
            draft.receive = GameResourceHandDraftTransform.updating(
                resource: resource,
                in: draft.receive,
                delta: 1
            )
        }
    }

    private func removeWantResource(_ resource: ResourceV1) {
        mutateTradeDraft { draft in
            draft.receive = GameResourceHandDraftTransform.updating(
                resource: resource,
                in: draft.receive,
                delta: -1
            )
        }
    }

    private func mutateTradeDraft(_ mutate: (inout GameTradeDraft) -> Void) {
        guard case let .trade(.playerDraft(draft)) = shellRoute else {
            return
        }

        var nextDraft = draft
        mutate(&nextDraft)
        shellRoute = .trade(.playerDraft(nextDraft))
    }

    private func toggleTradeRecipient(_ playerID: String) {
        mutateTradeDraft { draft in
            draft = GameResourceHandDraftTransform.togglingRecipient(playerID, in: draft)
        }
    }

    private func addDiscardResource(_ resource: ResourceV1) {
        guard let discardChoice = discardSelectionAction(from: shellProjection.discardPanelModel) else {
            return
        }

        let available = GameResourceHandDraftTransform.resourceCount(
            resource,
            in: discardChoice.availableHand
        )
        let selected = GameResourceHandDraftTransform.resourceCount(resource, in: discardDraft)
        guard selected < available, discardDraft.totalCount < discardChoice.requiredCount else {
            return
        }

        discardDraft = GameResourceHandDraftTransform.updating(
            resource: resource,
            in: discardDraft,
            delta: 1
        )
    }

    private func removeDiscardResource(_ resource: ResourceV1) {
        discardDraft = GameResourceHandDraftTransform.updating(
            resource: resource,
            in: discardDraft,
            delta: -1
        )
    }

    private func discardSelectionAction(
        from panel: GameDiscardPanelModel?
    ) -> (requiredCount: Int, availableHand: [GameHandChip])? {
        guard let panel else {
            return nil
        }

        switch panel.action {
        case let .publishDiscard(requiredCount, availableHand):
            return (requiredCount, availableHand)
        case .none:
            return nil
        }
    }

    private func synchronizeDiscardDraft(with panel: GameDiscardPanelModel?) {
        guard let discardChoice = discardSelectionAction(from: panel) else {
            discardDraft = .zero
            return
        }

        discardDraft = GameResourceHandDraftTransform.sanitizingDiscardDraft(
            discardDraft,
            requiredCount: discardChoice.requiredCount,
            availableHand: discardChoice.availableHand
        )
    }

    private func synchronizeTradeOverlay(with projection: GameShellProjection, draftContextChanged: Bool) {
        guard case let .trade(route) = shellRoute else { return }
        let reconciled = route.reconciled(
            hasTradePanel: projection.tradePanelModel != nil,
            hasOffer: projection.tradePanelModel?.activeOffer != nil,
            draftContextChanged: draftContextChanged
        )
        if reconciled != route { showsPhysicalTradeRecipients = false }
        shellRoute = reconciled.map { .trade($0) } ?? .none
    }

    private func resolvedBoardHintBottomInset(
        isShelfPresented: Bool,
        isTradePanelPresented: Bool,
        shouldShowPendingTradeBanner: Bool,
        shellLayout: GameShellLayoutMetrics,
        tradePanelHeight: CGFloat
    ) -> CGFloat {
        if isTradePanelPresented {
            let baseInset = isShelfPresented
                ? shellLayout.overlayShelf.overlapIntoBoardHeight
                : 0
            return baseInset + tradePanelHeight + GameTradeOverlayLayout.verticalSpacing + 12
        }

        if shouldShowPendingTradeBanner {
            let baseInset = isShelfPresented
                ? shellLayout.overlayShelf.overlapIntoBoardHeight
                : 0
            return max(baseInset + GameTradeOverlayLayout.bannerHeight + GameTradeOverlayLayout.verticalSpacing + 8, 18)
        }

        return isShelfPresented
            ? shellLayout.overlayShelf.overlapIntoBoardHeight + 12
            : 18
    }

    private func visibleBoardHeight(
        layout: GameShellLayoutMetrics,
        bottomTrayHeight: CGFloat
    ) -> CGFloat {
        let additionalTrayHeight = max(bottomTrayHeight - layout.trayHeight, 0)
        return max(layout.boardHeight - additionalTrayHeight, 0)
    }

    private func tradePanelBottomPadding(
        isShelfPresented: Bool,
        shellLayout: GameShellLayoutMetrics
    ) -> CGFloat {
        let shelfOffset = isShelfPresented
            ? shellLayout.trayHeight + shellLayout.overlayShelf.overlapIntoBoardHeight
            : shellLayout.trayHeight
        return GameTheme.shellPadding + shelfOffset + GameTradeOverlayLayout.verticalSpacing
    }

    private func handleBuildShelfSelection(_ buildKind: GameBuildShelfItem.Kind) {
        if usesBuildBowlPreview { isHandOpen = false }
        showsBuildReference = false
        shellRoute = .build
        switch buildKind {
        case .buildRoad:
            currentMode = .buildRoad
            clearBoardSelection()
            devCardDraft = nil
        case .buildSettlement:
            currentMode = .buildSettlement
            clearBoardSelection()
            devCardDraft = nil
        case .buildCity:
            currentMode = .buildCity
            clearBoardSelection()
            devCardDraft = nil
        }
    }

    private func synchronizeMode(with availability: GameModeAvailability) {
        let normalizedMode = GameModeResolver.normalized(
            currentMode: currentMode,
            availability: availability
        )
        guard normalizedMode != currentMode else {
            return
        }

        currentMode = normalizedMode
    }

    private func synchronizeNormalTurnContext(with projection: GameShellProjection) {
        let nextSnapshot = GameNormalTurnContextSnapshot(
            projection: projection,
            isLocalActivePostRoll: viewModel.isNormalPostRollActiveTurn
        )
        let transition = GameNormalTurnInteractionResolver.transition(
            from: normalTurnContextSnapshot,
            to: nextSnapshot
        )
        normalTurnContextSnapshot = nextSnapshot

        switch transition {
        case .entered, .replaced:
            resetLocalShellInteractionState()
        case .left:
            resetLocalShellInteractionState()
        case .updated:
            reconcileNormalTurnRoute(with: projection)
        case .inactive:
            break
        }
    }

    private func reconcileNormalTurnRoute(with projection: GameShellProjection) {
        guard viewModel.isNormalPostRollActiveTurn else {
            return
        }

        let normalizedRoute = GameNormalTurnInteractionResolver.normalizedRoute(
            shellRoute,
            availability: GameNormalTurnRouteAvailability(
                screenModel: projection.gameScreenModel,
                hasTradePanel: projection.tradePanelModel != nil
            )
        )
        guard normalizedRoute != shellRoute else {
            return
        }

        shellRoute = normalizedRoute
        currentMode = .idle
        devCardDraft = nil
        isHandOpen = false
        clearBoardSelection()
    }

    private func handleCancelBoardCommit(
        isNormalPostRollTurn: Bool,
        mode: GameMode
    ) {
        clearBoardSelection()
        guard isNormalPostRollTurn, mode.buildShelfKind != nil else {
            return
        }

        currentMode = .idle
        shellRoute = .build
        devCardDraft = nil
        isHandOpen = false
    }

    private func synchronizeHandTrayVisibility(for mode: GameMode) {
        guard mode.prefersCollapsedHandTray else {
            return
        }

        isHandOpen = false
    }

    private func resetLocalShellInteractionState() {
        isInspectingPreRollBoard = false
        showsBuildReference = false
        showsDevTeaching = false
        showsDevPurchase = false
        purchasedDevKind = nil
        roadSubmissionHash = nil
        currentMode = .idle
        selectedBoardTarget = nil
        boardCommitDraft = nil
        boardHintText = nil
        discardDraft = .zero
        devCardDraft = nil
        shellRoute = .none
        isHandOpen = true
        physicalBankCountsRevealed = false
    }

    private func normalizedBoardTarget(
        for target: GameBoardTarget,
        mode: GameMode
    ) -> GameBoardTarget? {
        viewModel.makeBoardOverlayModel(
            mode: mode,
            devCardDraft: devCardDraft,
            selectedTarget: target
        ).selectedTarget
    }

    private func handleDevCardSelection(_ action: GameDevCardActionKind) {
        clearBoardSelection()
        shellRoute = .devCards
        switch action {
        case .buyDevCard, .revealVictoryPoint:
            guard viewModel.handleDevCardAction(action) else { return }
            dismissDevCardFlow()
        case .playKnight:
            devCardDraft = .knight(tileID: nil, victimPlayer: nil)
            currentMode = .devCardKnightMove
        case .playMonopoly:
            devCardDraft = .monopoly(resource: nil)
            currentMode = .devCardMonopoly
        case .playYearOfPlenty:
            devCardDraft = .yearOfPlenty(first: nil, second: nil)
            currentMode = .devCardYearOfPlenty
        case .playRoadBuilding:
            devCardDraft = .roadBuilding(firstEdgeID: nil, secondEdgeID: nil)
            currentMode = .devCardRoadBuildingFirst
        }
    }

    private func handleConfirmDevCardDraft() {
        guard let devCardDraft else {
            return
        }
        let isRoad: Bool
        if case .roadBuilding = devCardDraft { isRoad = true } else { isRoad = false }
        if isRoad { roadSubmissionHash = shellProjection.stateHash }
        guard viewModel.publishDevCardDraft(devCardDraft) else {
            roadSubmissionHash = nil
            return
        }
        if !isRoad { dismissDevCardFlow() }
    }

    private func handleBankResourceSelection(_ resource: ResourceV1, mode: GameMode) {
        guard mode.isDevCardMode else {
            return
        }

        switch devCardDraft {
        case .monopoly:
            devCardDraft = .monopoly(resource: resource)
        case let .yearOfPlenty(first, second):
            if first == nil {
                devCardDraft = .yearOfPlenty(first: resource, second: nil)
            } else if second == nil {
                devCardDraft = .yearOfPlenty(first: first, second: resource)
            } else {
                devCardDraft = .yearOfPlenty(first: first, second: resource)
            }
        default:
            break
        }
        boardHintText = nil
    }

    private func resetDevCardDraft() {
        devCardDraft = nil
        currentMode = .playDevCard
        shellRoute = .devCards
        clearBoardSelection()
    }

    private func dismissDevCardFlow() {
        roadSubmissionHash = nil
        devCardDraft = nil
        currentMode = .idle
        shellRoute = .none
        clearBoardSelection()
    }

    private func handleBoardTap(_ target: GameBoardTarget, mode: GameMode, tapCount: Int = 1) {
        guard !viewModel.isSendingGameUpdate else { return }
        let normalizedTarget = normalizedBoardTarget(for: target, mode: mode)

        switch mode {
        case .setup, .buildRoad, .buildSettlement, .buildCity:
            guard let decision = GameBoardCommitCoordinator.decision(
                existingDraft: boardCommitDraft,
                normalizedTarget: normalizedTarget,
                mode: mode,
                tapCount: tapCount
            ) else {
                clearBoardSelection()
                return
            }

            switch decision {
            case let .invalid(hint):
                boardHintText = hint
            case let .selected(draft):
                boardCommitDraft = draft
                selectedBoardTarget = draft.target
                boardHintText = draft.hintText
            case let .confirm(draft):
                publishBoardCommitDraft(draft)
            }
        case .robberMove, .robberVictim:
            guard let normalizedTarget else {
                boardHintText = failureHint(for: mode)
                return
            }
            if viewModel.publishTurnState(for: normalizedTarget, mode: mode) {
                currentMode = .idle
                shellRoute = .none
                clearBoardSelection()
            } else {
                selectedBoardTarget = normalizedTarget
                boardHintText = normalizedTarget.selectionLabel(for: mode)
            }
        case .devCardKnightMove:
            guard case let .tile(tileID)? = normalizedTarget else {
                boardHintText = failureHint(for: mode)
                return
            }
            let victims = viewModel.legalKnightVictims(for: tileID)
            if victims.count <= 1 {
                if viewModel.publishDevCardDraft(.knight(tileID: tileID, victimPlayer: victims.first)) {
                    dismissDevCardFlow()
                } else {
                    selectedBoardTarget = normalizedTarget
                    boardHintText = normalizedTarget?.selectionLabel(for: mode)
                }
            } else {
                devCardDraft = .knight(tileID: tileID, victimPlayer: nil)
                currentMode = .devCardKnightVictim
                selectedBoardTarget = nil
                boardHintText = "Pick victim"
            }
        case .devCardKnightVictim:
            guard
                case let .node(nodeID)? = normalizedTarget,
                case let .knight(tileID?, _) = devCardDraft,
                let victimPlayer = viewModel.knightVictimPlayer(for: nodeID, tileID: tileID)
            else {
                boardHintText = failureHint(for: mode)
                return
            }
            if viewModel.publishDevCardDraft(.knight(tileID: tileID, victimPlayer: victimPlayer)) {
                dismissDevCardFlow()
            } else {
                selectedBoardTarget = normalizedTarget
                boardHintText = normalizedTarget?.selectionLabel(for: mode)
            }
        case .devCardRoadBuildingFirst:
            guard case let .edge(edgeID)? = normalizedTarget else {
                boardHintText = failureHint(for: mode)
                return
            }
            devCardDraft = .roadBuilding(firstEdgeID: edgeID, secondEdgeID: nil)
            currentMode = .devCardRoadBuildingSecond
            selectedBoardTarget = nil
            boardHintText = "Pick 2nd road"
        case .devCardRoadBuildingSecond:
            guard
                case let .edge(edgeID)? = normalizedTarget,
                case let .roadBuilding(firstEdgeID?, _) = devCardDraft
            else {
                boardHintText = failureHint(for: mode)
                return
            }
            devCardDraft = .roadBuilding(firstEdgeID: firstEdgeID, secondEdgeID: edgeID)
            selectedBoardTarget = nil
            boardHintText = "Review both roads"
        default:
            selectedBoardTarget = nil
            boardHintText = nil
        }
    }

    private func synchronizeBoardSelection(mode: GameMode) {
        let normalizedTarget = viewModel.makeBoardOverlayModel(
            mode: mode,
            devCardDraft: devCardDraft,
            selectedTarget: selectedBoardTarget
        ).selectedTarget

        guard normalizedTarget != selectedBoardTarget else {
            return
        }

        selectedBoardTarget = normalizedTarget
        if let boardCommitDraft, normalizedTarget != boardCommitDraft.target {
            self.boardCommitDraft = nil
        }
        if normalizedTarget == nil, mode != .idle {
            boardHintText = failureHint(for: mode)
        }
    }

    private func failureHint(for mode: GameMode) -> String? {
        switch mode {
        case .setup:
            return "Tap node"
        case .buildRoad:
            return "Tap road"
        case .buildSettlement:
            return "Tap node"
        case .buildCity:
            return "Tap city"
        case .robberMove:
            return "Tap tile"
        case .robberVictim:
            return "Pick victim"
        case .devCardKnightMove:
            return "Tap tile"
        case .devCardKnightVictim:
            return "Pick victim"
        case .devCardRoadBuildingFirst:
            return "Tap road"
        case .devCardRoadBuildingSecond:
            return "Pick 2nd road"
        case .idle, .trade, .playDevCard, .devCardMonopoly, .devCardYearOfPlenty, .discard:
            return nil
        }
    }

    private func publishBoardCommitDraft(_ draft: GameBoardCommitDraft) {
        let didPublish: Bool
        switch draft.mode {
        case .setup:
            didPublish = viewModel.publishSetupState(for: draft.target)
            if didPublish {
                clearBoardSelection()
            }
        case .buildRoad, .buildSettlement, .buildCity:
            didPublish = viewModel.publishTurnState(for: draft.target, mode: draft.mode)
            if didPublish {
                currentMode = .idle
                shellRoute = .none
                clearBoardSelection()
            }
        case .idle,
             .robberMove,
             .robberVictim,
             .trade,
             .playDevCard,
             .devCardKnightMove,
             .devCardKnightVictim,
             .devCardMonopoly,
             .devCardYearOfPlenty,
             .devCardRoadBuildingFirst,
             .devCardRoadBuildingSecond,
             .discard:
            didPublish = false
        }

        if !didPublish {
            selectedBoardTarget = draft.target
            boardHintText = draft.hintText
            boardCommitDraft = draft
        }
    }

    private func clearBoardSelection() {
        boardCommitDraft = nil
        selectedBoardTarget = nil
        boardHintText = nil
    }

}

private extension GameMode {
    var usesPhysicalHeaderTargetPrompt: Bool {
        switch self {
        case .buildRoad,
             .buildSettlement,
             .buildCity,
             .robberMove,
             .robberVictim,
             .devCardKnightMove,
             .devCardKnightVictim,
             .devCardRoadBuildingFirst,
             .devCardRoadBuildingSecond:
            return true
        case .idle,
             .setup,
             .trade,
             .playDevCard,
             .devCardMonopoly,
             .devCardYearOfPlenty,
             .discard:
            return false
        }
    }
}

private struct GamePhysicalBoardFramePreferenceKey: PreferenceKey {
    static let defaultValue: CGRect = .zero

    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        let next = nextValue()
        if next.height > 0 {
            value = next
        }
    }
}

private extension GameMode {
    var prefersCollapsedHandTray: Bool {
        switch self {
        case .idle:
            return false
        case .setup,
             .buildRoad,
             .buildSettlement,
             .buildCity,
             .robberMove,
             .robberVictim,
             .trade,
             .playDevCard,
             .devCardKnightMove,
             .devCardKnightVictim,
             .devCardMonopoly,
             .devCardYearOfPlenty,
             .devCardRoadBuildingFirst,
             .devCardRoadBuildingSecond,
             .discard:
            return true
        }
    }
}

private extension GameMode {
    var isForcedBoardMode: Bool {
        switch self {
        case .setup, .robberMove, .robberVictim, .discard:
            return true
        default:
            return false
        }
    }
}

private extension ResourceHandV1 {
    var isZero: Bool {
        wood == 0 && brick == 0 && sheep == 0 && wheat == 0 && ore == 0
    }
}
