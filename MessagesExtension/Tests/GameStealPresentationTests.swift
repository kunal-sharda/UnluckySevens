import XCTest
import Messages
@_spi(CompactState) import ULS_Transport
import ULS_CoreGame
@testable import MessagesExtensionSupport

@MainActor
final class GameStealPresentationTests: XCTestCase {
    func testSevenAndKnightStageWithoutSendingThenRevealOnlyAcceptedPrivateResource() throws {
        for knight in [false, true] {
            let (model, state, victim, intent) = try makeModel(knight: knight)
            var callbacks: [(Result<Void, Error>) -> Void] = []
            model.stateHandoffForTesting = { callbacks.append($0) }
            try stage(model, intent: intent)
            let presentation = try XCTUnwrap(model.stealPresentation)
            XCTAssertEqual(presentation.phase, .choosing)
            XCTAssertEqual(presentation.cardCount, min(5, state.visibleResourceHands(for: "host").first { $0.player == victim }!.totalCount))
            XCTAssertTrue(callbacks.isEmpty)
            XCTAssertEqual(model.gameplayShellProjection.stateHash, state.stateHash)

            model.chooseStealCard()
            XCTAssertEqual(model.stealPresentation?.phase, .sending)
            model.chooseStealCard()
            XCTAssertEqual(callbacks.count, 1)
            XCTAssertEqual(model.gameplayShellProjection.stateHash, state.stateHash)
            callbacks[0](.success(()))
            let expected = try apply(intent: intent, to: state, actor: "host")
            let resource = try XCTUnwrap(GameStealPresentation.stolenResource(
                before: state.resourcesByPlayer["host"] ?? .zero,
                after: expected.resourcesByPlayer["host"] ?? .zero))
            XCTAssertEqual(model.stealPresentation?.phase, .revealed(resource))
            XCTAssertEqual(model.gameplayShellProjection.stateHash, expected.stateHash)
            model.chooseStealCard()
            XCTAssertEqual(callbacks.count, 1)
            model.dismissStealPresentation(id: presentation.id)
            XCTAssertNil(model.stealPresentation)
            callbacks[0](.success(()))
            XCTAssertNil(model.stealPresentation, "Duplicate receipt cannot replay a reveal")
        }
    }

    func testFailureKeepsChoiceRetryableWithoutCommittingOrRevealing() throws {
        let (model, state, _, intent) = try makeModel()
        var callbacks: [(Result<Void, Error>) -> Void] = []
        model.stateHandoffForTesting = { callbacks.append($0) }
        try stage(model, intent: intent)
        model.chooseStealCard()
        callbacks[0](.failure(NSError(domain: "StealTests", code: 1)))
        guard case .failed = model.stealPresentation?.phase else { return XCTFail("Failure must retain retry") }
        XCTAssertEqual(model.gameplayShellProjection.stateHash, state.stateHash)
        model.chooseStealCard()
        XCTAssertEqual(callbacks.count, 2)
        callbacks[0](.success(()))
        XCTAssertEqual(model.stealPresentation?.phase, .sending)
        XCTAssertEqual(model.gameplayShellProjection.stateHash, state.stateHash)
        callbacks[1](.success(()))
        guard case .revealed = model.stealPresentation?.phase else { return XCTFail("Accepted retry must reveal") }
        XCTAssertEqual(model.gameplayShellProjection.rev, String(state.rev + 1))
    }

    func testClosingGameInvalidatesChoiceAndLateReceiptCannotRevealOrReopen() throws {
        let (model, _, _, intent) = try makeModel()
        var callback: ((Result<Void, Error>) -> Void)?
        model.stateHandoffForTesting = { callback = $0 }
        try stage(model, intent: intent)
        model.chooseStealCard()
        model.prepareNewGame()
        XCTAssertNil(model.stealPresentation)
        try XCTUnwrap(callback)(.success(()))
        XCTAssertNil(model.stealPresentation)
        XCTAssertEqual(model.gameplayShellProjection.gameId, "-")
    }

