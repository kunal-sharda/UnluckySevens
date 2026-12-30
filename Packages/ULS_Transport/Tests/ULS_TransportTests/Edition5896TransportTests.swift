import XCTest
import ULS_CoreGame
@_spi(CompactState) import ULS_Transport

final class Edition5896TransportTests: XCTestCase {
    func testInviteAndThreePlayerMoveSurviveDuplicateDelivery() throws {
        for strategy in [BoardGenStrategyV1.randomV1, .noRedAdjacentV1] {
            let rules = BoardRulesV1(strategy: strategy, edition: .edition5896)
            let invite = CoreGameStateV1(gameId: "5896", rev: 0, prevHash: nil, stateHash: "",
                roster: ["A"], currentPlayer: "A", phase: .lobby, seed: nil, diceRngState: nil,
                boardRules: rules).rehashed()
            let payload = try CompactStateTransport.encode(invite)
            var json = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(payload.utf8)) as? [String: Any])
            XCTAssertEqual(json["B"] as? Int, strategy == .randomV1 ? 2 : 3)
            json["B"] = 4
            XCTAssertThrowsError(try CompactStateTransport.decode(String(decoding: JSONSerialization.data(withJSONObject: json), as: UTF8.self)))
            let received = try CompactStateTransport.decode(payload)
            XCTAssertEqual(received, invite)
            let board = StandardBoardGeneratorV1.generate(boardSeed: SeedDeriver(masterSeed: 52).seed(for: .board), rules: rules)
            let desert = try XCTUnwrap(board.resourcesByTile.firstIndex(of: .desert))
            let tile = try XCTUnwrap(board.resourcesByTile.firstIndex(of: .ore))
            let node = StandardBoardTopologyV1.standard().tiles[desert].nodes[0]
            let start = CoreGameStateV1(gameId: "5896", rev: 20, prevHash: "prev", stateHash: "",
                roster: ["A", "B", "C"], currentPlayer: "A", phase: .turn, seed: 52, diceRngState: 1,
                robberRngState: 2, settlementsByNode: [node: "B"], boardRules: received.boardRules,
                board: board, turnState: TurnStateV1(step: .needsRobberMove, lastRoll: .init(d1: 3, d2: 4))).rehashed()
            let next = try apply(intent: .moveRobber(tileID: tile), to: start, actor: "A")
            let message = try CompactStateTransport.encode(next)
            for _ in 0..<3 {
                let copy = try CompactStateTransport.decode(message)
                try validateTransition(from: start, to: copy, actor: "A")
                XCTAssertEqual(copy, next)
                XCTAssertEqual(copy.resourcesByPlayer["B"]?.ore, 1)
                XCTAssertThrowsError(try validateTransition(from: copy, to: copy, actor: "A"))
            }
        }
    }
}
