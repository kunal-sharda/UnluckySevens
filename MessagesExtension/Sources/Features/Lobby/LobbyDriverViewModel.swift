import Combine
import Foundation
@preconcurrency import Messages
import ULS_CoreGame
@_spi(CompactState) import ULS_Transport

@MainActor
final class LobbyDriverViewModel: ObservableObject {
    @Published private(set) var gameplayShellProjection: GameShellProjection = .empty
    #if DEBUG
    @Published private(set) var gameplayShellDiagnostics: GameShellProjectionDiagnostics = .empty
    #endif
    @Published var lastError: String = "-"
    @Published var activeContextSource: String = "-"
    @Published var staleContextWarning: String = "-"
    @Published var draft5896 = false
    @Published var desertNotice: String?

    var gameSettings: GameSettingsSummary {
        GameSettingsSummary(
            boardStrategy: selectedState?.boardRules?.strategy ?? boardStrategy,
            is5896: selectedState == nil ? draft5896 : selectedState?.boardRules?.edition == .edition5896
        )
    }

    @Published var boardStrategy: BoardGenStrategyV1
    @Published private(set) var gameShellResetToken: Int = 0
    @Published private(set) var stealPresentation: GameStealPresentation?
    private var pendingStealDraft: TurnActionDraft?
    private var acceptedStealHash: String?
    @Published private(set) var devPurchaseTutorialToken = 0
    private(set) var devPurchaseTutorialHash: String?
    private(set) var devPurchaseTutorialPanel: GameDevCardPanelModel?
    private(set) var devPurchaseTutorialKind: GameDevCardVisualKind?
    @Published private(set) var recoveredGames: [ActiveGameRecoverySummary] = []
    @Published private(set) var dismissRequestToken: Int = 0
    @Published private var compactFreshLaunchState = CompactFreshLaunchState()
    @Published var lobbyDisplayNameDraft: String = ""
    @Published private(set) var isSendingInvite = false
    @Published private(set) var isReconcilingLobby = false
    @Published private(set) var isSendingGameUpdate = false
    private var statePublicationTransaction = StatePublicationTransaction()

    private let boardStrategyKey = "uls.boardStrategy"
    private let userDefaults: UserDefaults
    private let gameLedgerStore: TranscriptGameLedgerStore
    private let lobbyDisplayNamePreferenceStore: LobbyDisplayNamePreferenceStore
    private let allowsLocalLedgerStateRecovery = true
    #if DEBUG
    private var testActorID: String?
    #endif
    private var reliabilityDiagnostics: ReliabilityDiagnostics?

    private weak var activeConversation: MSConversation?
    private var invitePublicationHostContext = InvitePublicationHostContext()
    var onRequestDismiss: (() -> Void)?
    var onRequestExpanded: (() -> Void)?
    var onRequestSelectionWatch: ((MSConversation) -> Void)?
    private var selectedState: CoreGameStateV1?
    private let newGameSeed: () -> UInt64
    private var selectionStatus: String = "No message selected"
    private var latestKnownStatesByGameId: [String: CoreGameStateV1] = [:]
    private var convergenceContextsByGameId: [String: CanonicalStateConvergenceContextV1] = [:]
    private var activeSource: ActiveContextSource?
    private var stateSessionsByGameId: [String: MSSession] = [:]
    private var invitePublicationTransaction = InvitePublicationTransaction()
    private var selectedTranscriptGameId: String?
    private var lastResolvedSelectionSignature: String?
    private var cachedBoardOverlayModelKey: BoardOverlayModelCacheKey?
    private var cachedBoardOverlayModelValue: GameBoardOverlayModel?
    private var cachedDevCardPanelModelKey: DevCardPanelModelCacheKey?
    private var cachedDevCardPanelModelValue: GameDevCardPanelModel??
    private var cachedBankTrayModelKey: BankTrayModelCacheKey?
    private var cachedBankTrayModelValue: GameBankTrayModel?
    private var lobbyReconciliationPublication = LobbyReconciliationPublicationTransaction()
    private var pendingLobbyReceipts: [PendingLobbyReceipt] = []
    private var isDrainingLobbyReceipts = false

    var compactFreshLaunchToken: Int? {
        compactFreshLaunchState.visibleToken
    }
    #if DEBUG
    lazy var catchFixturePreferences: AppPreferences = {
        let suite = "uls.catchFixture"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let preferences = AppPreferences(userDefaults: defaults)
        preferences.chooseTutorialTips(enabled: true)
        return preferences
    }()

    @Published var uxTestingSelectedFixtureID: String = UXTestFixtures.defaultFixtureID
    @Published var uxTestingActorID: String = UXTestFixtures.defaultActorID
    @Published var uxTestingHumanActorID: String = UXTestFixtures.defaultActorID
    @Published var uxTestingFollowsTurnOwner: Bool = true
    @Published var uxTestingAutoplaysDummyTurns: Bool = false
    @Published private(set) var uxTestingIsActive: Bool = false
    @Published private(set) var uxTestingChromeHiddenForScreenshot: Bool = false
    @Published private(set) var uxTestingSettingsHookInvocationCount: Int = 0
    @Published private(set) var uxTestingInitialGameMode: GameMode = .idle
    @Published private(set) var uxTestingInitialGameRoute: GameShellRoute = .none
    @Published private(set) var uxTestingForcesCityTargets: Bool = false
    @Published private(set) var uxTestingLastRawError: String = "-"
    var localParticipantForTesting: String?
    var stateHandoffForTesting: ((@escaping (Result<Void, Error>) -> Void) -> Void)?
    private var uxTestingAutoplayIsRunning = false
    private static let uxTestingChromeHiddenKey = "uls.debug.uxTestingChromeHidden"
    #endif

    init(
        userDefaults: UserDefaults = .standard,
        reliabilityDiagnostics: ReliabilityDiagnostics? = nil,
        newGameSeed: @escaping () -> UInt64 = { UInt64.random(in: .min ... .max) }
    ) {
        self.newGameSeed = newGameSeed
        self.userDefaults = userDefaults
        self.reliabilityDiagnostics = reliabilityDiagnostics
        #if DEBUG
        uxTestingChromeHiddenForScreenshot = userDefaults.bool(
            forKey: Self.uxTestingChromeHiddenKey
        )
        #endif
        lobbyDisplayNamePreferenceStore = LobbyDisplayNamePreferenceStore(userDefaults: userDefaults)
        gameLedgerStore = TranscriptGameLedgerStore(userDefaults: userDefaults)
        if let rawValue = userDefaults.string(forKey: boardStrategyKey),
           let parsed = BoardGenStrategyV1(rawValue: rawValue) {
            boardStrategy = parsed
        } else {
            boardStrategy = BoardStrategyDefaults.newGame
        }
        lobbyDisplayNameDraft = lobbyDisplayNamePreferenceStore.load() ?? ""
        let ledgerSnapshot = gameLedgerStore.bootstrapSnapshot()
        latestKnownStatesByGameId = ledgerSnapshot.latestKnownStatesByGameId
        convergenceContextsByGameId = ledgerSnapshot.convergenceContextsByGameId
        refreshRecoveredGames()

        #if DEBUG
        if let fixtureID = userDefaults.string(forKey: UXTestFixtures.launchFixtureIDDefaultsKey) {
            activateCleanUXTestingFixture(
                id: fixtureID,
                actingAs: userDefaults.string(forKey: UXTestFixtures.launchActorIDDefaultsKey)
            )
        }
        #endif
    }

    #if DEBUG
    /// Seed isolated model tests without recording a message or writing an active ledger entry.
    convenience init(
        userDefaults: UserDefaults,
        testState: CoreGameStateV1,
        testActorID: String? = nil,
        reliabilityDiagnostics: ReliabilityDiagnostics? = nil
    ) {
        self.init(userDefaults: userDefaults, reliabilityDiagnostics: reliabilityDiagnostics)
        self.testActorID = testActorID
        selectedState = testState
        activeSource = .uxTesting
        render(state: testState, source: .local)
    }

    var uxTestingFixtures: [UXTestFixture] {
        UXTestFixtures.all
    }

    var uxTestingGameplayEvidence: String {
        let diagnostics = gameplayShellDiagnostics
        let knightStealTile = selectedState.flatMap { state in
            state.legalKnightMoveTilesForDevCard(for: uxTestingActorID).first {
                !state.legalKnightVictims(for: $0, actor: uxTestingActorID).isEmpty
            }
        }
        return [
            "game=\(diagnostics.gameId)",
            "rev=\(diagnostics.rev)",
            "phase=\(diagnostics.phase)",
            "winner=\(selectedState?.winnerPlayer ?? "-")",
            "winningVP=\(selectedState?.winningVictoryPoints ?? 0)",
            "step=\(diagnostics.turnStep)",
            "current=\(diagnostics.currentPlayer)",
            "hash=\(diagnostics.stateHash)",
            "hand=\(diagnostics.visibleHands)",
            "dev=\(diagnostics.visibleDevCards)",
            "pieces=\(diagnostics.remainingPieces)",
            "discard=\(diagnostics.pendingDiscardRequirements)",
            "submitted=\(diagnostics.submittedDiscardsStatus)",
            "robber=\(diagnostics.boardRobberTile)",
            "victims=\(diagnostics.eligibleStealVictims)",
            "knightStealTile=\(knightStealTile.map(String.init) ?? "-")",
            "setup=\(diagnostics.setupPlacement)",
            "trade=\(diagnostics.activeTradeOffer)",
            "responses=\(diagnostics.tradeResponses)",
            "status=\(selectionStatus)",
            "error=\(lastError)",
            "rawError=\(uxTestingLastRawError)",
            "savedGames=\(recoveredGames.map(\.gameId).sorted().joined(separator: ","))",
        ]
        .joined(separator: ";")
    }

    var uxTestingSelectedFixture: UXTestFixture {
        UXTestFixtures.fixture(id: uxTestingSelectedFixtureID)
    }

    var uxTestingActorOptions: [String] {
        var actorIDs = uxTestingSelectedFixture.actorIDs
        if let selectedState {
            for actorID in selectedState.roster where !actorIDs.contains(actorID) {
                actorIDs.append(actorID)
            }
        }
        return actorIDs
    }

    func uxTestingDisplayName(for actorID: String) -> String {
        PlayerPseudonymResolver.displayName(
            for: actorID,
            in: selectedState ?? uxTestingSelectedFixture.state
        )
    }

    func activateUXTestingFixture() {
        activateUXTestingFixture(
            id: uxTestingSelectedFixtureID,
            actingAs: uxTestingActorID
        )
    }

    func activateUXTestingFixture(
        id: String,
        actingAs actorID: String? = nil,
        initialMode: GameMode = .idle,
        initialRoute: GameShellRoute = .none
    ) {
        let fixture = UXTestFixtures.fixture(id: id)
        uxTestingForcesCityTargets = false
        uxTestingInitialGameMode = initialMode
        uxTestingInitialGameRoute = initialRoute
        uxTestingSelectedFixtureID = fixture.id
        uxTestingHumanActorID = resolvedUXTestingActorID(
            requestedActorID: uxTestingHumanActorID,
            fixture: fixture
        )
        uxTestingActorID = resolvedUXTestingActorID(
            requestedActorID: actorID ?? uxTestingActorID,
            fixture: fixture
        )
        uxTestingIsActive = true
        setActiveContext(fixture.state, source: .uxTesting)
        selectionStatus = "UX Lab loaded \(fixture.title)"
        setLastError(nil)
        runUXTestingAutoplayIfNeeded()
        gameShellResetToken &+= 1
    }

    func activateCleanUXTestingFixture(
        id: String,
        actingAs actorID: String? = nil,
        initialMode: GameMode = .idle,
        initialRoute: GameShellRoute = .none
    ) {
        activateUXTestingFixture(
            id: id,
            actingAs: actorID,
            initialMode: initialMode,
            initialRoute: initialRoute
        )
        setUXTestingChromeHidden(true)
    }

    func activateCleanUXTestingCityFixture() {
        uxTestingAutoplaysDummyTurns = false
        activateCleanUXTestingFixture(
            id: UXTestFixtures.defaultFixtureID,
            actingAs: UXTestFixtures.host,
            initialMode: .buildCity,
            initialRoute: .build
        )
        uxTestingForcesCityTargets = true
        gameShellResetToken &+= 1
    }

    func restoreUXTestingChrome() {
        setUXTestingChromeHidden(false)
    }

    func hideUXTestingChrome() {
        setUXTestingChromeHidden(true)
    }

    private func setUXTestingChromeHidden(_ isHidden: Bool) {
        uxTestingChromeHiddenForScreenshot = isHidden
        userDefaults.set(isHidden, forKey: Self.uxTestingChromeHiddenKey)
    }

    func activateCleanLobbyInviteEntry() {
        // Keep DEBUG fixture ownership active while the selected state is
        // intentionally nil. Otherwise the next Messages selection poll may
        // restore the last local-ledger game over the requested clean lobby.
        uxTestingIsActive = true
        clearActiveContext()
        selectionStatus = "UX Lab loaded clean lobby invite entry"
        setLastError(nil)
        setUXTestingChromeHidden(true)
    }

    func seedUXTestingRecoveryGames(hideChrome: Bool = false) {
        let states = UXTestFixtures.recoveryStates
        guard let activeState = states.first else {
            setLastError("UX Lab recovery fixtures are unavailable.")
            return
        }

        gameLedgerStore.archive(gameId: "ux-recovery-completed")
        for state in states {
            gameLedgerStore.archive(gameId: state.gameId)
        }
        for state in states {
            gameLedgerStore.record(state: state, localActor: UXTestFixtures.host)
        }

        uxTestingSelectedFixtureID = UXTestFixtures.defaultFixtureID
        uxTestingActorID = UXTestFixtures.host
        uxTestingHumanActorID = UXTestFixtures.host
        uxTestingIsActive = true
        setUXTestingChromeHidden(hideChrome)
        setActiveContext(activeState, source: .uxTesting)
        gameLedgerStore.markActiveGame(activeState.gameId)
        refreshRecoveredGames()
        selectionStatus = "UX Lab seeded Active and Finished games"
        setLastError(nil)
    }

    func recordUXTestingSettingsHookInvocation() {
        uxTestingSettingsHookInvocationCount &+= 1
    }

    func refreshUXTestingActorView() {
        guard uxTestingIsActive, let state = selectedState else {
            return
        }
        if !uxTestingActorOptions.contains(uxTestingActorID) {
            uxTestingActorID = resolvedUXTestingActorID(
                requestedActorID: uxTestingActorID,
                fixture: uxTestingSelectedFixture
            )
        }
        syncLobbyDisplayNameDraft(with: state)
        refreshActiveContextMetadata()
        render(state: state, source: .local)
    }

    func refreshUXTestingHumanActor() {
        uxTestingHumanActorID = resolvedUXTestingActorID(
            requestedActorID: uxTestingHumanActorID,
            fixture: uxTestingSelectedFixture
        )
        guard uxTestingIsActive else {
            return
        }
        if uxTestingActorID == uxTestingHumanActorID {
            refreshUXTestingActorView()
        }
        runUXTestingAutoplayIfNeeded()
    }

    func refreshUXTestingAutoplay() {
        runUXTestingAutoplayIfNeeded()
    }

