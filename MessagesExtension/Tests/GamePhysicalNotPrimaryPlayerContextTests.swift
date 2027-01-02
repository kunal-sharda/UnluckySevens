import XCTest
@testable import MessagesExtensionSupport
import ULS_CoreGame

final class GamePhysicalNotPrimaryPlayerContextTests: XCTestCase {
    func testNeedsRollForAnotherPlayerResolvesOrdinaryWaiting() {
        let state = makeState(
            currentPlayer: "alice",
            turnState: TurnStateV1(step: .needsRoll, lastRoll: nil)
        )

        XCTAssertEqual(
            GamePhysicalNotPrimaryPlayerContext.resolve(
                state: state,
                actingAs: "host",
                tradePanel: nil,
                discardPanel: nil
            ),
            .ordinaryWaiting
        )
    }

    func testTargetedUnansweredOfferResolvesIncomingTrade() {
        let state = makeState(
            currentPlayer: "alice",
            turnState: TurnStateV1(
                step: .afterRoll,
                lastRoll: DiceRollV1(d1: 3, d2: 4)
            )
        )
        let panel = GameTradePanelModel(
            roleTitle: "Incoming Offer",
            message: "Accept, decline, or counter this offer.",
            activeOffer: GameTradeOfferSummary(
                proposerPlayerID: "alice",
                proposerDisplay: "Maya",
                giveLabel: "1 Wood",
                give: [GameHandChip(resource: .wood, count: 1)],
                receiveLabel: "1 Brick",
                receive: [GameHandChip(resource: .brick, count: 1)],
                recipientPlayerIDs: ["host"],
                recipientsLabel: "You"
            ),
            participantStatuses: [],
            responderActions: GameTradeResponderActions(
                canAccept: true,
                canDecline: true,
                canCounter: true
            ),
            maritimeOptions: [],
            pendingBannerText: nil,
            canReplaceOffer: false
        )

        XCTAssertEqual(
            GamePhysicalNotPrimaryPlayerContext.resolve(
                state: state,
                actingAs: "host",
                tradePanel: panel,
                discardPanel: nil
            ),
            .incomingTrade
        )
    }

    func testResponderActionsWithoutAnOfferRemainOrdinaryWaiting() {
        let state = makeState(
            currentPlayer: "alice",
            turnState: TurnStateV1(
                step: .afterRoll,
                lastRoll: DiceRollV1(d1: 3, d2: 4)
            )
        )
        let panel = GameTradePanelModel(
            roleTitle: "Incoming Offer",
            message: "Accept, decline, or counter this offer.",
            activeOffer: nil,
            participantStatuses: [],
            responderActions: GameTradeResponderActions(
                canAccept: true,
                canDecline: true,
                canCounter: true
            ),
            maritimeOptions: [],
            pendingBannerText: nil,
            canReplaceOffer: false
        )

        XCTAssertEqual(
            GamePhysicalNotPrimaryPlayerContext.resolve(
                state: state,
                actingAs: "host",
                tradePanel: panel,
                discardPanel: nil
            ),
            .ordinaryWaiting
        )
    }

    func testNextOrderedDiscarderDoesNotResolvePassiveContext() {
        let state = makeState(
            currentPlayer: "alice",
            turnState: TurnStateV1(
                step: .pendingDiscards,
                lastRoll: DiceRollV1(d1: 4, d2: 3),
                discardRequirementsByPlayer: ["host": 2]
            )
        )
        let panel = GameDiscardPanelModel(
            waitingPlayers: ["Kunal"],
            action: .publishDiscard(requiredCount: 2, availableHand: [])
        )

        XCTAssertNil(
            GamePhysicalNotPrimaryPlayerContext.resolve(
                state: state,
                actingAs: "host",
                tradePanel: nil,
                discardPanel: panel
            )
        )
    }

    func testNudgeUsesOnlyPublicNextStepAndNeverTargetsViewer() throws {
        let roll = makeState(currentPlayer: "alice", turnState: TurnStateV1(step: .needsRoll, lastRoll: nil))
        let name = PlayerPseudonymResolver.tableName(for: "alice", in: roll)
        let draft = try XCTUnwrap(WaitingNudge(state: roll, viewer: "host"))
        XCTAssertEqual(draft.text, "🎲 \(name), it’s your turn to roll!")
        XCTAssertNil(WaitingNudge(state: roll, viewer: "alice"))
        XCTAssertNil(WaitingNudge(state: roll, viewer: "spectator"))
        let discard = makeState(currentPlayer: "alice", turnState: TurnStateV1(
            step: .pendingDiscards, lastRoll: DiceRollV1(d1: 4, d2: 3), discardRequirementsByPlayer: ["ben": 3]
        ))
        let next = PlayerPseudonymResolver.tableName(for: "ben", in: discard)
        XCTAssertEqual(WaitingNudge(state: discard, viewer: "host")?.text, "🎲 \(next), it’s your turn to discard!")
        XCTAssertNil(WaitingNudge(state: discard, viewer: "ben"))
        let robber = makeState(currentPlayer: "alice", turnState: TurnStateV1(step: .needsRobberMove, lastRoll: nil))
        XCTAssertNil(WaitingNudge(state: robber, viewer: "host"))
    }

