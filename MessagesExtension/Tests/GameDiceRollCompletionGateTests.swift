@testable import MessagesExtensionSupport
import XCTest

final class GameDiceRollCompletionGateTests: XCTestCase {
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