    func exitUXTesting() {
        uxTestingIsActive = false
        setUXTestingChromeHidden(false)
        clearActiveContext()
        selectionStatus = "UX Lab exited"
        setLastError(nil)
    }

    private func resolvedUXTestingActorID(
        requestedActorID: String,
        fixture: UXTestFixture
    ) -> String {
        if fixture.actorIDs.contains(requestedActorID) {
            return requestedActorID
        }
        if fixture.actorIDs.contains(fixture.defaultActorID) {
            return fixture.defaultActorID
        }
        return fixture.actorIDs.first ?? UXTestFixtures.defaultActorID
    }

    private func runUXTestingAutoplayIfNeeded() {
        guard
            uxTestingIsActive,
            uxTestingAutoplaysDummyTurns,
            !uxTestingAutoplayIsRunning
        else {
            return
        }

        uxTestingAutoplayIsRunning = true
        defer {
            uxTestingAutoplayIsRunning = false
        }

        let maxActions = 24
        var appliedActions = 0
        var stoppedErrorMessage: String?
        while appliedActions < maxActions {
            guard
                let state = selectedState,
                let action = UXTestingAutoplayResolver.nextAction(
                    state: state,
                    fixture: uxTestingSelectedFixture,
                    humanActorID: uxTestingHumanActorID
                )
            else {
                break
            }

            do {
                try applyUXTestingAutoplayAction(action)
                appliedActions += 1
            } catch {
                stoppedErrorMessage = "UX Lab autoplay stopped: \(error.localizedDescription)"
                break
            }
        }

        guard appliedActions > 0 else {
            if let stoppedErrorMessage {
                setLastError(stoppedErrorMessage)
            }
            return
        }

        if let stoppedErrorMessage {
            setLastError(stoppedErrorMessage)
        } else if appliedActions == maxActions {
            setLastError("UX Lab autoplay paused after \(maxActions) actions.")
        } else {
            setLastError(nil)
        }

        if let state = selectedState, state.roster.contains(uxTestingHumanActorID) {
            uxTestingActorID = uxTestingHumanActorID
            refreshUXTestingActorView()
        }
        selectionStatus = "UX Lab autoplayed \(appliedActions) dummy action\(appliedActions == 1 ? "" : "s")"
    }

    private func applyUXTestingAutoplayAction(_ action: UXTestingAutoplayResolver.Action) throws {
        switch action {
        case let .joinDummy(actorID, displayName):
            guard
                let fromState = selectedState,
                let joinedState = LobbyMembershipResolver.joinedLobbyState(
                    state: fromState,
                    localParticipant: actorID,
                    displayName: displayName
                )
            else {
                throw SendError.invalidIntentPayload
            }

            try validateTransition(from: fromState, to: joinedState, actor: actorID)
            let payload = try jsonString(from: joinedState)
            let envelope = EnvelopeV2(kind: .state, body: .state(payload: payload))
            try sendEnvelope(
                envelope,
                bubbleCopy: TranscriptBubbleCopyBuilder.lobbyJoin(
                    to: joinedState,
                    joiningPlayer: actorID
                ),
                sessionPolicy: .state(gameId: joinedState.gameId)
            )
        case let .setup(intent, actor):
            guard let fromState = selectedState else {
                throw SendError.invalidIntentPayload
            }
            uxTestingActorID = actor
            try applyAndPublishSetupIntent(
                intent,
                from: fromState,
                actor: actor,
                successStatus: "UX Lab autoplayed setup"
            )
        case let .turn(draft):
            uxTestingActorID = draft.actor
            try applyAndPublishTurnIntent(
                draft,
                successStatus: "UX Lab autoplayed turn"
            )
        }
    }
    #endif

    var canInvite: Bool {
        activeConversation != nil
    }

    var rootRoute: MessagesRootRoute {
        MessagesRootRoute.resolve(phase: selectedState?.phase)
    }

    var playerRecordModel: PlayerRecordModel {
        #if DEBUG
        let participantIDs = uxTestingIsActive
            ? Set(selectedState?.roster ?? [])
            : activeConversationParticipantIDs
        #else
        let participantIDs = activeConversationParticipantIDs
        #endif
        return PlayerRecordModelBuilder.build(
            from: gameLedgerStore.recoveredStates(),
            currentParticipantIDs: participantIDs
        )
    }

    func playerHiddenPoints(for playerID: String) -> Int {
        guard playerID == localActorIdentifier(), let selectedState else { return 0 }
        return GamePlayerDetailsModel.hiddenPoints(player: playerID, viewer: localActorIdentifier(), state: selectedState) ?? 0
    }

    func playerDetails(for playerID: String) -> GamePlayerDetailsModel? {
        guard let selectedState else { return nil }
        return GamePlayerDetailsModel.select(
            playerID: playerID, players: gameScreenModel.gameInfo.players, state: selectedState,
            viewer: localActorIdentifier(), savedStates: gameLedgerStore.recoveredStates().map(\.state)
        )
    }

    var lobbyScreenModel: LobbyScreenModel {
        LobbyScreenModelBuilder.build(
            context: LobbyScreenContext(
                selectedState: selectedState,
                localActor: localParticipantIdentifier(),
                activeContextSource: activeContextSource,
                staleWarning: staleContextWarning,
                lastError: lastError,
                canInvite: canInvite,
                canJoin: canJoin,
                canStartGame: canStartGame
            )
        )
    }

    var canPublishLobbyDisplayName: Bool {
        guard
            let state = selectedState,
            state.phase == .lobby,
            let localParticipant = localParticipantIdentifier(),
            state.roster.contains(localParticipant),
            let normalizedDraft = normalizedLobbyDisplayNameDraft()
        else {
            return false
        }

        return state.playerDisplayNamesByPlayer[localParticipant] != normalizedDraft
    }

    var gameScreenModel: GameScreenModel {
        gameplayShellProjection.gameScreenModel
    }

    var setupGuidanceText: String? {
        gameplayShellProjection.setupGuidanceText
    }

    var discardPanelModel: GameDiscardPanelModel? {
        gameplayShellProjection.discardPanelModel
    }

    var robberVictimOptions: [GameRobberVictimOption] {
        gameplayShellProjection.robberVictimOptions
    }

    var tradePanelModel: GameTradePanelModel? {
        gameplayShellProjection.tradePanelModel
    }

    func makeBoardOverlayModel(
        mode: GameMode,
        devCardDraft: GameDevCardDraft? = nil,
        selectedTarget: GameBoardTarget?
    ) -> GameBoardOverlayModel {
        let key = BoardOverlayModelCacheKey(
            stateHash: selectedState?.stateHash,
            actor: localActorIdentifier(),
            mode: mode,
            draft: devCardDraft,
            selectedTarget: selectedTarget
        )
        if let cachedBoardOverlayModelKey,
           cachedBoardOverlayModelKey == key,
           let cachedBoardOverlayModelValue {
            return cachedBoardOverlayModelValue
        }

        let model = GameBoardOverlayModelBuilder.build(
            state: selectedState,
            actingAs: localActorIdentifier(),
            mode: mode,
            devCardDraft: devCardDraft,
            selectedTarget: selectedTarget
        )
        cachedBoardOverlayModelKey = key
        cachedBoardOverlayModelValue = model
        return model
    }

    func devPurchaseUnavailableReason() -> String? {
        GamePurchaseBlockerCopy.message(
            selectedState?.purchaseBlocker(for: .developmentCard, viewer: localActorIdentifier()),
            kind: .developmentCard
        )
    }

    func makeDevCardPanelModel(
        mode: GameMode,
        draft: GameDevCardDraft?
    ) -> GameDevCardPanelModel? {
        let key = DevCardPanelModelCacheKey(
            stateHash: selectedState?.stateHash,
            actor: localActorIdentifier(),
            mode: mode,
            draft: draft
        )
        if let cachedDevCardPanelModelKey, cachedDevCardPanelModelKey == key {
            return cachedDevCardPanelModelValue ?? nil
        }

        let model = GameDevCardPanelModelBuilder.build(
            state: selectedState,
            actingAs: localActorIdentifier(),
            mode: mode,
            draft: draft
        )
        cachedDevCardPanelModelKey = key
        cachedDevCardPanelModelValue = .some(model)
        return model
    }

    func makeBankTrayModel(
        mode: GameMode,
        draft: GameDevCardDraft?
    ) -> GameBankTrayModel {
        let key = BankTrayModelCacheKey(
            stateHash: selectedState?.stateHash,
            actor: localActorIdentifier(),
            mode: mode,
            draft: draft
        )
        if let cachedBankTrayModelKey,
           cachedBankTrayModelKey == key,
           let cachedBankTrayModelValue {
            return cachedBankTrayModelValue
        }

        let model = GameBankTrayModelBuilder.build(
            state: selectedState,
            actingAs: localActorIdentifier(),
            mode: mode,
            draft: draft
        )
        cachedBankTrayModelKey = key
        cachedBankTrayModelValue = model
        return model
    }

    func legalKnightVictims(for tileID: TileID) -> [String] {
        guard let state = selectedState, let actor = localActorIdentifier() else {
            return []
        }
        return state.legalKnightVictims(for: tileID, actor: actor)
    }

    func knightVictimPlayer(for nodeID: NodeID, tileID: TileID) -> String? {
        guard let state = selectedState, let actor = localActorIdentifier() else {
            return nil
        }

        let victims = Set(state.legalKnightVictims(for: tileID, actor: actor))
        if let cityOwner = state.citiesByNode[nodeID], victims.contains(cityOwner) {
            return cityOwner
        }
        if let settlementOwner = state.settlementsByNode[nodeID], victims.contains(settlementOwner) {
            return settlementOwner
        }
        return nil
    }

    private var shellActionAvailability: GameActionAvailability {
        GameActionAvailability(
            canRoll: canPublishRollState,
            canBuild: canPublishRoadBuildState || canPublishSettlementBuildState || canPublishCityBuildState,
            canTrade: canOpenTradePanel,
            canBuyDevCard: canPublishDevCardPurchaseState,
            canPlayDevCards: canPublishKnightState
                || canPublishMonopolyState
                || canPublishYearOfPlentyState
                || canPublishRoadBuildingState
                || canPublishVictoryPointRevealState,
            canEndTurn: canPublishEndTurnState
        )
    }

    private var shellModeAvailability: GameModeAvailability {
        guard let state = selectedState else {
            return .none
        }

        let isCurrentActor = localActorIdentifier() == state.currentPlayer

        return GameModeAvailability(
            canSetup: state.phase == .setup && isCurrentActor,
            canBuildRoad: canPublishRoadBuildState,
            canBuildSettlement: canPublishSettlementBuildState,
            canBuildCity: canPublishCityBuildState,
            canRobberMove: canPublishRobberMoveState,
            canRobberVictim: state.phase == .turn
                && state.turnState?.step == .needsRobberSteal
                && isCurrentActor
                && !stealVictimOptions.isEmpty,
            canTrade: canOpenTradePanel,
            canPlayDevCard: shellActionAvailability.canPlayDevCards || canInspectOwnedDevCards,
            canDiscard: state.phase == .turn && state.turnState?.step == .pendingDiscards
        )
    }

    private var canInspectOwnedDevCards: Bool {
        guard let state = selectedState, let actor = localActorIdentifier(),
              state.phase == .turn, state.turnState?.step.allowsDevCardPlay == true else { return false }
        return state.visibleDevCards(for: actor).contains { $0.player == actor && $0.totalCount > 0 }
    }

    private var canOpenTradePanel: Bool {
        guard
            let state = selectedState,
            state.phase == .turn,
            state.turnState?.step == .afterRoll
        else {
            return false
        }

        if state.activeTradeOffer != nil {
            return true
        }

        guard let actor = localActorIdentifier(), actor == state.currentPlayer else {
            return false
        }

        return state.canInitiatePlayerTrade(for: actor)
            || state.canInitiateMaritimeTrade(for: actor)
    }

    var isNormalPostRollActiveTurn: Bool {
        guard
            let state = selectedState,
            state.phase == .turn,
            state.turnState?.step == .afterRoll,
            let actor = localActorIdentifier()
        else {
            return false
        }

        return actor == state.currentPlayer
    }

    private var savedCatchUp: GameCatchUpHistory?

    var catchUpHistory: GameCatchUpHistory? {
        guard let state = selectedState, let viewer = localActorIdentifier() else { return nil }
        #if DEBUG
        if uxTestingIsActive {
            guard uxTestingSelectedFixtureID.hasPrefix("catch-up-"), uxTestingChromeHiddenForScreenshot,
                  viewer == UXTestFixtures.host, uxTestingHumanActorID == viewer else { return nil }
            let fixture = uxTestingSelectedFixtureID == "catch-up-summary" ? UXTestFixtures.noProduction : UXTestFixtures.catchUp
            guard state.stateHash == fixture.final.stateHash else { return nil }
            if uxTestingSelectedFixtureID == "catch-up-missing" {
                return .advance(nil, from: nil, to: state, viewer: viewer)
            }
            return fixture.history
        }
        #endif
        guard let history = savedCatchUp, history.viewer == viewer, history.hash == state.stateHash else { return nil }
        return history
    }

    var arrivalHistory: GameCatchUpHistory? {
        guard let state = selectedState, let history = catchUpHistory, history.eligible(in: state) else { return nil }
        return history
    }

    var personalGains: String? {
        guard let state = selectedState else { return nil }
        return catchUpHistory?.text(in: state)
    }

    func markArrivalSeen(_ hash: String) {
        #if DEBUG
        if uxTestingIsActive { return }
        #endif
        guard let state = selectedState, state.stateHash == hash, let viewer = localActorIdentifier() else { return }
        gameLedgerStore.markCatchUpSeen(for: state, viewer: viewer)
        savedCatchUp?.seen = true
    }

    var isNormalPreRollActiveTurn: Bool {
        guard
            let state = selectedState,
            state.phase == .turn,
            state.turnState?.step == .needsRoll,
            let actor = localActorIdentifier()
        else {
            return false
        }

        return actor == state.currentPlayer
    }

    var physicalNotPrimaryPlayerContext: GamePhysicalNotPrimaryPlayerContext? {
        GamePhysicalNotPrimaryPlayerContext.resolve(
            state: selectedState,
            actingAs: localActorIdentifier(),
            tradePanel: tradePanelModel,
            discardPanel: discardPanelModel
        )
    }

    var canJoin: Bool {
        LobbyMembershipResolver.canJoin(
            state: selectedState,
            localParticipant: localParticipantIdentifier()
        )
    }

    private var canPublishRollState: Bool {
        guard
            let state = selectedState,
            state.phase == .turn,
            let actor = localActorIdentifier(),
            actor == state.currentPlayer
        else {
            return false
        }
        return state.turnState?.step == .needsRoll
    }

    private var canPublishRobberMoveState: Bool {
        guard
            let state = selectedState,
            state.phase == .turn,
            let actor = localActorIdentifier(),
            actor == state.currentPlayer
        else {
            return false
        }
        return state.turnState?.step == .needsRobberMove && state.board != nil
    }

    var stealVictimOptions: [String] {
        guard
            let state = selectedState,
            state.phase == .turn,
            state.turnState?.step == .needsRobberSteal
        else {
            return []
        }
        return state.turnState?.eligibleStealVictims.sorted() ?? []
    }