    func testHostDeactivationWhileSendingAllowsAcceptedCommitWithoutPrivateReveal() throws {
        let (model, state, _, intent) = try makeModel()
        var callback: ((Result<Void, Error>) -> Void)?
        model.stateHandoffForTesting = { callback = $0 }
        try stage(model, intent: intent)
        model.chooseStealCard()
        XCTAssertEqual(model.stealPresentation?.phase, .sending)
        model.endFreshLobbyActivation()
        XCTAssertNil(model.stealPresentation)
        try XCTUnwrap(callback)(.success(()))
        XCTAssertNil(model.stealPresentation, "A hidden extension must not retain a private reveal for reopening")
        XCTAssertEqual(model.gameplayShellProjection.stateHash, try apply(intent: intent, to: state, actor: "host").stateHash)
    }

    func testHostDeactivationClearsAlreadyRevealedResource() throws {
        let (model, _, _, intent) = try makeModel()
        model.stateHandoffForTesting = { $0(.success(())) }
        try stage(model, intent: intent)
        model.chooseStealCard()
        guard case .revealed = model.stealPresentation?.phase else { return XCTFail("Expected accepted reveal") }
        model.endFreshLobbyActivation()
        XCTAssertNil(model.stealPresentation)
    }

    func testCancelAndReopenHasNoPublicationAndFreshPresentationIdentity() throws {
        let (model, state, _, intent) = try makeModel()
        var sends = 0
        model.stateHandoffForTesting = { _ in sends += 1 }
        try stage(model, intent: intent)
        let original = try XCTUnwrap(model.stealPresentation).id
        model.cancelStealChoice()
        XCTAssertNil(model.stealPresentation)
        try stage(model, intent: intent)
        XCTAssertNotEqual(model.stealPresentation?.id, original)
        XCTAssertEqual(sends, 0)
        XCTAssertEqual(model.gameplayShellProjection.stateHash, state.stateHash)
    }

    func testSynchronousUXFixtureAcceptanceRetainsPrivateRevealAfterContextInstallation() throws {
        for knight in [false, true] {
            let fixtureID = knight ? "turn-after-roll" : "robber-victim-action"
            let state = UXTestFixtures.fixture(id: fixtureID).state
            let defaults = try XCTUnwrap(UserDefaults(suiteName: UUID().uuidString))
            let model = LobbyDriverViewModel(userDefaults: defaults)
            model.activateCleanUXTestingFixture(id: fixtureID, actingAs: "host")
            let intent: TurnIntentV1
            if knight {
                let tile = try XCTUnwrap(state.legalKnightMoveTilesForDevCard(for: "host").first {
                    !state.legalKnightVictims(for: $0, actor: "host").isEmpty
                })
                intent = .playKnight(tileID: tile, victimPlayer: state.legalKnightVictims(for: tile, actor: "host").first)
            } else {
                intent = .selectStealVictim(victimPlayer: try XCTUnwrap(state.turnState?.eligibleStealVictims.first))
            }
            try stage(model, intent: intent)
            model.chooseStealCard()
            let expected = try apply(intent: intent, to: state, actor: "host")
            let resource = try XCTUnwrap(GameStealPresentation.stolenResource(
                before: state.resourcesByPlayer["host"] ?? .zero,
                after: expected.resourcesByPlayer["host"] ?? .zero))
            XCTAssertEqual(model.stealPresentation?.phase, .revealed(resource))
            XCTAssertEqual(model.gameplayShellProjection.stateHash, expected.stateHash)
            XCTAssertEqual(TranscriptGameLedgerStore(userDefaults: defaults).latestState(for: state.gameId)?.stateHash, expected.stateHash)
        }
    }

