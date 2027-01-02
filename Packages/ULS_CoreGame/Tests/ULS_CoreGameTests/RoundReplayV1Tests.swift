import XCTest
@_spi(CompactState) @testable import ULS_CoreGame

final class RoundReplayV1Tests: XCTestCase {
    private func state(log: [AuditEntryV1] = []) -> CoreGameStateV1 {
        CoreGameStateV1(gameId: "rolling", rev: log.count, prevHash: nil, stateHash: "",
            roster: ["A", "B", "C"], currentPlayer: "A", phase: .turn, seed: 1, diceRngState: 2,
            resourcesByPlayer: ["A": .init(wood: 1), "B": .init(brick: 1), "C": .zero],
            auditLog: log, turnState: .init(step: .afterRoll, lastRoll: .init(d1: 3, d2: 1))).rehashed()
    }

    func testPrunesPastRoundAndLongTurnWithoutLosingAudit() {
        var log: [AuditEntryV1] = []
        for actor in ["A", "B", "C", "A"] {
            for action in [AuditActionV1.rollDice, .endTurn] {
                log = state(log: log).appendingReplayEvent(.init(rev: log.count + 1, actor: actor, action: action),
                    intent: action == .rollDice ? .rollDice : .endTurn)
            }
        }
        XCTAssertEqual(log.count, 8)
        XCTAssertEqual(log.filter { $0.replayV1 != nil }.map(\.rev), Array(3...8))
        for _ in 0..<70 {
            log = state(log: log).appendingReplayEvent(.init(rev: log.count + 1, actor: "B", action: .buildRoad),
                intent: .buildRoad(edgeID: 5))
        }
        XCTAssertEqual(log.count, 78)
        XCTAssertEqual(log.filter { $0.replayV1 != nil }.map(\.rev), Array(15...78))
        XCTAssertEqual(state(log: log).stateHash, state(log: log.map(\.publicEvent)).stateHash)
    }

    func testReplayAfterAcceptanceRequiresMatchingDetailsAndLegacyStillWorks() throws {
        let start = state()
        let proposed = try apply(intent: .proposeTrade(give: .init(wood: 1), receive: .init(brick: 1),
            recipients: ["B"]), to: start, actor: "A")
        let hash = try XCTUnwrap(proposed.activeTradeOffer?.offerHash)
        let accepted = try apply(intent: .acceptTrade(acceptingPlayer: "B", offerHash: hash), to: proposed, actor: "B")
        let end = try apply(intent: .endTurn, to: accepted, actor: "A")
        let bytes = try JSONEncoder().encode(end)
        let decoded = try JSONDecoder().decode(CoreGameStateV1.self, from: bytes)
        XCTAssertEqual(decoded.catchUpPath(from: start), [proposed, accepted, end])
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: bytes) as? [String: Any])
        var events = try XCTUnwrap(json["auditLog"] as? [[String: Any]])
        for value: Any in [[0,1,0,0,0,1,0,0,0,0,1], [255], "invalid", NSNull()] as [Any] {
            events[0]["replayV1"] = value
            json["auditLog"] = events
            let altered = try JSONDecoder().decode(CoreGameStateV1.self, from: JSONSerialization.data(withJSONObject: json))
            XCTAssertEqual(altered, end)
            XCTAssertNil(altered.catchUpPath(from: start))
        }
        let legacy = state(log: [.init(rev: 1, actor: "A", action: .rollDice, rollTotal: 4)])
        let legacyEnd = try apply(intent: .endTurn, to: legacy, actor: "A")
        XCTAssertNil(legacyEnd.auditLog.last?.replayV1)
        XCTAssertEqual(legacyEnd.catchUpPath(from: legacy), [legacyEnd])
    }

    func testOversizedRequestDoesNotDisableLaterTurns() throws {
        let start = state()
        let offer = try apply(intent: .proposeTrade(give: .init(wood: 1), receive: .init(brick: 256),
            recipients: ["B"]), to: start, actor: "A")
        let replacement = try apply(intent: .proposeTrade(give: .init(wood: 1), receive: .init(brick: 1),
            recipients: ["B"]), to: offer, actor: "A")
        let end = try apply(intent: .endTurn, to: replacement, actor: "A")
        XCTAssertNil(end.catchUpPath(from: start))
        XCTAssertEqual(end.catchUpPath(from: offer), [replacement, end])
        XCTAssertNotNil(end.auditLog.last?.replayV1)
    }

    func testDevelopmentArgumentsAndInvalidIndices() {
        let start = state()
        let cases: [(AuditActionV1, TurnIntentV1)] = [
            (.playKnight, .playKnight(tileID: 3, victimPlayer: "C")),
            (.playKnight, .playKnight(tileID: 2, victimPlayer: nil)),
            (.playMonopoly, .playMonopoly(resource: .ore)),
            (.playYearOfPlenty, .playYearOfPlenty(first: .wood, second: .sheep)),
            (.playRoadBuilding, .playRoadBuilding(firstEdgeID: 31, secondEdgeID: 10)),
            (.revealVictoryPoint, .revealVictoryPoint)
        ]
        for (action, intent) in cases {
            var entry = AuditEntryV1(rev: 1, actor: "A", action: action)
            entry.replayV1 = intent.replayArguments(roster: start.roster)
            XCTAssertEqual(entry.replayIntent(in: start), intent)
            XCTAssertNil(entry.publicEvent.replayV1)
        }
        for action in [AuditActionV1.selectStealVictim, .playMonopoly, .submitDiscard] {
            var entry = AuditEntryV1(rev: 1, actor: "A", action: action)
            entry.replayV1 = [255]
            XCTAssertNil(entry.replayIntent(in: start))
        }
    }
}