    private var canPublishRoadBuildState: Bool {
        guard
            let state = selectedState,
            state.phase == .turn,
            state.turnState?.step == .afterRoll,
            let actor = localActorIdentifier(),
            actor == state.currentPlayer
        else {
            return false
        }
        return firstLegalRoadEdge(for: actor, in: state) != nil
    }

    private var canPublishSettlementBuildState: Bool {
        guard
            let state = selectedState,
            state.phase == .turn,
            state.turnState?.step == .afterRoll,
            let actor = localActorIdentifier(),
            actor == state.currentPlayer
        else {
            return false
        }
        return firstLegalSettlementNode(for: actor, in: state) != nil
    }

    private var canPublishCityBuildState: Bool {
        guard
            let state = selectedState,
            state.phase == .turn,
            state.turnState?.step == .afterRoll,
            let actor = localActorIdentifier(),
            actor == state.currentPlayer
        else {
            return false
        }
        return firstUpgradeableCityNode(for: actor, in: state) != nil
    }

    private var canPublishDevCardPurchaseState: Bool {
        DevCardInteractionResolver.draftBuyDevCardIntent(
            state: selectedState,
            actingAs: localActorIdentifier()
        ) != nil
    }

    private var canPublishKnightState: Bool {
        guard
            let state = selectedState,
            state.phase == .turn,
            state.turnState?.step.allowsDevCardPlay == true,
            let actor = localActorIdentifier(),
            actor == state.currentPlayer
        else {
            return false
        }
        return !state.legalKnightMoveTilesForDevCard(for: actor).isEmpty
    }

    private var canPublishMonopolyState: Bool {
        guard canPublishNamedDevCardState({ $0.monopoly > 0 }),
              let state = selectedState,
              let actor = localActorIdentifier()
        else {
            return false
        }
        return !state.monopolyPreviews(for: actor).isEmpty
    }

    private var canPublishYearOfPlentyState: Bool {
        guard canPublishNamedDevCardState({ $0.yearOfPlenty > 0 }),
              let state = selectedState,
              let actor = localActorIdentifier()
        else {
            return false
        }
        return state.yearOfPlentyBankOptions(for: actor).reduce(0) { $0 + $1.remainingCount } >= 2
    }

    private var canPublishRoadBuildingState: Bool {
        guard canPublishNamedDevCardState({ $0.roadBuilding > 0 }),
              let state = selectedState,
              let actor = localActorIdentifier()
        else {
            return false
        }
        return !state.legalRoadBuildingFirstEdges(for: actor).isEmpty
    }

    private var canPublishVictoryPointRevealState: Bool {
        guard
            let state = selectedState,
            state.phase == .turn,
            let actor = localActorIdentifier(),
            actor == state.currentPlayer
        else {
            return false
        }
        return state.canRevealVictoryPoint(for: actor)
    }

    func canClaimVictoryInCurrentGame() -> Bool {
        canPublishVictoryPointRevealState && selectedState.map {
            hasBoundSession(for: $0.gameId) && isCompatibleWithActiveConversation($0)
        } == true
    }

    func claimVictoryInCurrentGame() {
        guard canClaimVictoryInCurrentGame() else { return }
        _ = handleDevCardAction(.revealVictoryPoint)
    }

    private var canPublishEndTurnState: Bool {
        guard
            let state = selectedState,
            state.phase == .turn,
            let actor = localActorIdentifier(),
            actor == state.currentPlayer
        else {
            return false
        }
        return state.turnState?.step == .afterRoll
    }

    var canStartGame: Bool {
        let isBaseEligible = LobbyMembershipResolver.canStart(
            state: selectedState,
            localParticipant: localParticipantIdentifier()
        )
        guard let selectedState else {
            return false
        }
        let hasUnresolvedFrontier = LobbyReconciliationPublicationResolver.pendingResolution(
            state: selectedState,
            localParticipant: localParticipantIdentifier(),
            hasBoundSession: hasBoundSession(for: selectedState.gameId),
            observedStates: gameLedgerStore.lobbyStates(for: selectedState.gameId)
        ) != nil
        return LobbyReconciliationStartGate.allowsStart(
            isBaseEligible: isBaseEligible,
            isPublicationInFlight: isReconcilingLobby,
            hasUnresolvedFrontier: hasUnresolvedFrontier
        )
    }

    var shouldMaintainSelectionWatch: Bool {
        activeConversation?.selectedMessage != nil || currentGameId() != nil
    }

    @discardableResult
    func updateContext(
        conversation: MSConversation?,
        selectedMessage: MSMessage?,
        trigger: TranscriptSelectionTrigger
    ) -> Bool {
        _ = adoptActiveConversation(conversation)
        if trigger == .didSelect {
            nudgeDraft.invalidate()
            invalidateInvitePublication()
        }
        if selectedMessage != nil {
            compactFreshLaunchState.dismiss()
        }
        #if DEBUG
        if uxTestingIsActive {
            refreshActiveContextMetadata()
            return false
        }
        #endif
        if
            trigger == .selectionPoll,
            let selectedMessage,
            let signature = selectionSignature(for: selectedMessage),
            signature == lastResolvedSelectionSignature
        {
            return false
        }
        refreshActiveContextMetadata()
        return decodeSelectedMessage(
            selectedMessage,
            trigger: trigger
        )
    }

    func clearActiveContext() {
        nudgeDraft.invalidate()
        clearStealPresentation()
        pendingLobbyReceipts.removeAll()
        draft5896 = false
        desertNotice = nil
        selectedState = nil
        activeSource = nil
        activeContextSource = "-"
        staleContextWarning = "-"
        gameLedgerStore.markActiveGame(nil)
        refreshRecoveredGames()
        resetDisplayedFields()
        lobbyDisplayNameDraft = lobbyDisplayNamePreferenceStore.load() ?? ""
    }

    func prepareNewGame() {
        clearActiveContext()
        selectedTranscriptGameId = nil
        lastResolvedSelectionSignature = nil
        selectionStatus = "Ready for a new game"
        setLastError(nil)
    }

    func beginFreshLobby(conversation: MSConversation) {
        let conversationChanged = adoptActiveConversation(conversation)
        if conversationChanged {
            compactFreshLaunchState.endActivation()
        }
        #if DEBUG
        // Catalog launch fixtures are installed before the host's first activation.
        // Preserve only explicitly configured fixtures; ordinary drawer entry still resets.
        if uxTestingIsActive,
           let fixtureID = userDefaults.string(forKey: UXTestFixtures.launchFixtureIDDefaultsKey) {
            // Only explicit compact journeys should suppress normal expansion.
            if fixtureID != UXTestFixtures.turnNeedsRollOnlyID || !userDefaults.bool(forKey: "uls.debug.compactLaunchFixture") {
                onRequestExpanded?()
            }
            return
        }
        #endif
        guard compactFreshLaunchState.begin() else { return }
        invalidateInvitePublication()
        prepareNewGame()
    }

    func openPreparedFreshLobby() {
        guard compactFreshLaunchState.consume() else { return }
        onRequestExpanded?()
    }

    func endFreshLobbyActivation() {
        nudgeDraft.invalidate()
        clearStealPresentation()
        invalidateInvitePublication()
        compactFreshLaunchState.endActivation()
    }

    @discardableResult
    private func adoptActiveConversation(_ conversation: MSConversation?) -> Bool {
        let newIdentity = conversation.map(ObjectIdentifier.init)
        let conversationChanged = invitePublicationHostContext.adopt(
            conversationIdentity: newIdentity
        )
        if conversationChanged {
            clearStealPresentation()
            nudgeDraft.invalidate()
            invalidateInvitePublication()
            statePublicationTransaction.invalidate()
            lobbyReconciliationPublication.invalidate()
            isReconcilingLobby = false
            pendingLobbyReceipts.removeAll()
            isSendingGameUpdate = false
        }
        activeConversation = conversation
        return conversationChanged
    }

    private func invalidateInvitePublication() {
        guard invitePublicationTransaction.invalidate() != nil else { return }
        isSendingInvite = false
    }

    func inviteNewGame() {
        guard !invitePublicationTransaction.isSending, !isSendingGameUpdate, !isReconcilingLobby else { return }
        guard let actor = localParticipantIdentifier() else {
            setLastError("Missing local participant identifier.")
            return
        }

        let preferredDisplayName = normalizedLobbyDisplayNameDraft()
        let state = CoreGameStateV1(
            gameId: UUID().uuidString,
            rev: 0,
            prevHash: nil,
            stateHash: "",
            roster: [actor],
            currentPlayer: actor,
            playerDisplayNamesByPlayer: preferredDisplayName.map { [actor: $0] } ?? [:],
            phase: .lobby,
            seed: nil,
            diceRngState: nil,
            resourcesByPlayer: [actor: .zero],
            boardRules: draft5896 ? BoardRulesV1(strategy: boardStrategy, edition: .edition5896) : nil,
            board: nil
        ).rehashed()

        guard let attempt = invitePublicationTransaction.begin(gameId: state.gameId) else {
            return
        }

        let provisionalSession = MSSession()
        isSendingInvite = true
        do {
            let payload = try jsonString(from: state)
            let envelope = EnvelopeV2(kind: .state, body: .state(payload: payload))
            try sendEnvelope(
                envelope,
                bubbleCopy: TranscriptBubbleCopyBuilder.invite(for: state),
                sessionPolicy: .newState(gameId: state.gameId),
                sessionOverride: provisionalSession, diagnosticAction: .invite
            ) { [weak self] result in
                self?.completeInvitePublication(
                    attempt: attempt,
                    state: state,
                    preferredDisplayName: preferredDisplayName,
                    provisionalSession: provisionalSession,
                    result: result
                )
            }
        } catch {
            completeInvitePublication(
                attempt: attempt,
                state: state,
                preferredDisplayName: preferredDisplayName,
                provisionalSession: provisionalSession,
                result: .failure(error)
            )
        }
    }

    private func completeInvitePublication(
        attempt: InvitePublicationAttempt,
        state: CoreGameStateV1,
        preferredDisplayName: String?,
        provisionalSession: MSSession,
        result: Result<PublicationReceipt, Error>
    ) {
        let outcome: InvitePublicationOutcome = switch result {
        case .success:
            .succeeded
        case .failure:
            .failed
        }
        let resolution = invitePublicationTransaction.resolve(
            attemptID: attempt.id,
            outcome: outcome
        )

        guard resolution != .ignore else { return }
        isSendingInvite = invitePublicationTransaction.isSending

        switch (resolution, result) {
        case let (.commit(committedAttempt), .success(receipt)):
            guard committedAttempt.gameId == state.gameId else { return }
            stateSessionsByGameId[state.gameId] = receipt.session
            if let localLedgerStateRecord = receipt.localLedgerStateRecord {
                cacheLocalLedgerStateRecord(localLedgerStateRecord)
            }
            persistPreferredLobbyDisplayNameIfPresent(preferredDisplayName)
            setActiveContext(state, source: .lastSentState)
            selectionStatus = "Invite sent: lobby rev0"
            setLastError(nil)
            requestExtensionDismissal()
        case let (.rollback(rolledBackAttempt), .failure(error)):
            if
                rolledBackAttempt.gameId == state.gameId,
                let cachedSession = stateSessionsByGameId[state.gameId],
                cachedSession === provisionalSession
            {
                stateSessionsByGameId[state.gameId] = nil
            }
            setLastError("Invite failed: \(error.localizedDescription)")
        case (.commit, .failure), (.rollback, .success), (.ignore, _):
            break
        }
    }

    func publishLobbyJoinState() {
        let diagnosticAnchor = selectedState
        var preparedAction = false
        defer {
            if !preparedAction {
                recordReliability(state: diagnosticAnchor, boundary: .eligibility, outcome: .rejected, action: .join)
            }
        }

        guard let state = selectedState else {
            setLastError("Select a lobby STATE first.")
            return
        }

        guard state.phase == .lobby else {
            setLastError("Join is only available from lobby STATE messages.")
            return
        }

        guard let actor = localParticipantIdentifier() else {
            setLastError("Missing local participant identifier.")
            return
        }

        let preferredDisplayName = normalizedLobbyDisplayNameDraft()
        guard let joinedState = LobbyMembershipResolver.joinedLobbyState(
            state: state,
            localParticipant: actor,
            displayName: preferredDisplayName
        ) else {
            setLastError("Join is only available from lobby STATE messages.")
            return
        }

        preparedAction = true
        do {
            try validateTransition(from: state, to: joinedState, actor: actor)
            let payload = try jsonString(from: joinedState)
            let envelope = EnvelopeV2(kind: .state, body: .state(payload: payload))
            try sendStateUpdate(
                envelope,
                bubbleCopy: TranscriptBubbleCopyBuilder.lobbyJoin(to: joinedState, joiningPlayer: actor),
                state: joinedState,
                successStatus: "Joined lobby", diagnosticAction: .join
            )
            persistPreferredLobbyDisplayNameIfPresent(preferredDisplayName)
        } catch {
            setLastError("Join failed: \(error.localizedDescription)")
        }
    }

    func publishLobbyDisplayName() {
        guard let state = selectedState else {
            setLastError("Select a lobby bubble first.")
            return
        }

        guard state.phase == .lobby else {
            setLastError("Names can only be updated in the lobby.")
            return
        }

        guard let actor = localParticipantIdentifier() else {
            setLastError("Missing local participant identifier.")
            return
        }

        let previousDisplayName = PlayerPseudonymResolver.displayName(for: actor, in: state)
        let preferredDisplayName = normalizedLobbyDisplayNameDraft()
        guard let renamedState = LobbyMembershipResolver.renamedLobbyState(
            state: state,
            localParticipant: actor,
            displayName: preferredDisplayName
        ) else {
            setLastError("Enter a new name before saving.")
            return
        }

        do {
            try validateTransition(from: state, to: renamedState, actor: actor)
            let payload = try jsonString(from: renamedState)
            let envelope = EnvelopeV2(kind: .state, body: .state(payload: payload))
            try sendStateUpdate(
                envelope,
                bubbleCopy: TranscriptBubbleCopyBuilder.lobbyRename(
                    from: state,
                    to: renamedState,
                    player: actor,
                    previousDisplayName: previousDisplayName
                ),
                state: renamedState,
                successStatus: "Saved name in lobby"
            )
            persistPreferredLobbyDisplayNameIfPresent(preferredDisplayName)
        } catch {
            setLastError("Name update failed: \(error.localizedDescription)")
        }
    }