    func testNudgeCooldownIsLocalToGameSeatAndAction() throws {
        let suite = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let step = TurnStateV1(step: .needsRoll, lastRoll: nil)
        let roll = makeState(currentPlayer: "alice", turnState: step)
        let draft = try XCTUnwrap(WaitingNudge(state: roll, viewer: "host"))
        let now = Date(timeIntervalSince1970: 1000)
        XCTAssertNil(draft.availableAt(in: defaults))
        draft.recordInsertion(in: defaults, now: now)
        XCTAssertEqual(WaitingNudge(state: roll, viewer: "host")?.availableAt(in: defaults),
                       now.addingTimeInterval(900))
        let other = makeState(currentPlayer: "ben", turnState: step)
        XCTAssertNil(try XCTUnwrap(WaitingNudge(state: other, viewer: "host")).availableAt(in: defaults))
        let play = makeState(currentPlayer: "alice", turnState: TurnStateV1(step: .afterRoll, lastRoll: nil))
        let next = try XCTUnwrap(WaitingNudge(state: play, viewer: "host"))
        XCTAssertTrue(next.text.hasSuffix("it’s your turn to play!"))
        XCTAssertNil(next.availableAt(in: defaults))
    }

    @MainActor
    func testNudgeRejectsDoubleTapsAndIgnoresCallbacksFromAnOldGame() throws {
        let suite = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let state = makeState(currentPlayer: "alice", turnState: TurnStateV1(step: .needsRoll, lastRoll: nil))
        let draft = try XCTUnwrap(WaitingNudge(state: state, viewer: "host"))
        let request = NudgeDraftTransaction()
        var events: [NudgeDraftTransaction.Outcome] = []
        let old = try XCTUnwrap(request.begin(draft, defaults: defaults) { events.append($0) })
        XCTAssertNil(request.begin(draft, defaults: defaults) { _ in XCTFail("Duplicate tap") })
        request.invalidate()
        let current = try XCTUnwrap(request.begin(draft, defaults: defaults) { events.append($0) })
        XCTAssertFalse(request.finish(old, outcome: .inserted))
        XCTAssertTrue(request.finish(current, outcome: .failed))
        XCTAssertNil(draft.availableAt(in: defaults))
        let retry = try XCTUnwrap(request.begin(draft, defaults: defaults) { events.append($0) })
        draft.recordInsertion(in: defaults)
        XCTAssertTrue(request.finish(retry, outcome: .inserted))
        XCTAssertFalse(request.finish(retry, outcome: .inserted))
        XCTAssertNil(request.begin(draft, defaults: defaults) { _ in XCTFail("Cooldown bypassed") })
        XCTAssertEqual(events, [.cancelled, .failed, .inserted])
    }

    @MainActor
    func testMissingNudgeCallbackReleasesButtonWithoutAutomaticRetry() async throws {
        let suite = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let state = makeState(currentPlayer: "alice", turnState: TurnStateV1(step: .needsRoll, lastRoll: nil))
        let draft = try XCTUnwrap(WaitingNudge(state: state, viewer: "host"))
        let request = NudgeDraftTransaction()
        let timeout = expectation(description: "Manual recovery")
        let old = try XCTUnwrap(request.begin(draft, defaults: defaults, timeout: .milliseconds(5)) {
            XCTAssertEqual($0, .timedOut)
            timeout.fulfill()
        })
        await fulfillment(of: [timeout], timeout: 2)
        XCTAssertNil(draft.availableAt(in: defaults))
        XCTAssertFalse(request.finish(old, outcome: .inserted))
        XCTAssertNotNil(request.begin(draft, defaults: defaults) { _ in })
        request.invalidate()
    }

    private func makeState(
        currentPlayer: String,
        turnState: TurnStateV1
    ) -> CoreGameStateV1 {
        CoreGameStateV1(
            gameId: "not-primary-context",
            rev: 1,
            prevHash: "hash-0",
            stateHash: "",
            roster: ["host", "alice", "ben"],
            currentPlayer: currentPlayer,
            phase: .turn,
            seed: 1,
            diceRngState: 2,
            robberRngState: 3,
            resourcesByPlayer: [
                "host": ResourceHandV1(wood: 2, brick: 1),
                "alice": .zero,
                "ben": .zero,
            ],
            boardRules: BoardRulesV1(strategy: .noRedAdjacentV1),
            board: StandardBoardGeneratorV1.generate(
                boardSeed: 44,
                rules: BoardRulesV1(strategy: .noRedAdjacentV1)
            ),
            turnState: turnState
        ).rehashed()
    }
}
