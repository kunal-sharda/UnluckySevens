@testable import MessagesExtensionSupport
import XCTest

final class GameDiceRollCompletionGateTests: XCTestCase {
    func testStaggeredRollPathsLeaveClearanceEvenAtFullCornerRotation() {
        typealias Path = GameDiceBowlSceneController.RollPath
        // Each segment is linear in X and Z. Its extrema lie at the endpoints,
        // so this also covers every possible relative timing of the two dice.
        let diameter = Float(GameDiceBowlSceneController.dieSide) * sqrt(Float(3))
        for path in [Path.left, Path.right] {
            let side: Float = path.start.x < 0 ? -1 : 1
            for point in [path.start, path.firstImpact, path.secondImpact, path.rest] {
                XCTAssertGreaterThan(point.x * side - diameter / 2, 0.18)
                XCTAssertLessThan(hypot(point.x, point.z) + diameter / 2, 3.28)
            }
        }
        XCTAssertLessThan(Path.left.start.x, 0)
        XCTAssertGreaterThan(Path.right.start.x, 0)
    }

    func testEverySettledDieUsesSixDistinctFacesWithOppositesAddingToSeven() {
        for top in 1...6 {
            let faces = GameDiceBowlSceneController.faceValues(top: top)
            XCTAssertEqual(faces.sorted(), Array(1...6))
            XCTAssertEqual(faces[4], top)
            XCTAssertEqual(faces[0] + faces[2], 7)
            XCTAssertEqual(faces[1] + faces[3], 7)
            XCTAssertEqual(faces[4] + faces[5], 7)
        }
    }

    func testCompletionRunsExactlyOnce() {
        var gate = GameDiceRollCompletionGate()
        var completionCount = 0

        gate.complete { completionCount += 1 }
        gate.complete { completionCount += 1 }

        XCTAssertEqual(completionCount, 1)
        XCTAssertTrue(gate.hasCompleted)
    }
}