    func startGame() {
        let diagnosticAnchor = selectedState
        var preparedAction = false
        defer {
            if !preparedAction {
                recordReliability(state: diagnosticAnchor, boundary: .eligibility, outcome: .rejected, action: .setup)
            }
        }

        guard let fromState = selectedState else {
            setLastError("Select the latest lobby STATE first.")
            return
        }

        guard fromState.phase == .lobby else {
            setLastError("Start is only available from lobby STATE.")
            return
        }

        guard let inviter = fromState.roster.first else {
            setLastError("Selected state has no inviter.")
            return
        }

        guard inviter == localParticipantIdentifier() else {
            setLastError("Only the inviter can start the game.")
            return
        }

        guard !isReconcilingLobby else {
            setLastError("Lobby update is still being sent. Wait for the roster to refresh before starting.")
            return
        }

        if publishLobbyReconciliationIfNeeded(from: fromState) {
            setLastError("Lobby update is being sent. Review the roster, then start again.")
            return
        }

        let finalRoster = fromState.roster

        guard (3 ... 4).contains(finalRoster.count) else {
            setLastError("Standard games require three or four players before starting.")
            return
        }

        let masterSeed = newGameSeed()
        let seedDeriver = SeedDeriver(masterSeed: masterSeed)
        let diceSeed = seedDeriver.seed(for: .dice)
        let robberSeed = seedDeriver.seed(for: .robber)
        let boardSeed = seedDeriver.seed(for: .board)
        let devDeck = makeDeterministicDevDeck(masterSeed: masterSeed)
        let rules = fromState.boardRules ?? BoardRulesV1(strategy: boardStrategy)
        let board = StandardBoardGeneratorV1.generate(boardSeed: boardSeed, rules: rules)
        let setupState = initializeSetupState(roster: finalRoster, masterSeed: masterSeed)
        guard let setupPlayer = setupState.order.first else {
            setLastError("Could not initialize setup state.")
            return
        }

        let toState = CoreGameStateV1(
            gameId: fromState.gameId,
            rev: fromState.rev + 1,
            prevHash: fromState.stateHash,
            stateHash: "",
            roster: finalRoster,
            currentPlayer: setupPlayer,
            playerDisplayNamesByPlayer: fromState.playerDisplayNamesByPlayer,
            phase: .setup,
            seed: masterSeed,
            diceRngState: diceSeed,
            robberRngState: robberSeed,
            resourcesByPlayer: Dictionary(
                uniqueKeysWithValues: finalRoster.map { ($0, ResourceHandV1.zero) }
            ),
            devDeck: devDeck,
            boardRules: rules,
            board: board,
            setupState: setupState
        ).rehashed()

        preparedAction = true
        do {
            try validateTransition(from: fromState, to: toState, actor: inviter)
            let payload = try jsonString(from: toState)
            let envelope = EnvelopeV2(kind: .state, body: .state(payload: payload))
            try sendStateUpdate(
                envelope,
                bubbleCopy: TranscriptBubbleCopyBuilder.startGame(from: fromState, to: toState),
                state: toState,
                successStatus: "Start sent: setup", diagnosticAction: .setup,
                onAccepted: { [weak self] in
                    self?.gameLedgerStore.clearObservedJoiners(for: toState.gameId)
                    self?.refreshRecoveredGames()
                }
            )
        } catch {
            setLastError("Start failed: \(error.localizedDescription)")
        }
    }

    @discardableResult
    func publishSetupState(for target: GameBoardTarget) -> Bool {
        let diagnosticAnchor = selectedState
        var preparedAction = false
        defer {
            if !preparedAction {
                recordReliability(state: diagnosticAnchor, boundary: .eligibility, outcome: .rejected, action: .setup)
            }
        }

        let resolution = actionAuthoringStateResolution()
        guard let fromState = resolution.state else {
            setLastError("No Active Context — tap a STATE bubble.")
            return false
        }
        activateAuthoringStateIfNeeded(resolution)

        guard let actor = localActorIdentifier(for: fromState), actor == fromState.currentPlayer else {
            setLastError("Only current player can publish canonical STATE.")
            return false
        }

        guard let setupIntent = SetupInteractionResolver.draftIntent(
            state: fromState,
            actingAs: actor,
            target: target
        ) else {
            setLastError("Selected setup target is not legal.")
            return false
        }

        preparedAction = true

        do {
            try applyAndPublishSetupIntent(
                setupIntent,
                from: fromState,
                actor: actor,
                successStatus: "Published setup placement"
            )
            return true
        } catch {
            setLastError("Setup placement failed: \(error.localizedDescription)")
            return false
        }
    }

    @discardableResult
    func publishTurnState(for actionKind: GameActionDockItem.Kind) -> Bool {
        let diagnosticAnchor = selectedState
        var preparedAction = false
        defer {
            if !preparedAction {
                recordReliability(state: diagnosticAnchor, boundary: .eligibility, outcome: .rejected,
                                  action: .dock(actionKind))
            }
        }

        guard let draft = immediateTurnIntent(for: actionKind) else {
            return false
        }

        preparedAction = true

        do {
            try applyAndPublishTurnIntent(draft, successStatus: successStatus(for: draft.intent))
            return true
        } catch {
            setLastError("Turn action failed: \(error.localizedDescription)")
            return false
        }
    }

    func publishDiceRoll() -> GameDiceRollResult? {
        guard let draft = immediateTurnIntent(for: .roll) else {
            recordReliability(state: selectedState, boundary: .eligibility, outcome: .rejected, action: .roll)
            return nil
        }

        do {
            let resultingState = try applyAndPublishTurnIntent(
                draft,
                successStatus: successStatus(for: draft.intent)
            )
            guard let roll = resultingState.turnState?.lastRoll else {
                return nil
            }
            return GameDiceRollResult(first: roll.d1, second: roll.d2)
        } catch {
            setLastError("Turn action failed: \(error.localizedDescription)")
            return nil
        }
    }

    func previewDiceRoll() -> GameDiceRollResult? {
        guard let draft = immediateTurnIntent(for: .roll) else {
            return nil
        }

        do {
            let resolution = actionAuthoringStateResolution(for: draft.anchorGameId)
            guard let fromState = resolution.state ?? selectedState, draft.matches(fromState) else {
                return nil
            }
            let resultingState = try ULS_CoreGame.apply(
                intent: draft.intent,
                to: fromState,
                actor: draft.actor
            )
            guard let roll = resultingState.turnState?.lastRoll else {
                return nil
            }
            return GameDiceRollResult(first: roll.d1, second: roll.d2)
        } catch {
            setLastError("Turn action failed: \(error.localizedDescription)")
            return nil
        }
    }

    @discardableResult
    func publishTurnState(for target: GameBoardTarget, mode: GameMode) -> Bool {
        let diagnosticAnchor = selectedState
        var preparedAction = false
        defer {
            if !preparedAction {
                recordReliability(state: diagnosticAnchor, boundary: .eligibility, outcome: .rejected,
                                  action: mode == .robberMove || mode == .robberVictim ? .robber : .build)
            }
        }

        let resolution = actionAuthoringStateResolution()
        let authoringState = resolution.state
        let draft: TurnActionDraft?
        let failureMessage: String

        switch mode {
        case .buildRoad, .buildSettlement, .buildCity:
            draft = TurnInteractionResolver.draftBuildIntent(
                state: authoringState,
                actingAs: localActorIdentifier(for: authoringState),
                mode: mode,
                target: target
            )
            failureMessage = "Selected build target is not legal."
        case .robberMove:
            draft = TurnInteractionResolver.draftRobberMoveIntent(
                state: authoringState,
                actingAs: localActorIdentifier(for: authoringState),
                target: target
            )
            failureMessage = "Selected robber tile is not legal."
        case .robberVictim:
            draft = TurnInteractionResolver.draftStealVictimIntent(
                state: authoringState,
                actingAs: localActorIdentifier(for: authoringState),
                target: target
            )
            failureMessage = "Selected robber victim is not legal."
        default:
            draft = nil
            failureMessage = "Selected turn target is not legal."
        }

        guard let draft else {
            setLastError(failureMessage)
            return false
        }
        activateAuthoringStateIfNeeded(resolution)

        preparedAction = true
        if stageStealChoice(draft) { return true }

        do {
            try applyAndPublishTurnIntent(draft, successStatus: successStatus(for: draft.intent))
            return true
        } catch {
            setLastError("Turn action failed: \(error.localizedDescription)")
            return false
        }
    }

    @discardableResult
    func handleDiscardFlowAction(discarded: ResourceHandV1) -> Bool {
        let diagnosticAnchor = selectedState
        var preparedAction = false
        defer {
            if !preparedAction {
                recordReliability(state: diagnosticAnchor, boundary: .eligibility, outcome: .rejected, action: .discard)
            }
        }

        let resolution = actionAuthoringStateResolution()
        guard let state = resolution.state else {
            setLastError("No Active Context — tap a STATE bubble.")
            return false
        }
        activateAuthoringStateIfNeeded(resolution)

        guard let actor = localActorIdentifier(for: state) else {
            setLastError("Missing local participant identifier.")
            return false
        }

        guard let draft = TurnInteractionResolver.draftDiscardIntent(
            state: state,
            actingAs: actor,
            discarded: discarded
        ) else {
            setLastError("No valid discard action is currently available.")
            return false
        }

        preparedAction = true

        do {
            try applyAndPublishTurnIntent(draft, successStatus: successStatus(for: draft.intent))
            return true
        } catch {
            setLastError("Discard publication failed: \(error.localizedDescription)")
            return false
        }
    }

    @discardableResult
    func publishTradeOffer(
        give: ResourceHandV1,
        receive: ResourceHandV1,
        targetPlayers: [String]
    ) -> Bool {
        let diagnosticAnchor = selectedState
        var preparedAction = false
        defer {
            if !preparedAction {
                recordReliability(state: diagnosticAnchor, boundary: .eligibility, outcome: .rejected, action: .trade)
            }
        }

        let resolution = actionAuthoringStateResolution()
        guard let draft = TradeInteractionResolver.draftTradeOfferIntent(
            state: resolution.state,
            actingAs: localActorIdentifier(for: resolution.state),
            give: give,
            receive: receive,
            targetPlayers: targetPlayers
        ) else {
            setLastError("Selected trade offer is not legal.")
            return false
        }
        activateAuthoringStateIfNeeded(resolution)

        preparedAction = true

        do {
            try applyAndPublishTurnIntent(draft, successStatus: "Published trade offer")
            return true
        } catch {
            setLastError("Trade offer failed: \(error.localizedDescription)")
            return false
        }
    }

    @discardableResult
    func publishMaritimeTrade(give: ResourceHandV1, receive: ResourceHandV1) -> Bool {
        let diagnosticAnchor = selectedState
        var preparedAction = false
        defer {
            if !preparedAction {
                recordReliability(state: diagnosticAnchor, boundary: .eligibility, outcome: .rejected, action: .trade)
            }
        }

        let resolution = actionAuthoringStateResolution()
        guard let draft = TradeInteractionResolver.draftMaritimeTradeIntent(
            state: resolution.state,
            actingAs: localActorIdentifier(for: resolution.state),
            give: give,
            receive: receive
        ) else {
            setLastError("Selected maritime trade is not legal.")
            return false
        }
        activateAuthoringStateIfNeeded(resolution)

        preparedAction = true

        do {
            try applyAndPublishTurnIntent(draft, successStatus: "Published maritime trade")
            return true
        } catch {
            setLastError("Maritime trade failed: \(error.localizedDescription)")
            return false
        }
    }

    @discardableResult
    func sendAcceptTradeResponse() -> Bool {
        let diagnosticAnchor = selectedState
        var preparedAction = false
        defer {
            if !preparedAction {
                recordReliability(state: diagnosticAnchor, boundary: .eligibility, outcome: .rejected, action: .trade)
            }
        }

        let resolution = actionAuthoringStateResolution()
        let actingAs = localActorIdentifier(for: resolution.state)
        guard let draft = TradeInteractionResolver.draftAcceptTradeIntent(
            state: resolution.state,
            actingAs: actingAs
        ) else {
            #if DEBUG
            let diagnostic = TradeAcceptEligibilityResolver.diagnostic(
                state: resolution.state,
                actingAs: actingAs
            )
            print("[Unlucky Sevens] Trade accept rejected \(diagnostic.diagnosticValue)")
            #endif
            setLastError("No legal trade accept is available.")
            return false
        }
        activateAuthoringStateIfNeeded(resolution)

        preparedAction = true

        do {
            try publishTradeResponse(draft)
            return true
        } catch {
            setLastError("Accept trade failed: \(error.localizedDescription)")
            return false
        }
    }

    @discardableResult
    func sendDeclineTradeResponse() -> Bool {
        let diagnosticAnchor = selectedState
        var preparedAction = false
        defer {
            if !preparedAction {
                recordReliability(state: diagnosticAnchor, boundary: .eligibility, outcome: .rejected, action: .trade)
            }
        }

        let resolution = actionAuthoringStateResolution()
        guard let draft = TradeInteractionResolver.draftDeclineTradeIntent(
            state: resolution.state,
            actingAs: localActorIdentifier(for: resolution.state)
        ) else {
            setLastError("No legal trade decline is available.")
            return false
        }
        activateAuthoringStateIfNeeded(resolution)

        preparedAction = true

        do {
            try publishTradeResponse(draft)
            return true
        } catch {
            setLastError("Decline trade failed: \(error.localizedDescription)")
            return false
        }
    }

    @discardableResult
    func sendCounterTradeResponse(give: ResourceHandV1, receive: ResourceHandV1) -> Bool {
        let diagnosticAnchor = selectedState
        var preparedAction = false
        defer {
            if !preparedAction {
                recordReliability(state: diagnosticAnchor, boundary: .eligibility, outcome: .rejected, action: .trade)
            }
        }

        let resolution = actionAuthoringStateResolution()
        guard let draft = TradeInteractionResolver.draftCounterTradeIntent(
            state: resolution.state,
            actingAs: localActorIdentifier(for: resolution.state),
            give: give,
            receive: receive
        ) else {
            setLastError("No legal counter trade is available.")
            return false
        }
        activateAuthoringStateIfNeeded(resolution)

        preparedAction = true

        do {
            try publishTradeResponse(draft)
            return true
        } catch {
            setLastError("Counter trade failed: \(error.localizedDescription)")
            return false
        }
    }

    @discardableResult
    func handleDevCardAction(_ action: GameDevCardActionKind, inspectedHash: String? = nil) -> Bool {
        let diagnosticAnchor = selectedState
        var preparedAction = false
        defer {
            if !preparedAction {
                recordReliability(state: diagnosticAnchor, boundary: .eligibility, outcome: .rejected, action: .developmentCard)
            }
        }

        switch action {
        case .buyDevCard:
            let resolution = actionAuthoringStateResolution()
            guard let expected = inspectedHash ?? diagnosticAnchor?.stateHash,
                  resolution.state?.stateHash == expected else {
                setLastError("The game changed. Check the latest turn before buying.")
                return false
            }
            guard let draft = DevCardInteractionResolver.draftBuyDevCardIntent(
                state: resolution.state,
                actingAs: localActorIdentifier(for: resolution.state)
            ) else {
                setLastError("Selected dev-card action is not legal.")
                return false
            }
            activateAuthoringStateIfNeeded(resolution)
            preparedAction = true
            do {
                let before = GameDevCardPanelModelBuilder.build(state: resolution.state, actingAs: draft.actor)
                try applyAndPublishTurnIntent(draft, successStatus: "Published dev-card purchase", onAccepted: { [weak self] accepted in
                    guard let self, self.selectedState?.gameId == accepted.gameId else { return }
                    let after = GameDevCardPanelModelBuilder.build(state: accepted, actingAs: draft.actor)
                    self.devPurchaseTutorialKind = GameDevPurchaseTutorial.newKind(before: before, after: after)
                    self.devPurchaseTutorialHash = accepted.stateHash
                    self.devPurchaseTutorialPanel = after
                    self.devPurchaseTutorialToken += 1
                })
                return true
            } catch {
                setLastError("Dev-card action failed: \(error.localizedDescription)")
                return false
            }
        case .revealVictoryPoint:
            let resolution = actionAuthoringStateResolution()
            guard let draft = DevCardInteractionResolver.draftRevealVictoryPointIntent(
                state: resolution.state,
                actingAs: localActorIdentifier(for: resolution.state)
            ) else {
                setLastError("Selected dev-card action is not legal.")
                return false
            }
            activateAuthoringStateIfNeeded(resolution)
            preparedAction = true
            do {
                try applyAndPublishTurnIntent(draft, successStatus: "Published victory-point reveal")
                return true
            } catch {
                setLastError("Dev-card action failed: \(error.localizedDescription)")
                return false
            }
        case .playKnight, .playMonopoly, .playYearOfPlenty, .playRoadBuilding:
            setLastError("Selected dev-card action needs additional choices first.")
            return false
        }
    }

