import XCTest
@testable import ULS_CoreGame

final class ProductionReceiptTests: XCTestCase {
    private func pair(blocked: Bool = false, empty: Bool = false, seven: Bool = false) throws -> (CoreGameStateV1, CoreGameStateV1) {
        let rules = BoardRulesV1(strategy: .randomV1)
        let board = StandardBoardGeneratorV1.generate(boardSeed: 1234, rules: rules)
        let tile = try XCTUnwrap(board.numbersByTile.firstIndex { $0 != nil && $0 != 7 })
        let nodes = StandardBoardTopologyV1.standard().tiles[tile].nodes
        let total = seven ? 7 : board.numbersByTile[tile]!
        let seed = try XCTUnwrap((0..<1000).first { i in
            var rng = DeterministicRNG(seed: UInt64(i))
            let roll = rng.rollDice()
            return roll.0 + roll.1 == total
        })
        let start = CoreGameStateV1(gameId: "receipt", rev: 12, prevHash: "prev", stateHash: "",
            roster: ["A","B","C"], currentPlayer: "A", phase: .turn, seed: 1234, diceRngState: UInt64(seed),
            resourcesByPlayer: ["A": .zero, "B": .zero, "C": .zero], bankResources: empty ? .zero : .standardBank,
            settlementsByNode: [nodes[0]: "B"], citiesByNode: [nodes[3]: "B"], roadsByEdge: [:],
            boardRules: rules, board: BoardSetupV1(resourcesByTile: board.resourcesByTile, numbersByTile: board.numbersByTile,
                portsByIndex: board.portsByIndex, robberTile: blocked ? tile : board.robberTile,
                generator: board.generator, boardHash: board.boardHash),
            setupState: nil, turnState: TurnStateV1(step: .needsRoll, lastRoll: nil)).rehashed()
        return (start, try apply(intent: .rollDice, to: start, actor: "A"))
    }

    func testProductionReceipt() throws {
        let (start, rolled) = try pair()
        let receipt = try XCTUnwrap(rolled.productionReceipt(from: start, for: "B"))
        XCTAssertEqual(receipt.gains, rolled.resourcesByPlayer["B"])
        XCTAssertGreaterThanOrEqual(receipt.gains.totalCount, 3)
        XCTAssertEqual(rolled.productionReceipt(from: start, for: "C")?.gains, .zero)
        XCTAssertNil(rolled.productionReceipt(from: start, for: "outsider"))
        let end = try apply(intent: .endTurn, to: rolled, actor: "A")
        XCTAssertNil(end.productionReceipt(from: rolled, for: "B"))
        XCTAssertNil(end.productionReceipt(from: start, for: "B"))
        XCTAssertEqual(end.catchUpPath(from: start), [rolled, end])
        let (differentStart, _) = try pair(empty: true)
        XCTAssertNil(end.catchUpPath(from: differentStart))
    }

    func testProductionReceiptExceptions() throws {
        let (blocked, roll) = try pair(blocked: true)
        XCTAssertEqual(roll.productionReceipt(from: blocked, for: "B")?.blockedByRobber, true)
        let (empty, next) = try pair(empty: true)
        XCTAssertEqual(next.productionReceipt(from: empty, for: "B")?.bankShortage, true)
        let (before, seven) = try pair(seven: true)
        XCTAssertNil(seven.productionReceipt(from: before, for: "B"))
        XCTAssertEqual(seven.turnState?.step, .needsRobberMove)
    }
}