    func testActorSwitchClearsChoiceAndDoesNotExposeReveal() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: UUID().uuidString))
        let model = LobbyDriverViewModel(userDefaults: defaults)
        model.activateCleanUXTestingFixture(id: "robber-victim-action", actingAs: "host")
        let state = UXTestFixtures.fixture(id: "robber-victim-action").state
        let victim = try XCTUnwrap(state.turnState?.eligibleStealVictims.first)
        XCTAssertTrue(model.publishRobberVictimState(victimPlayer: victim))
        XCTAssertNotNil(model.stealPresentation)
        model.activateCleanUXTestingFixture(id: "robber-victim-action", actingAs: victim)
        XCTAssertNil(model.stealPresentation)
        model.chooseStealCard()
        XCTAssertEqual(model.gameplayShellProjection.stateHash, state.stateHash)
    }

    func testReceivedSuccessorInvalidatesPendingChoiceWithoutReplayingPrivateReveal() throws {
        let (model, state, _, intent) = try makeModel()
        var sends = 0
        model.stateHandoffForTesting = { _ in sends += 1 }
        try stage(model, intent: intent)
        let successor = try apply(intent: intent, to: state, actor: "host")
        let envelope = EnvelopeV1(kind: .state, body: .state(payload: try CompactStateTransport.encode(successor)))
        let message = try TranscriptTransportSupport.buildMessage(
            encodedEnvelope: encode(envelope), caption: "Updated", summaryLabel: "Updated",
            session: MSSession(), sessionPolicy: .state(gameId: state.gameId)
        ).message
        _ = model.updateContext(conversation: nil, selectedMessage: message, trigger: .didSelect)
        XCTAssertNil(model.stealPresentation)
        model.chooseStealCard()
        XCTAssertEqual(sends, 0)
        XCTAssertEqual(model.gameplayShellProjection.stateHash, successor.stateHash)
    }

    func testDeltaDetectorRejectsUnchangedMultipleAndDecreasingResources() {
        XCTAssertNil(GameStealPresentation.stolenResource(before: .zero, after: .zero))
        XCTAssertNil(GameStealPresentation.stolenResource(before: .zero, after: .init(wood: 2)))
        XCTAssertNil(GameStealPresentation.stolenResource(before: .zero, after: .init(wood: 1, brick: 1)))
        XCTAssertNil(GameStealPresentation.stolenResource(before: .init(ore: 1), after: .zero))
        XCTAssertEqual(GameStealPresentation.stolenResource(before: .init(wood: 2), after: .init(wood: 2, sheep: 1)), .sheep)
    }

    private func makeModel(knight: Bool = false) throws -> (LobbyDriverViewModel, CoreGameStateV1, String, TurnIntentV1) {
        let state = UXTestFixtures.fixture(id: knight ? "turn-after-roll" : "robber-victim-action").state
        let defaults = try XCTUnwrap(UserDefaults(suiteName: UUID().uuidString))
        let model = LobbyDriverViewModel(userDefaults: defaults, tutorialState: state, tutorialActorID: "host")
        if knight {
            for tile in state.legalKnightMoveTilesForDevCard(for: "host") {
                if let victim = state.legalKnightVictims(for: tile, actor: "host").first {
                    return (model, state, victim, .playKnight(tileID: tile, victimPlayer: victim))
                }
            }
            throw NSError(domain: "Missing Knight fixture", code: 1)
        }
        let victim = try XCTUnwrap(state.turnState?.eligibleStealVictims.first)
        return (model, state, victim, .selectStealVictim(victimPlayer: victim))
    }

    private func stage(_ model: LobbyDriverViewModel, intent: TurnIntentV1) throws {
        switch intent {
        case let .selectStealVictim(victim): XCTAssertTrue(model.publishRobberVictimState(victimPlayer: victim))
        case let .playKnight(tile, victim): XCTAssertTrue(model.publishDevCardDraft(.knight(tileID: tile, victimPlayer: victim)))
        default: XCTFail("Unsupported test intent")
        }
    }
}