    @discardableResult
    func publishDevCardDraft(_ draft: GameDevCardDraft) -> Bool {
        let diagnosticAnchor = selectedState
        var preparedAction = false
        defer {
            if !preparedAction {
                recordReliability(state: diagnosticAnchor, boundary: .eligibility, outcome: .rejected, action: .developmentCard)
            }
        }

        let resolution = actionAuthoringStateResolution()
        let authoringState = resolution.state
        let authoringActor = localActorIdentifier(for: authoringState)
        let draftAction: TurnActionDraft?
        let successStatus: String

        switch draft {
        case let .knight(tileID, victimPlayer):
            guard let tileID else {
                setLastError("Knight play needs a robber tile.")
                return false
            }
            draftAction = DevCardInteractionResolver.draftPlayKnightIntent(
                state: authoringState,
                actingAs: authoringActor,
                tileID: tileID,
                victimPlayer: victimPlayer
            )
            successStatus = "Published knight play"
        case let .monopoly(resource):
            guard let resource else {
                setLastError("Monopoly needs a selected resource.")
                return false
            }
            draftAction = DevCardInteractionResolver.draftPlayMonopolyIntent(
                state: authoringState,
                actingAs: authoringActor,
                resource: resource
            )
            successStatus = "Published monopoly play"
        case let .yearOfPlenty(first, second):
            guard let first, let second else {
                setLastError("Year of Plenty needs two resources.")
                return false
            }
            draftAction = DevCardInteractionResolver.draftPlayYearOfPlentyIntent(
                state: authoringState,
                actingAs: authoringActor,
                firstResource: first,
                secondResource: second
            )
            successStatus = "Published year-of-plenty play"
        case let .roadBuilding(firstEdgeID, secondEdgeID):
            guard let firstEdgeID, let secondEdgeID else {
                setLastError("Road Building needs two roads.")
                return false
            }
            draftAction = DevCardInteractionResolver.draftPlayRoadBuildingIntent(
                state: authoringState,
                actingAs: authoringActor,
                firstEdgeID: firstEdgeID,
                secondEdgeID: secondEdgeID
            )
            successStatus = "Published road-building play"
        }

        guard let draftAction else {
            setLastError("Selected dev-card action is not legal.")
            return false
        }
        activateAuthoringStateIfNeeded(resolution)

        preparedAction = true
        if stageStealChoice(draftAction) { return true }

        do {
            try applyAndPublishTurnIntent(draftAction, successStatus: successStatus)
            return true
        } catch {
            setLastError("Dev-card action failed: \(error.localizedDescription)")
            return false
        }
    }

    @discardableResult
    func publishRobberVictimState(victimPlayer: String) -> Bool {
        let diagnosticAnchor = selectedState
        var preparedAction = false
        defer {
            if !preparedAction {
                recordReliability(state: diagnosticAnchor, boundary: .eligibility, outcome: .rejected, action: .robber)
            }
        }

        let resolution = actionAuthoringStateResolution()
        guard let draft = TurnInteractionResolver.draftStealVictimIntent(
            state: resolution.state,
            actingAs: localActorIdentifier(for: resolution.state),
            victimPlayer: victimPlayer
        ) else {
            setLastError("Selected robber victim is not legal.")
            return false
        }
        activateAuthoringStateIfNeeded(resolution)

        preparedAction = true
        if stageStealChoice(draft) { return true }

        do {
            try applyAndPublishTurnIntent(draft, successStatus: successStatus(for: draft.intent))
            return true
        } catch {
            setLastError("Steal selection failed: \(error.localizedDescription)")
            return false
        }
    }

    private func stageStealChoice(_ draft: TurnActionDraft) -> Bool {
        let victim: String
        switch draft.intent {
        case let .selectStealVictim(victimPlayer): victim = victimPlayer
        case let .playKnight(_, victimPlayer?): victim = victimPlayer
        default: return false
        }
        // An existing choice owns this interaction until accepted or dismissed.
        guard stealPresentation == nil else { return true }
        guard !isSendingGameUpdate, let state = selectedState, draft.matches(state),
              localActorIdentifier(for: state) == draft.actor,
              let hand = state.visibleResourceHands(for: draft.actor).first(where: { $0.player == victim }) else { return false }
        let bonus = state.desertBonus(for: draft.intent)
        let cardCount = hand.totalCount + (bonus?.recipients.contains(victim) == true ? 1 : 0)
        guard cardCount > 0 else { return false }
        pendingStealDraft = draft
        acceptedStealHash = nil
        stealPresentation = GameStealPresentation(
            id: UUID(), victimName: PlayerPseudonymResolver.displayName(for: victim, in: state),
            cardCount: min(cardCount, 5), phase: .choosing
        )
        return true
    }

    /// Card position is deliberately absent: Core determines the random resource.
    func chooseStealCard() {
        guard let presentation = stealPresentation, let draft = pendingStealDraft else { return }
        switch presentation.phase {
        case .choosing, .failed: break
        case .sending, .revealed: return
        }
        let resolution = actionAuthoringStateResolution(for: draft.anchorGameId)
        guard let state = resolution.state, draft.matches(state),
              localActorIdentifier(for: state) == draft.actor,
              selectedState?.gameId == draft.anchorGameId else {
            clearStealPresentation()
            return
        }
        let hand = state.resourcesByPlayer[draft.actor] ?? .zero
        let before: ResourceHandV1
        if let bonus = state.desertBonus(for: draft.intent), bonus.recipients.contains(draft.actor) {
            before = hand.addingOne(for: bonus.resource)
        } else {
            before = hand
        }
        stealPresentation?.phase = .sending
        do {
            try applyAndPublishTurnIntent(draft, successStatus: successStatus(for: draft.intent), onFailure: { [weak self] in
                self?.failStealChoice(id: presentation.id)
            }, onAccepted: { [weak self] accepted in
                guard let self, self.stealPresentation?.id == presentation.id,
                      self.selectedState?.gameId == draft.anchorGameId,
                      self.localActorIdentifier(for: self.selectedState) == draft.actor else { return }
                guard let resource = GameStealPresentation.stolenResource(
                    before: before, after: accepted.resourcesByPlayer[draft.actor] ?? .zero
                ) else {
                    self.clearStealPresentation()
                    return
                }
                self.acceptedStealHash = accepted.stateHash
                self.stealPresentation?.phase = .revealed(resource)
            })
        } catch {
            failStealChoice(id: presentation.id)
            setLastError("Steal was not sent. Try again.")
        }
    }

    private func failStealChoice(id: UUID) {
        guard stealPresentation?.id == id else { return }
        stealPresentation?.phase = .failed("Couldn’t send. Tap a card to try again.")
    }

    func dismissStealPresentation(id: UUID) {
        guard stealPresentation?.id == id,
              case .revealed = stealPresentation?.phase else { return }
        clearStealPresentation()
    }

    func cancelStealChoice() {
        guard let phase = stealPresentation?.phase else { return }
        switch phase {
        case .choosing, .failed: clearStealPresentation()
        case .sending, .revealed: break
        }
    }

    private func clearStealPresentation() {
        stealPresentation = nil
        pendingStealDraft = nil
        acceptedStealHash = nil
    }

    private func applyAndPublishSetupIntent(
        _ setupIntent: SetupIntentV1,
        from fromState: CoreGameStateV1,
        actor: String,
        successStatus: String
    ) throws {
        let toState: CoreGameStateV1
        do {
            toState = try ULS_CoreGame.apply(intent: setupIntent, to: fromState, actor: actor)
            try validateTransition(from: fromState, to: toState, actor: actor)
        } catch {
            recordReliability(state: fromState, boundary: .eligibility, outcome: .rejected, action: .setup)
            throw error
        }
        recordReliability(state: fromState, boundary: .eligibility, outcome: .accepted, action: .setup)

        let payload = try jsonString(from: toState)
        let envelope = EnvelopeV2(kind: .state, body: .state(payload: payload))
        try sendStateUpdate(
            envelope,
            bubbleCopy: TranscriptBubbleCopyBuilder.setupIntent(
                setupIntent,
                resultingState: toState,
                actor: actor
            ),
            state: toState,
            successStatus: successStatus, diagnosticAction: .setup
        )
    }

    private func decodeSelectedMessage(
        _ message: MSMessage?,
        trigger: TranscriptSelectionTrigger
    ) -> Bool {
        #if DEBUG
        print(
            "[Unlucky Sevens] host-boundary "
                + TranscriptTransportSupport.hostBoundaryDiagnostic(
                    trigger: trigger,
                    message: message,
                    localParticipantIdentifier: localParticipantIdentifier()
                )
        )
        #endif

        if
            trigger == .selectionPoll,
            let message,
            let signature = selectionSignature(for: message),
            signature == lastResolvedSelectionSignature
        {
            return false
        }

        guard let message else {
            recordReliability(state: selectedState, boundary: .stateSelection, outcome: .unavailable,
                              trigger: trigger, sessionPresent: false)
            selectedTranscriptGameId = nil
            selectionStatus = "No message selected"
            if selectedState == nil {
                resetDisplayedFields()
            }
            return true
        }

        guard let encodedEnvelope = payloadValue(from: message) else {
            recordReliability(state: selectedState, boundary: .stateSelection, outcome: .unavailable,
                              trigger: trigger, sessionPresent: message.session != nil)
            selectedTranscriptGameId = nil
            selectionStatus = "Selected message has no transport payload"
            if selectedState == nil {
                resetDisplayedFields()
            }
            setLastError("Missing message payload.")
            return true
        }

        do {
            let envelope = try decode(encodedEnvelope.payload)
            try apply(
                envelope: envelope,
                message: message,
                source: encodedEnvelope.source,
                trigger: trigger
            )
            lastResolvedSelectionSignature = selectionSignature(for: message)
            setLastError(nil)
            return false
        } catch {
            recordReliability(state: selectedState, boundary: .stateSelection, outcome: .failed,
                              trigger: trigger, sessionPresent: message.session != nil)
            selectedTranscriptGameId = nil
            selectionStatus = "Failed to decode selected message"
            if selectedState == nil {
                resetDisplayedFields()
            }
            setLastError(playerFacingRecoveryErrorMessage(for: error))
            return false
        }
    }

    private func apply(
        envelope: EnvelopeV2,
        message: MSMessage,
        source: TranscriptPayloadSource,
        trigger: TranscriptSelectionTrigger
    ) throws {
        let payload: String
        switch envelope.body {
        case let .state(value):
            payload = value
        }

        let state = try decodePayload(CoreGameStateV1.self, from: payload)
        let knownState = latestKnownStatesByGameId[state.gameId] ?? gameLedgerStore.latestState(for: state.gameId)
        try validateCanonicalSnapshot(state, knownState: knownState)
        if state.phase == .lobby {
            // Setup is a causal close barrier, even after its old lobby evidence is pruned.
            if let known = gameLedgerStore.latestState(for: state.gameId), known.phase != .lobby { return }
            do {
                _ = try LobbyPublicationReceiptValidator.validate(
                    state: state,
                    observedStates: gameLedgerStore.lobbyStates(for: state.gameId)
                )
            } catch {
                pendingLobbyReceipts.removeAll { $0.state.stateHash == state.stateHash && $0.state.gameId == state.gameId }
                pendingLobbyReceipts.append(.init(state: state, envelope: envelope, message: message, source: source))
                if pendingLobbyReceipts.count > 32 { pendingLobbyReceipts.removeFirst() }
                recordReliability(state: state, boundary: .stateSelection, outcome: .rejected,
                                  trigger: trigger, sessionPresent: message.session != nil)
                throw error
            }
        } else {
            pendingLobbyReceipts.removeAll { $0.state.gameId == state.gameId }
        }
        selectedTranscriptGameId = state.gameId
        let didReceiveDisposition = didReceiveDisposition(
            for: state.gameId,
            trigger: trigger
        )
        latestKnownStatesByGameId = TranscriptStateSelection.recording(
            state,
            in: latestKnownStatesByGameId,
            convergenceContextsByGameId: &convergenceContextsByGameId
        )
        gameLedgerStore.record(
            state: state,
            localActor: localActorIdentifier(for: state)
        )
        refreshRecoveredGames()
        stateSessionsByGameId[state.gameId] = message.session
        let transcriptActiveSource: TranscriptActiveContextSource?
        switch activeSource {
        case .selectedBubble:
            transcriptActiveSource = .selectedBubble
        case .receivedMessage:
            transcriptActiveSource = .receivedMessage
        case .latestKnownState:
            transcriptActiveSource = .latestKnownState
        case .lastSentState:
            transcriptActiveSource = .lastSentState
        case .localLedgerState:
            transcriptActiveSource = .localLedgerState
        case .uxTesting:
            transcriptActiveSource = nil
        case nil:
            transcriptActiveSource = nil
        }

        let stateSelection = TranscriptStateSelection.resolve(
            decodedState: state,
            latestKnownStatesByGameId: latestKnownStatesByGameId,
            activeState: selectedState,
            activeSource: transcriptActiveSource,
            source: source,
            trigger: trigger,
            convergenceContext: convergenceContextsByGameId[state.gameId] ?? .init()
        )

        if
            didReceiveDisposition == .applyToActiveContext,
            stateSelection.shouldActivate
        {
            let activationSource: ActiveContextSource = switch trigger {
            case .didReceive:
                .receivedMessage
            case .didSelect, .selectionPoll, .viewDidLoad, .reload:
                .selectedBubble
            }
            setActiveContext(stateSelection.preferredState, source: activationSource)
        }

        recordReliability(
            state: state, boundary: .stateSelection,
            outcome: selectedState?.gameId == state.gameId && selectedState?.stateHash == state.stateHash
                ? .accepted : .observed,
            trigger: trigger, sessionPresent: message.session != nil
        )

        if didReceiveDisposition == .storeInLedgerOnly {
            selectionStatus = "Stored received game rev\(stateSelection.preferredState.rev) for another game"
        } else {
            selectionStatus = stateSelection.selectionStatus
        }

        refreshStaleContextWarning()
        if didReceiveDisposition == .applyToActiveContext {
            _ = publishLobbyReconciliationIfNeeded(from: selectedState)
        }
        drainPendingLobbyReceipts()
    }

