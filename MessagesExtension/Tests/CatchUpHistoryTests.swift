import XCTest
import ULS_CoreGame
@testable import MessagesExtensionSupport

final class CatchUpHistoryTests: XCTestCase {
    private let viewer = UXTestFixtures.host

    func testOnlyAttributedOtherPlayerProductionQualifies() throws {
        var round = UXTestFixtures.catchUp.history
        XCTAssertTrue(round.hasOtherPlayerProduction)
        XCTAssertFalse(UXTestFixtures.noProduction.history.hasOtherPlayerProduction)
        round.missing = true
        XCTAssertFalse(round.hasOtherPlayerProduction)
        round.missing = false
        let roll = try XCTUnwrap(round.frames.first)
        let receipt = try XCTUnwrap(roll.receipt)
        round.ownRoll = receipt
        round.frames.removeAll { $0.action.action == .rollDice }
        XCTAssertFalse(round.hasOtherPlayerProduction)
        let own = GameCatchUpHistory(viewer: receipt.roller, hash: round.hash, frames: [roll])
        XCTAssertFalse(own.hasOtherPlayerProduction)
    }

    func testReopenDuplicateOldBubbleAndExpiry() throws {
        let suite = "catch." + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = TranscriptGameLedgerStore(userDefaults: defaults)
        let fixture = UXTestFixtures.catchUp
        let end = fixture.final
        for state in fixture.states {
            try validateCanonicalSnapshot(state)
            store.record(state: state, localActor: viewer)
        }
        let history = try XCTUnwrap(store.catchUp(for: end, viewer: viewer))
        XCTAssertTrue(history.eligible(in: end))
        XCTAssertFalse(history.seen)
        XCTAssertEqual(history.frames.map(\.action.action), [.rollDice, .buildRoad, .rollDice, .buildCity])
        XCTAssertEqual(history.summary, "Your gains: 2 wood, 2 brick")
        XCTAssertNil(store.catchUp(for: end, viewer: fixture.states[0].currentPlayer))
        let bytes = try JSONEncoder().encode(history)
        let text = String(decoding: bytes, as: UTF8.self)
        XCTAssertFalse(text.contains("resourcesByPlayer"))
        XCTAssertFalse(text.contains("devCards"))
        store.markCatchUpSeen(for: end, viewer: viewer)
        let reopened = TranscriptGameLedgerStore(userDefaults: defaults)
        reopened.record(state: end, localActor: viewer)
        reopened.record(state: fixture.states[2], localActor: viewer)
        XCTAssertNil(reopened.catchUp(for: fixture.states[2], viewer: viewer))
        XCTAssertEqual(reopened.catchUp(for: end, viewer: viewer)?.seen, true)
        let own = try apply(intent: .rollDice, to: end, actor: viewer)
        reopened.record(state: own, localActor: viewer)
        let changed = try XCTUnwrap(reopened.catchUp(for: own, viewer: viewer))
        XCTAssertFalse(changed.eligible(in: own))
        XCTAssertTrue(changed.text(in: own).contains(history.summary))
    }

    func testUpgradeUsesKnownPredecessorWithoutGuessingEarlierGains() throws {
        let states = UXTestFixtures.catchUp.states
        let first = GameCatchUpHistory.advance(nil, from: states[0], to: states[1], viewer: viewer)
        XCTAssertFalse(first.missing)
        XCTAssertEqual(first.gains, [.wood, .wood])
        let partial = GameCatchUpHistory.advance(nil, from: states[3], to: states[4], viewer: viewer)
        XCTAssertTrue(partial.missing)
        XCTAssertTrue(partial.text(in: states[4]).contains("2 brick"))
        XCTAssertTrue(partial.text(in: states[4]).contains("unavailable"))
        let own = try apply(intent: .rollDice, to: states[6], actor: viewer)
        let current = GameCatchUpHistory.advance(nil, from: states[6], to: own, viewer: viewer)
        XCTAssertEqual(current.ownRoll, own.productionReceipt(from: states[6], for: viewer))
    }

    func testSkippedMessagesAndSiblingReplacement() throws {
        let fixture = UXTestFixtures.catchUp
        let first = fixture.states[0]
        let anchor = GameCatchUpHistory.advance(nil, from: nil, to: first, viewer: viewer)
        let history = GameCatchUpHistory.advance(anchor, from: first, to: fixture.final, viewer: viewer)
        XCTAssertEqual(history, fixture.history)
        let sibling = UXTestFixtures.noProduction.final
        let replacement = GameCatchUpHistory.advance(history, from: fixture.final, to: sibling, viewer: viewer)
        XCTAssertTrue(replacement.missing)
        XCTAssertTrue(replacement.seen)
        XCTAssertTrue(replacement.gains.isEmpty)
        XCTAssertFalse(replacement.summary.contains("No resources"))
        XCTAssertTrue(UXTestFixtures.noProduction.history.summary.contains("No resources"))
        XCTAssertTrue(GameCatchUpHistory.advance(nil, from: nil, to: fixture.final, viewer: viewer).missing)
    }
}
