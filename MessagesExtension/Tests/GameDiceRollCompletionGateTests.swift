@testable import MessagesExtensionSupport
import XCTest
import SceneKit

final class GameDiceRollCompletionGateTests: XCTestCase {
    func testContactRollKeepsAllCornersOnTheirOwnSideThroughImpact() {
        let half = Float(GameDiceBowlSceneController.dieSide) / 2
        for left in [true, false] {
            let die = SCNNode()
            let side: Float = left ? -1 : 1
            for millisecond in 0...Int(GameDiceBowlSceneController.rollDuration * 1000) {
                GameDiceBowlSceneController.contactPose(die, left: left, time: Float(millisecond) / 1000)
                let matrix = die.simdTransform
                let radius = half * sqrt(Float(3))
                XCTAssertLessThan(hypot(die.position.x, die.position.z) + radius, 3.28)
                let reach = half * (abs(matrix.columns.0.x) + abs(matrix.columns.1.x) + abs(matrix.columns.2.x))
                let clearance = side * matrix.columns.3.x - reach
                XCTAssertGreaterThanOrEqual(clearance, -0.00001, "At \(millisecond) ms")
                if millisecond == 480 {
                    XCTAssertEqual(clearance, 0, accuracy: 0.00001)
                    XCTAssertEqual(die.position.z, 0, accuracy: 0.00001)
                    XCTAssertEqual(die.position.y, 1.15, accuracy: 0.00001)
                } else {
                    XCTAssertGreaterThan(clearance, 0)
                }
            }
        }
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