    private func drainPendingLobbyReceipts() {
        guard !isDrainingLobbyReceipts else { return }
        isDrainingLobbyReceipts = true
        defer { isDrainingLobbyReceipts = false }
        // Each successful pass removes one of at most 32 candidates. Invalid candidates
        // remain quarantined; a later parent/claim can make them independently verifiable.
        while let index = pendingLobbyReceipts.firstIndex(where: {
            (try? LobbyPublicationReceiptValidator.validate(
                state: $0.state, observedStates: gameLedgerStore.lobbyStates(for: $0.state.gameId)
            )) != nil
        }) {
            let pending = pendingLobbyReceipts.remove(at: index)
            try? apply(envelope: pending.envelope, message: pending.message,
                       source: pending.source, trigger: .didReceive)
        }
    }

    private func setActiveContext(_ state: CoreGameStateV1, source: ActiveContextSource) {
        if selectedState?.gameId != state.gameId || selectedState?.stateHash != state.stateHash {
            nudgeDraft.invalidate()
        }
        if let draft = pendingStealDraft,
           draft.actor != localActorIdentifier(for: state)
            || draft.anchorGameId != state.gameId
            || (state.stateHash != draft.anchorHash && state.stateHash != acceptedStealHash) {
            clearStealPresentation()
        }
        latestKnownStatesByGameId = TranscriptStateSelection.recording(
            state,
            in: latestKnownStatesByGameId,
            convergenceContextsByGameId: &convergenceContextsByGameId
        )
        if let previous = selectedState, previous.stateHash != state.stateHash {
            if previous.gameId == state.gameId, previous.stateHash == state.prevHash,
               let tile = state.board?.robberTile, let bonus = previous.desertBonus(landingOn: tile) {
                desertNotice = bonus.publicDescription
            } else {
                desertNotice = nil
            }
        }
        selectedState = state
        savedCatchUp = localActorIdentifier(for: state).flatMap { gameLedgerStore.catchUp(for: state, viewer: $0) }
        activeSource = source
        gameLedgerStore.markActiveGame(state.gameId)
        refreshRecoveredGames()
        syncLobbyDisplayNameDraft(with: state)
        refreshActiveContextMetadata()
        refreshStaleContextWarning()

        let payloadSource: TranscriptPayloadSource
        switch source {
        case .selectedBubble:
            payloadSource = .url
        case .receivedMessage:
            payloadSource = .url
        case .latestKnownState:
            payloadSource = .url
        case .lastSentState:
            payloadSource = .local
        case .localLedgerState:
            payloadSource = .localCache
        case .uxTesting:
            payloadSource = .local
        }
        render(state: state, source: payloadSource)
    }

    private func syncLobbyDisplayNameDraft(with state: CoreGameStateV1?) {
        lobbyDisplayNameDraft = LobbyDisplayNameDraftResolver.resolve(
            state: state,
            localParticipant: localParticipantIdentifier(),
            preferredDisplayName: lobbyDisplayNamePreferenceStore.load() ?? ""
        )
    }

    private func refreshActiveContextMetadata() {
        activeContextSource = activeSource?.label ?? "-"
    }

    private func refreshStaleContextWarning() {
        guard
            let active = selectedState,
            let latest = TranscriptStateSelection.latestKnownState(
                for: active.gameId,
                in: latestKnownStatesByGameId
            ),
            latest.rev > active.rev
        else {
            staleContextWarning = "-"
            return
        }
        staleContextWarning = "A newer update is available for this game."
    }

    private func didReceiveDisposition(
        for incomingGameId: String?,
        trigger: TranscriptSelectionTrigger
    ) -> TranscriptDidReceiveDisposition {
        TranscriptDidReceiveContract.disposition(
            trigger: trigger,
            incomingGameId: incomingGameId,
            currentGameId: currentGameId()
        )
    }

    func canResignCurrentGame() -> Bool {
        currentGameActionIsAvailable(.resign)
    }

    func resignCurrentGame() {
        publishCurrentGameLifecycleChange(
            action: .resign,
            receipt: { state, actor in
                TranscriptBubbleCopyBuilder.resignation(resultingState: state, actor: actor)
            },
            successStatus: "Published resignation"
        )
    }

    func canProposeDrawInCurrentGame() -> Bool {
        currentGameActionIsAvailable(.proposeDraw)
    }

    func proposeDrawInCurrentGame() {
        publishCurrentGameLifecycleChange(
            action: .proposeDraw,
            receipt: { state, actor in
                TranscriptBubbleCopyBuilder.drawProposed(
                    resultingState: state,
                    actor: actor
                )
            },
            successStatus: "Published draw proposal"
        )
    }

    func canVoteOnDrawInCurrentGame() -> Bool {
        currentGameActionIsAvailable(.voteOnDraw(approve: true))
    }

    func voteOnDrawInCurrentGame(approve: Bool) {
        publishCurrentGameLifecycleChange(
            action: .voteOnDraw(approve: approve),
            receipt: { state, actor in
                TranscriptBubbleCopyBuilder.drawVote(
                    resultingState: state,
                    actor: actor,
                    approved: approve
                )
            },
            successStatus: approve ? "Published draw approval" : "Published draw rejection"
        )
    }

    func canHostEndCurrentGame() -> Bool {
        currentGameActionIsAvailable(.hostEnd)
    }

    func currentGameLifecycleUnavailableMessage() -> String? {
        let state = selectedState
        let actor = localActorIdentifier(for: state)
        let hasAvailableAction = canProposeDrawInCurrentGame()
            || canVoteOnDrawInCurrentGame()
            || canResignCurrentGame()
            || canHostEndCurrentGame()
        let hasCompatibleActiveConversation = state.map {
            hasBoundSession(for: $0.gameId) && isCompatibleWithActiveConversation($0)
        } ?? false

        return GameLifecycleMenuGuidance.message(
            hasCurrentGame: state != nil,
            hasLocalActor: actor != nil,
            hasCompatibleActiveConversation: hasCompatibleActiveConversation,
            hasAvailableAction: hasAvailableAction
        )
    }

    func shouldOfferDrawBeforeEndingCurrentGame() -> Bool {
        GameLifecycleActionResolver.shouldOfferDrawBeforeHostEnd(
            state: selectedState
        )
    }

    func hostEndCurrentGame() {
        publishCurrentGameLifecycleChange(
            action: .hostEnd,
            receipt: { state, actor in
                TranscriptBubbleCopyBuilder.hostEnded(
                    resultingState: state,
                    actor: actor
                )
            },
            successStatus: "Published host end"
        )
    }

    private func publishCurrentGameLifecycleChange(
        action: GameLifecycleAction,
        receipt: (CoreGameStateV1, String) -> TranscriptBubbleCopy,
        successStatus: String
    ) {
        guard
            let fromState = selectedState,
            let actor = localActorIdentifier(for: fromState),
            hasBoundSession(for: fromState.gameId),
            isCompatibleWithActiveConversation(fromState)
        else {
            recordReliability(state: selectedState, boundary: .recovery, outcome: .unavailable, action: .lifecycle)
            setLastError("Open this game from its Messages bubble before taking that action.")
            return
        }

        var preparedAction = false
        do {
            let draft = try GameLifecycleActionResolver.prepare(
                action: action,
                state: fromState,
                actor: actor
            )
            preparedAction = true
            recordReliability(state: fromState, boundary: .eligibility, outcome: .accepted, action: .lifecycle)
            let payload = try jsonString(from: draft.resultingState)
            let envelope = EnvelopeV2(kind: .state, body: .state(payload: payload))
            try sendStateUpdate(
                envelope,
                bubbleCopy: receipt(draft.resultingState, actor),
                state: draft.resultingState,
                successStatus: successStatus, diagnosticAction: .lifecycle
            )
        } catch {
            if !preparedAction {
                recordReliability(state: selectedState, boundary: .eligibility, outcome: .rejected, action: .lifecycle)
            }
            setLastError("Game action failed: \(error.localizedDescription)")
        }
    }

    private func currentGameActionIsAvailable(_ action: GameLifecycleAction) -> Bool {
        let state = selectedState
        return GameLifecycleActionResolver.isAvailable(
            action: action,
            state: state,
            actor: localActorIdentifier(for: state),
            hasCompatibleActiveConversation: state.map {
                hasBoundSession(for: $0.gameId) && isCompatibleWithActiveConversation($0)
            } ?? false
        )
    }

    private func hasBoundSession(for gameId: String) -> Bool {
        #if DEBUG
        if uxTestingIsActive { return true }
        #endif

        if stateSessionsByGameId[gameId] != nil { return true }
        guard let selectedMessage = activeConversation?.selectedMessage else { return false }
        return selectedMessage.session != nil && gameIdEncodedInMessage(selectedMessage) == gameId
    }

    private func cacheLocalLedgerStateRecord(_ data: Data) {
        guard allowsLocalLedgerStateRecovery else {
            return
        }
        guard
            let cached = try? JSONDecoder().decode(LocalLedgerStateRecord.self, from: data),
            let gameId = cached.gameId,
            let state = try? decodePayload(CoreGameStateV1.self, from: cached.payload),
            state.gameId == gameId
        else {
            return
        }
        gameLedgerStore.record(
            state: state,
            localActor: localActorIdentifier(for: state)
        )
        refreshRecoveredGames()
    }

    private func localLedgerState() -> CoreGameStateV1? {
        guard allowsLocalLedgerStateRecovery else {
            return nil
        }
        if let lastActiveGameId = currentGameId() ?? gameLedgerStore.lastActiveGameId() {
            return gameLedgerStore.latestState(for: lastActiveGameId)
        }
        return gameLedgerStore.mostRecentState()
    }

    private func localLedgerStateForIntentContext(gameId: String) -> CoreGameStateV1? {
        if let latestState = gameLedgerStore.latestState(for: gameId) {
            return latestState
        }

        guard let fallback = localLedgerState(), fallback.gameId == gameId else {
            return nil
        }

        return fallback
    }

    private func actionAuthoringStateResolution(
        for gameId: String? = nil
    ) -> ActionAuthoringStateResolution {
        let resolvedGameId = gameId ?? selectedState?.gameId
        #if DEBUG
        if uxTestingIsActive {
            let fixtureState = selectedState.flatMap { state in
                resolvedGameId == nil || state.gameId == resolvedGameId ? state : nil
            }
            return ActionAuthoringStateResolution(
                state: fixtureState,
                source: fixtureState == nil ? nil : .selectedState,
                prefersRecoveredState: false
            )
        }
        #endif
        return ActionAuthoringStateResolver.resolve(
            gameId: resolvedGameId,
            selectedState: selectedState,
            latestKnownStatesByGameId: latestKnownStatesByGameId,
            localLedgerState: resolvedGameId.flatMap(localLedgerStateForIntentContext(gameId:)),
            convergenceContext: resolvedGameId.flatMap { convergenceContextsByGameId[$0] } ?? .init()
        )
    }

    private func activateAuthoringStateIfNeeded(_ resolution: ActionAuthoringStateResolution) {
        guard
            resolution.prefersRecoveredState,
            let state = resolution.state,
            let source = resolution.source,
            shouldRecoverActiveContext(to: state)
        else {
            return
        }

        setActiveContext(state, source: resolvedActiveContextSource(for: source))
    }

    private func updateGameplayShellProjection(_ projection: GameShellProjection) {
        if gameplayShellProjection != projection {
            gameplayShellProjection = projection
        }
    }

    private func render(state: CoreGameStateV1, source: TranscriptPayloadSource) {
        selectionStatus = "Decoded game rev\(state.rev) via \(source.label)"
        let actor = localActorIdentifier()
        updateGameplayShellProjection(
            GameShellProjectionBuilder.build(
                state: state,
                actingAs: actor,
                actionAvailability: shellActionAvailability,
                modeAvailability: shellModeAvailability
            )
        )
        #if DEBUG
        gameplayShellDiagnostics = GameShellProjectionDiagnosticsBuilder.build(
            state: state,
            actingAs: actor
        )
        #endif
    }

    private func resetDisplayedFields() {
        updateGameplayShellProjection(.empty)
        #if DEBUG
        gameplayShellDiagnostics = .empty
        #endif
    }

    private func canPublishNamedDevCardState(
        _ hasCard: (DevCardInventoryV1) -> Bool
    ) -> Bool {
        guard
            let state = selectedState,
            state.phase == .turn,
            state.turnState?.step.allowsDevCardPlay == true,
            let actor = localActorIdentifier(),
            actor == state.currentPlayer,
            !state.devCardActionPlayedThisTurn
        else {
            return false
        }
        return hasCard(state.devCardsByPlayer[actor] ?? .zero)
    }

    private func defaultKnightVictim(for tileID: Int, in state: CoreGameStateV1) -> String? {
        state.defaultKnightVictim(for: tileID, actor: state.currentPlayer)
    }

    private func defaultMonopolyResource(for actor: String, in state: CoreGameStateV1) -> ResourceV1? {
        state.defaultMonopolyResource(for: actor)
    }

    private func defaultYearOfPlentyResources(from state: CoreGameStateV1) -> (first: ResourceV1, second: ResourceV1)? {
        guard let selection = state.defaultYearOfPlentyResources() else {
            return nil
        }
        return (selection.first, selection.second)
    }

    private func defaultRoadBuildingEdges(for player: String, in state: CoreGameStateV1) -> (first: Int, second: Int)? {
        guard let edges = state.defaultRoadBuildingEdges(for: player) else {
            return nil
        }
        return (edges.firstEdgeID, edges.secondEdgeID)
    }

    private func firstLegalRoadEdge(for player: String, in state: CoreGameStateV1) -> Int? {
        state.firstLegalRoadEdge(for: player)
    }

    private func firstLegalSettlementNode(for player: String, in state: CoreGameStateV1) -> Int? {
        state.firstLegalSettlementNode(for: player)
    }

    private func firstUpgradeableCityNode(for player: String, in state: CoreGameStateV1) -> Int? {
        state.firstUpgradeableCityNode(for: player)
    }

    private func defaultMaritimeTrade(
        for actor: String,
        from state: CoreGameStateV1
    ) -> (give: ResourceHandV1, receive: ResourceHandV1, ratio: Int)? {
        guard let maritime = state.defaultMaritimeTrade(for: actor) else {
            return nil
        }
        return (
            give: maritime.give,
            receive: maritime.receive,
            ratio: maritime.ratio
        )
    }

    private func payloadValue(from message: MSMessage) -> TranscriptDecodedPayload? {
        TranscriptTransportSupport.decodePayload(from: message.url)
    }

    private let nudgeDraft = NudgeDraftTransaction()

    var waitingNudge: WaitingNudge? {
        guard let state = selectedState, let actor = localActorIdentifier(for: state),
              activeConversation != nil, isCompatibleWithActiveConversation(state)
        else { return nil }
        return WaitingNudge(state: state, viewer: actor)
    }

    func nudgeAvailableAt(_ nudge: WaitingNudge) -> Date? {
        nudge.availableAt(in: userDefaults)
    }

    func prepareNudge(_ nudge: WaitingNudge, completion: @escaping (NudgeDraftTransaction.Outcome) -> Void) {
        guard !isSendingGameUpdate, !isSendingInvite, !isReconcilingLobby,
              let conversation = activeConversation, waitingNudge == nudge,
              let latest = actionAuthoringStateResolution().state,
              latest.gameId == selectedState?.gameId, latest.stateHash == selectedState?.stateHash else {
            completion(.failed)
            return
        }
        guard let id = nudgeDraft.begin(nudge, defaults: userDefaults, completion: completion) else {
            completion(.cancelled)
            return
        }
        let confirmInsertion: @MainActor @Sendable () -> Void = { [userDefaults] in
            nudge.recordInsertion(in: userDefaults)
        }
        conversation.insertText(nudge.text) { [weak self, weak conversation] error in
            let inserted = error == nil
            DispatchQueue.main.async {
                // Persist a late confirmation even if the original controller is gone.
                if inserted { confirmInsertion() }
                guard let self else { return }
                guard let conversation, self.activeConversation === conversation,
                      self.waitingNudge == nudge else {
                    self.nudgeDraft.finish(id, outcome: .cancelled)
                    return
                }
                if self.nudgeDraft.finish(id, outcome: inserted ? .inserted : .failed), inserted {
                    self.requestExtensionDismissal()
                }
            }
        }
    }

    func canResendCurrentGameUpdate() -> Bool {
        guard !isSendingGameUpdate, !isSendingInvite, !isReconcilingLobby,
              let state = actionAuthoringStateResolution().state,
              localActorIdentifier(for: state) != nil else { return false }
        return hasBoundSession(for: state.gameId) && isCompatibleWithActiveConversation(state)
    }

    func resendCurrentGameUpdate() {
        guard canResendCurrentGameUpdate(), let state = actionAuthoringStateResolution().state else {
            recordReliability(state: selectedState, boundary: .recovery, outcome: .unavailable, action: .recovery)
            return
        }
        do {
            try validateCanonicalSnapshot(state)
            let payload = try jsonString(from: state)
            // Republish the exact snapshot in its bound session. Never apply another turn intent.
            try sendStateUpdate(
                EnvelopeV2(kind: .state, body: .state(payload: payload)),
                bubbleCopy: TranscriptBubbleCopyBuilder.resend(state),
                state: state, successStatus: "Resent game update", diagnosticAction: .recovery
            )
        } catch { setLastError("Resend failed: \(error.localizedDescription)") }
    }

    func sendStateUpdate(
        _ envelope: EnvelopeV2,
        bubbleCopy: TranscriptBubbleCopy,
        state: CoreGameStateV1,
        successStatus: String,
        diagnosticAction: ReliabilityDiagnosticBuffer.Action = .publication,
        onFailure: (() -> Void)? = nil,
        onAccepted: (() -> Void)? = nil
    ) throws {
        guard !isSendingGameUpdate, !isSendingInvite, !isReconcilingLobby else {
            recordReliability(state: state, boundary: .localHandoff, outcome: .unavailable, action: diagnosticAction)
            throw SendError.publicationInFlight
        }
        #if DEBUG
        if uxTestingIsActive {
            try applyUXTestingEnvelope(envelope, bubbleCopy: bubbleCopy, onAccepted: onAccepted)
            setActiveContext(state, source: .lastSentState)
            selectionStatus = "\(successStatus) rev\(state.rev)"
            setLastError(nil)
            return
        }
        #endif
        guard let attempt = statePublicationTransaction.begin(state: state) else {
            throw SendError.publicationInFlight
        }
        isSendingGameUpdate = true
        selectionStatus = "Sending game update…"
        setLastError(nil)
        do {
            try sendEnvelope(envelope, bubbleCopy: bubbleCopy, sessionPolicy: .state(gameId: state.gameId), diagnosticAction: diagnosticAction) { [weak self] result in
                guard let self, self.statePublicationTransaction.attempt?.id == attempt.id else { return }
                self.isSendingGameUpdate = false
                defer {
                    // Joins received while this send was pending were stored, but could not publish.
                    if self.selectedState?.gameId == state.gameId {
                        _ = self.publishLobbyReconciliationIfNeeded(from: self.selectedState)
                    }
                }
                switch result {
                case .failure(let error):
                    _ = self.statePublicationTransaction.finish(id: attempt.id, accepted: false)
                    onFailure?()
                    if self.selectedState?.gameId == state.gameId {
                        self.selectionStatus = "Update was not sent"
                        self.setLastError("Publish failed: \(error.localizedDescription). This action was not committed; try it again.")
                    }
                case .success(let receipt):
                    guard let committed = self.statePublicationTransaction.finish(id: attempt.id, accepted: true) else { return }
                    if let record = receipt.localLedgerStateRecord { self.cacheLocalLedgerStateRecord(record) }
                    self.latestKnownStatesByGameId = TranscriptStateSelection.recording(
                        committed, in: self.latestKnownStatesByGameId,
                        convergenceContextsByGameId: &self.convergenceContextsByGameId
                    )
                    onAccepted?()
                    // A delayed callback must not reopen a different game or replace a newer received state.
                    if self.selectedState?.gameId == committed.gameId,
                       let preferred = self.latestKnownStatesByGameId[committed.gameId] {
                        self.setActiveContext(preferred, source: .lastSentState)
                        self.selectionStatus = "\(successStatus) rev\(committed.rev)"
                        self.setLastError(nil)
                    }
                }
            }
        } catch {
            _ = statePublicationTransaction.finish(id: attempt.id, accepted: false)
            isSendingGameUpdate = false
            throw error
        }
    }

    private func sendEnvelope(
        _ envelope: EnvelopeV2,
        bubbleCopy: TranscriptBubbleCopy,
        sessionPolicy: TranscriptSessionPolicy,
        postPublishEffect: PostPublishEffect = .none,
        sessionOverride: MSSession? = nil,
        diagnosticAction: ReliabilityDiagnosticBuffer.Action = .publication,
        completion: ((Result<PublicationReceipt, Error>) -> Void)? = nil
    ) throws {
        #if DEBUG
        if let handoff = stateHandoffForTesting, let completion {
            let record = localLedgerStateRecord(from: envelope)
            handoff { result in
                completion(result.map { PublicationReceipt(session: MSSession(), localLedgerStateRecord: record) })
            }
            return
        }
        if uxTestingIsActive {
            if let completion {
                completion(
                    .success(
                        PublicationReceipt(
                            session: sessionOverride ?? MSSession(),
                            localLedgerStateRecord: localLedgerStateRecord(from: envelope)
                        )
                    )
                )
            } else {
                try applyUXTestingEnvelope(envelope, bubbleCopy: bubbleCopy)
            }
            return
        }
        #endif

        let diagnosticState: CoreGameStateV1?
        if case let .state(payload) = envelope.body {
            diagnosticState = try? decodePayload(CoreGameStateV1.self, from: payload)
        } else {
            diagnosticState = nil
        }
        guard let conversation = activeConversation else {
            recordReliability(state: diagnosticState, boundary: .eligibility, outcome: .unavailable, action: diagnosticAction)
            throw SendError.noActiveConversation
        }

        let prepared = try ReliabilityPublicationPreparation.run(
            encode: {
                let encoded = try encode(envelope)
                return (encoded, TranscriptBubbleImageRenderer.render(visual: bubbleCopy.visual))
            },
            resolveSession: { try sessionOverride ?? session(for: sessionPolicy) },
            buildMessage: { encoded, publicationSession in
                try TranscriptTransportSupport.buildMessage(
                    encodedEnvelope: encoded.0,
                    caption: bubbleCopy.caption,
                    summaryLabel: bubbleCopy.messageSummary,
                    subcaption: bubbleCopy.subcaption,
                    accessibilityLabel: bubbleCopy.accessibilityLabel,
                    image: encoded.1,
                    session: publicationSession,
                    sessionPolicy: sessionPolicy
                )
            },
            record: { action, boundary, outcome, sessionPresent in
                recordReliability(state: diagnosticState, boundary: boundary, outcome: outcome,
                                  sessionPresent: sessionPresent, action: action == .recovery ? .recovery : diagnosticAction)
            }
        )
        let builtMessage = prepared.message
        let publicationSession = prepared.session
        let localLedgerStateRecord = localLedgerStateRecord(from: envelope)

        publish(
            builtMessage.message,
            into: conversation,
            envelopeKind: envelope.kind,
            diagnosticState: diagnosticState,
            diagnosticAction: diagnosticAction,
            sessionPolicy: builtMessage.sessionPolicy,
            session: publicationSession,
            localLedgerStateRecord: localLedgerStateRecord,
            postPublishEffect: postPublishEffect,
            completion: completion
        )
    }

    #if DEBUG
    private func applyUXTestingEnvelope(
        _ envelope: EnvelopeV2,
        bubbleCopy: TranscriptBubbleCopy,
        onAccepted: (() -> Void)? = nil
    ) throws {
        guard case let .state(payload) = envelope.body else {
            setLastError("UX Lab only applies STATE publishes locally.")
            return
        }

        let state = try decodePayload(CoreGameStateV1.self, from: payload)
        // Match production: notify the local accepted action before installing its successor.
        // Otherwise context invalidation clears the choice before it can reveal its receipt.
        onAccepted?()
        gameLedgerStore.record(
            state: state,
            localActor: state.roster.contains(uxTestingActorID) ? uxTestingActorID : nil
        )
        if uxTestingFollowsTurnOwner, state.roster.contains(state.currentPlayer) {
            uxTestingActorID = state.currentPlayer
        } else if !state.roster.contains(uxTestingActorID) {
            uxTestingActorID = state.roster.first ?? uxTestingActorID
        }
        setActiveContext(state, source: .uxTesting)
        selectionStatus = "UX Lab applied \(bubbleCopy.caption)"
        setLastError(nil)
        runUXTestingAutoplayIfNeeded()
    }
    #endif

    private func publish(
        _ message: MSMessage,
        into conversation: MSConversation,
        envelopeKind _: EnvelopeV2.Kind,
        diagnosticState: CoreGameStateV1?,
        diagnosticAction: ReliabilityDiagnosticBuffer.Action,
        sessionPolicy _: TranscriptSessionPolicy,
        session: MSSession,
        localLedgerStateRecord: Data?,
        postPublishEffect: PostPublishEffect,
        completion: ((Result<PublicationReceipt, Error>) -> Void)?
    ) {
        let diagnosticObservation = diagnosticState.flatMap {
            ReliabilityDiagnostics.observation(
                state: $0, actor: localParticipantIdentifier(), action: diagnosticAction,
                boundary: .localHandoff, outcome: .observed, sessionPresent: true
            )
        }
        conversation.send(message) { [weak self] error in
            Task { @MainActor in
                guard let self else { return }
                if var observation = diagnosticObservation {
                    observation.outcome = error == nil ? .accepted : .failed
                    self.diagnostics.record(observation)
                }
                if let error {
                    if let completion {
                        completion(.failure(error))
                    } else {
                        self.setLastError("Publish failed: \(error.localizedDescription)")
                    }
                } else {
                    if let completion {
                        completion(
                            .success(
                                PublicationReceipt(
                                    session: session,
                                    localLedgerStateRecord: localLedgerStateRecord
                                )
                            )
                        )
                    } else {
                        if let localLedgerStateRecord {
                            self.cacheLocalLedgerStateRecord(localLedgerStateRecord)
                        }
                        self.apply(postPublishEffect: postPublishEffect)
                    }
                }
            }
        }
    }

    func requestExtensionDismissal() {
        dismissRequestToken += 1
        onRequestDismiss?()
    }

    private func apply(postPublishEffect: PostPublishEffect) {
        switch postPublishEffect {
        case .none:
            break
        case .dismissExtension:
            requestExtensionDismissal()
        }
    }

    private func localLedgerStateRecord(from envelope: EnvelopeV2) -> Data? {
        guard case let .state(payload) = envelope.body else {
            return nil
        }

        let state = try? decodePayload(CoreGameStateV1.self, from: payload)

        return try? JSONEncoder().encode(
            LocalLedgerStateRecord(
                gameId: state?.gameId,
                payload: payload,
                savedAt: Date().timeIntervalSince1970
            )
        )
    }

    private func decodePayload<T: Decodable>(_ type: T.Type, from payload: String) throws -> T {
        if type == CoreGameStateV1.self {
            let state = try CompactStateTransport.decode(payload)
            guard let typedState = state as? T else {
                throw TransportError.invalidJSON
            }
            return typedState
        }

        let data = Data(payload.utf8)
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            throw TransportError.invalidJSON
        }
    }

    private func jsonString<T: Encodable>(from value: T) throws -> String {
        if let state = value as? CoreGameStateV1 {
            return try CompactStateTransport.encode(state)
        }

        let data = try JSONEncoder().encode(value)
        guard let jsonString = String(data: data, encoding: .utf8) else {
            throw SendError.invalidJSONPayload
        }
        return jsonString
    }

    private func normalizedLobbyDisplayNameDraft() -> String? {
        CoreGameStateV1.normalizedPlayerDisplayName(lobbyDisplayNameDraft)
    }

    private func persistPreferredLobbyDisplayNameIfPresent(_ displayName: String?) {
        guard let displayName else {
            return
        }
        lobbyDisplayNamePreferenceStore.save(displayName)
    }

    private func localActorIdentifier() -> String? {
        localActorIdentifier(for: selectedState)
    }

    private func localActorIdentifier(for state: CoreGameStateV1?) -> String? {
        #if DEBUG
        if let testActorID, let state, state.roster.contains(testActorID) {
            return testActorID
        }
        if uxTestingIsActive, let state, state.roster.contains(uxTestingActorID) {
            return uxTestingActorID
        }
        #endif

        return ProductActorResolver.resolve(
            localParticipant: localParticipantIdentifier(),
            state: state
        )
    }

    private func isCompatibleWithActiveConversation(_ state: CoreGameStateV1) -> Bool {
        #if DEBUG
        if uxTestingIsActive {
            return true
        }
        #endif

        guard activeConversation != nil else {
            return false
        }

        let participantIDs = activeConversationParticipantIDs
        return Set(state.roster).isSubset(of: participantIDs)
    }

    private var activeConversationParticipantIDs: Set<String> {
        guard let activeConversation else { return [] }
        return Set(
            [activeConversation.localParticipantIdentifier.uuidString]
                + activeConversation.remoteParticipantIdentifiers.map(\.uuidString)
        )
    }

    private func shouldRecoverActiveContext(to state: CoreGameStateV1) -> Bool {
        guard let selectedState else {
            return true
        }

        return selectedState.gameId != state.gameId
            || selectedState.rev != state.rev
            || selectedState.stateHash != state.stateHash
    }

    private func resolvedActiveContextSource(
        for source: ActionAuthoringStateSource
    ) -> ActiveContextSource {
        switch source {
        case .selectedState:
            return activeSource ?? .selectedBubble
        case .latestKnownState:
            return .latestKnownState
        case .localLedgerState:
            return .localLedgerState
        }
    }

    private func localParticipantIdentifier() -> String? {
        #if DEBUG
        if let localParticipantForTesting { return localParticipantForTesting }
        if uxTestingIsActive {
            return uxTestingActorID
        }
        #endif

        return activeConversation?.localParticipantIdentifier.uuidString
    }

    private var diagnostics: ReliabilityDiagnostics {
        if let reliabilityDiagnostics { return reliabilityDiagnostics }
        let value = ReliabilityDiagnostics.production()
        reliabilityDiagnostics = value
        return value
    }

    func reliabilityReportData() -> Data? {
        #if DEBUG
        guard testActorID == nil else { return nil }
        #endif
        guard let gameID = currentGameId() else { return nil }
        return diagnostics.report(gameID: gameID)
    }

    var reliabilityStorageUnavailable: Bool { reliabilityDiagnostics?.storageUnavailable ?? false }

    func clearReliabilityReports() -> Bool { diagnostics.clear() }

    private func recordReliability(
        state: CoreGameStateV1?,
        boundary: ReliabilityDiagnosticBuffer.Boundary,
        outcome: ReliabilityDiagnosticBuffer.Outcome,
        trigger: TranscriptSelectionTrigger? = nil,
        sessionPresent: Bool? = nil,
        action: ReliabilityDiagnosticBuffer.Action? = nil
    ) {
        guard let state else { return }
        #if DEBUG
        guard testActorID == nil, !uxTestingIsActive else { return }
        #endif
        diagnostics.record(
            state: state, actor: localParticipantIdentifier(),
            action: action ?? (boundary == .stateSelection ? .reopen : .publication),
            boundary: boundary, outcome: outcome,
            trigger: trigger.flatMap { ReliabilityDiagnosticBuffer.Trigger(rawValue: $0.rawValue) },
            sessionPresent: sessionPresent
        )
    }

    private func currentGameId() -> String? {
        selectedState?.gameId
    }

    @discardableResult
    func publishLobbyReconciliationIfNeeded(from state: CoreGameStateV1?) -> Bool {
        guard !isSendingGameUpdate, !isSendingInvite else { return false }
        guard !lobbyReconciliationPublication.isSending, let state else {
            return false
        }
        guard let resolution = LobbyReconciliationPublicationResolver.pendingResolution(
            state: state,
            localParticipant: localParticipantIdentifier(),
            hasBoundSession: hasBoundSession(for: state.gameId),
            observedStates: gameLedgerStore.lobbyStates(for: state.gameId)
        ), let reconciledState = resolution.state else {
            return false
        }

        guard let attempt = lobbyReconciliationPublication.begin(
            gameId: state.gameId,
            anchorHash: state.stateHash,
            targetHash: reconciledState.stateHash,
            frontierDigest: resolution.frontierDigest
        ) else {
            return false
        }
        isReconcilingLobby = true

        do {
            let payload = try jsonString(from: reconciledState)
            let envelope = EnvelopeV2(kind: .state, body: .state(payload: payload))
            selectionStatus = "Sending reconciled lobby rev\(reconciledState.rev)"
            try sendEnvelope(
                envelope,
                bubbleCopy: TranscriptBubbleCopyBuilder.lobbyReconciled(
                    to: reconciledState,
                    admittedPlayers: resolution.admittedPlayers
                ),
                sessionPolicy: .state(gameId: reconciledState.gameId), diagnosticAction: .reconcile
            ) { [weak self] result in
                self?.completeLobbyReconciliationPublication(
                    attempt: attempt,
                    state: reconciledState,
                    result: result
                )
            }
            return true
        } catch {
            _ = lobbyReconciliationPublication.resolveSend(
                attemptID: attempt.id,
                outcome: .failed
            )
            isReconcilingLobby = false
            setLastError("Lobby update failed: \(error.localizedDescription)")
            return false
        }
    }

    private func completeLobbyReconciliationPublication(
        attempt: LobbyReconciliationPublicationAttempt,
        state: CoreGameStateV1,
        result: Result<PublicationReceipt, Error>
    ) {
        let outcome: LobbyReconciliationPublicationOutcome = switch result {
        case .success:
            .succeeded
        case .failure:
            .failed
        }
        let completion = lobbyReconciliationPublication.resolveSend(
            attemptID: attempt.id,
            outcome: outcome
        )

        switch (completion, result) {
        case let (.verifyPersistence(sentAttempt), .success(receipt)):
            guard
                sentAttempt.gameId == state.gameId,
                sentAttempt.targetHash == state.stateHash
            else {
                _ = lobbyReconciliationPublication.resolvePersistence(
                    attemptID: sentAttempt.id,
                    didPersist: false
                )
                isReconcilingLobby = false
                return
            }
            if let localLedgerStateRecord = receipt.localLedgerStateRecord {
                cacheLocalLedgerStateRecord(localLedgerStateRecord)
            } else {
                gameLedgerStore.record(
                    state: state,
                    localActor: localParticipantIdentifier()
                )
                refreshRecoveredGames()
            }
            let persisted = gameLedgerStore.latestState(for: state.gameId)
            let didPersist = gameLedgerStore.lobbyStates(for: state.gameId).contains(state)
                || persisted == state
                || (persisted?.phase != .lobby && persisted != nil)
            let persistenceCompletion = lobbyReconciliationPublication.resolvePersistence(
                attemptID: sentAttempt.id,
                didPersist: didPersist
            )
            isReconcilingLobby = false
            guard case .commit = persistenceCompletion else {
                guard selectedState?.gameId == state.gameId else { return }
                setLastError("Lobby update was sent but could not be verified locally. Reopen the latest lobby bubble.")
                return
            }
            latestKnownStatesByGameId = TranscriptStateSelection.recording(
                persisted ?? state, in: latestKnownStatesByGameId,
                convergenceContextsByGameId: &convergenceContextsByGameId
            )
            guard selectedState?.gameId == state.gameId,
                  let preferred = latestKnownStatesByGameId[state.gameId] else { return }
            setActiveContext(preferred, source: .lastSentState)
            selectionStatus = "Reconciled lobby rev\(state.rev)"
            setLastError(nil)
            // A claim received during handoff must not leave Start disabled indefinitely.
            _ = publishLobbyReconciliationIfNeeded(from: preferred)

        case let (.retry(failed), .failure(error)):
            isReconcilingLobby = false
            guard failed.gameId == state.gameId, selectedState?.gameId == state.gameId else { return }
            selectionStatus = "Lobby reconciliation is ready to retry"
            setLastError("Lobby update failed: \(error.localizedDescription)")

        case (.verifyPersistence, .failure), (.commit, _), (.retry, .success), (.ignore, _):
            break
        }
    }

    private func refreshRecoveredGames() {
        recoveredGames = gameLedgerStore.recoveredStates().map { recovered in
            ActiveGameRecoveryModelBuilder.build(
                from: recovered.state,
                updatedAt: recovered.updatedAt,
                isLastActive: recovered.isLastActive,
                isCurrentSelection: recovered.state.gameId == selectedState?.gameId
            )
        }
    }

    @discardableResult
    private func applyAndPublishTurnIntent(
        _ draft: TurnActionDraft,
        successStatus: String,
        onFailure: (() -> Void)? = nil,
        onAccepted: ((CoreGameStateV1) -> Void)? = nil
    ) throws -> CoreGameStateV1 {
        let resolution = actionAuthoringStateResolution(for: draft.anchorGameId)
        activateAuthoringStateIfNeeded(resolution)

        guard let fromState = resolution.state ?? selectedState else {
            throw NSError(domain: "LobbyDriverViewModel", code: 1, userInfo: [NSLocalizedDescriptionKey: "No active context."])
        }
        guard localActorIdentifier(for: fromState) != nil else {
            throw NSError(domain: "LobbyDriverViewModel", code: 2, userInfo: [NSLocalizedDescriptionKey: "This device has not joined the selected game."])
        }
        guard draft.matches(fromState) else {
            throw NSError(domain: "LobbyDriverViewModel", code: 3, userInfo: [NSLocalizedDescriptionKey: "Turn intent anchor does not match Active Context."])
        }

        let toState: CoreGameStateV1
        do {
            toState = try ULS_CoreGame.apply(intent: draft.intent, to: fromState, actor: draft.actor)
            try validateTransition(from: fromState, to: toState, actor: draft.actor)
        } catch {
            recordReliability(state: fromState, boundary: .eligibility, outcome: .rejected,
                              action: .turn(draft.intent))
            throw error
        }
        recordReliability(state: fromState, boundary: .eligibility, outcome: .accepted,
                          action: .turn(draft.intent))

        let payload = try jsonString(from: toState)
        let envelope = EnvelopeV2(kind: .state, body: .state(payload: payload))
        try sendStateUpdate(
            envelope,
            bubbleCopy: TranscriptBubbleCopyBuilder.turnIntent(
                draft.intent,
                actor: draft.actor,
                resultingState: toState,
                bonus: fromState.desertBonus(for: draft.intent)
            ),
            state: toState,
            successStatus: successStatus, diagnosticAction: ReliabilityDiagnosticBuffer.Action.turn(draft.intent),
            onFailure: onFailure,
            onAccepted: { onAccepted?(toState) }
        )
        return toState
    }

    private func publishTradeResponse(_ draft: TurnActionDraft) throws {
        guard TradeResponsePublicationResolver.resolve(draft) != nil else {
            throw SendError.invalidIntentPayload
        }
        try applyAndPublishTurnIntent(
            draft,
            successStatus: successStatus(for: draft.intent)
        )
    }

    private func immediateTurnIntent(for actionKind: GameActionDockItem.Kind) -> TurnActionDraft? {
        let resolution = actionAuthoringStateResolution()
        guard
            let authoringState = resolution.state,
            authoringState.phase == .turn,
            let authoringActor = localActorIdentifier(for: authoringState),
            authoringActor == authoringState.currentPlayer
        else {
            return nil
        }
        activateAuthoringStateIfNeeded(resolution)

        switch actionKind {
        case .roll:
            guard authoringState.turnState?.step == .needsRoll else {
                return nil
            }
            return TurnActionDraft(
                intent: .rollDice,
                actor: authoringActor,
                state: authoringState
            )
        case .endTurn:
            guard authoringState.turnState?.step == .afterRoll else {
                return nil
            }
            return TurnActionDraft(
                intent: .endTurn,
                actor: authoringActor,
                state: authoringState
            )
        case .build, .trade, .devCards:
            return nil
        }
    }

    private func selectionSignature(for message: MSMessage) -> String? {
        if let urlString = message.url?.absoluteString, !urlString.isEmpty {
            return "url:\(urlString)"
        }

        let caption = (message.layout as? MSMessageTemplateLayout)?.caption ?? "-"
        let summary = message.summaryText ?? "-"
        return "summary:\(caption)|\(summary)"
    }

    private func successStatus(for intent: TurnIntentV1) -> String {
        switch intent {
        case .rollDice:
            return "Published roll"
        case .submitDiscard:
            return "Published discard"
        case .moveRobber:
            return "Published robber move"
        case .selectStealVictim:
            return "Published steal selection"
        case .playKnight:
            return "Published knight play"
        case .buildRoad:
            return "Published road build"
        case .buildSettlement:
            return "Published settlement build"
        case .buildCity:
            return "Published city upgrade"
        case .proposeTrade:
            return "Published trade offer"
        case .acceptTrade:
            return "Applied trade accept"
        case .declineTrade:
            return "Applied trade decline"
        case .counterTrade:
            return "Applied trade counter"
        case .maritimeTrade:
            return "Published maritime trade"
        case .buyDevCard:
            return "Published dev-card purchase"
        case .endTurn:
            return "Published end turn"
        default:
            return "Published turn action"
        }
    }

    private func setLastError(_ message: String?) {
        #if DEBUG
        uxTestingLastRawError = message ?? "-"
        #endif
        guard let message else {
            lastError = "-"
            return
        }

        #if DEBUG
        print("[Unlucky Sevens] \(message)")
        if message.contains("UX Lab") || message.contains("autoplay") {
            lastError = message
            return
        }
        #endif

        lastError = PlayerFacingErrorCopy.message(for: message)
    }

    private func playerFacingRecoveryErrorMessage(for error: Error) -> String {
        if
            let transportError = error as? TransportError,
            case .unsupportedVersion(let version) = transportError
        {
            if version < EnvelopeV2.currentVersion {
                return "Earlier beta game."
            }
            return "Unsupported transport version."
        }
        if
            let coreError = error as? CoreGameError,
            coreError == .invalidStateHash
        {
            return "Invalid canonical state hash."
        }
        return "Malformed game payload."
    }

    private func session(for policy: TranscriptSessionPolicy) throws -> MSSession {
        let selected = activeConversation?.selectedMessage
        let selectedGameId = selected.flatMap(gameIdEncodedInMessage)
        let gameId: String?
        switch policy {
        case .new:
            gameId = nil
        case let .newState(value), let .state(value):
            gameId = value
        }
        let binding = TranscriptGameSessionBinding.resolve(
            policy: policy,
            selectedMessageGameId: selectedGameId,
            hasSelectedMessageSession: selected?.session != nil,
            hasCachedSession: gameId.flatMap { stateSessionsByGameId[$0] } != nil
        )

        switch binding {
        case .new:
            return MSSession()
        case .cached:
            guard let gameId, let cached = stateSessionsByGameId[gameId] else {
                throw SendError.recoverySessionUnbound
            }
            return cached
        case .selectedMessage:
            guard let gameId, let selectedSession = selected?.session else {
                throw SendError.recoverySessionUnbound
            }
            stateSessionsByGameId[gameId] = selectedSession
            return selectedSession
        case .unbound:
            throw SendError.recoverySessionUnbound
        }
    }

    private func gameIdEncodedInMessage(_ message: MSMessage) -> String? {
        guard
            let encoded = payloadValue(from: message),
            let envelope = try? decode(encoded.payload),
            case let .state(payload) = envelope.body,
            let state = try? decodePayload(CoreGameStateV1.self, from: payload)
        else {
            return nil
        }
        return state.gameId
    }

    private enum ActiveContextSource {
        case selectedBubble
        case receivedMessage
        case latestKnownState
        case lastSentState
        case localLedgerState
        case uxTesting

        var label: String {
            switch self {
            case .selectedBubble:
                return "selectedBubble"
            case .receivedMessage:
                return "receivedMessage"
            case .latestKnownState:
                return "latestKnownState"
            case .lastSentState:
                return "lastSentState"
            case .localLedgerState:
                return "localLedgerState"
            case .uxTesting:
                return "uxTesting"
            }
        }
    }

    private struct LocalLedgerStateRecord: Codable {
        let gameId: String?
        let payload: String
        let savedAt: TimeInterval
    }

    private struct BoardOverlayModelCacheKey: Equatable {
        let stateHash: String?
        let actor: String?
        let mode: GameMode
        let draft: GameDevCardDraft?
        let selectedTarget: GameBoardTarget?
    }

    private struct DevCardPanelModelCacheKey: Equatable {
        let stateHash: String?
        let actor: String?
        let mode: GameMode
        let draft: GameDevCardDraft?
    }

    private struct BankTrayModelCacheKey: Equatable {
        let stateHash: String?
        let actor: String?
        let mode: GameMode
        let draft: GameDevCardDraft?
    }

    private enum PostPublishEffect {
        case none
        case dismissExtension
    }

    private struct PublicationReceipt {
        let session: MSSession
        let localLedgerStateRecord: Data?
    }

    private enum SendError: LocalizedError {
        case publicationInFlight
        case noActiveConversation
        case invalidJSONPayload
        case invalidIntentPayload
        case recoverySessionUnbound

        var errorDescription: String? {
            switch self {
            case .publicationInFlight:
                return "Wait for the current game update to finish sending."
            case .noActiveConversation:
                return "No active conversation."
            case .invalidJSONPayload:
                return "Could not create JSON payload string."
            case .invalidIntentPayload:
                return "Intent payload is missing required fields."
            case .recoverySessionUnbound:
                return "Open this game from its Messages bubble before making a move."
            }
        }
    }
}
