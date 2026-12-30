@testable import MessagesExtensionSupport
import ULS_CoreGame
import XCTest

final class GameSettingsSummaryTests: XCTestCase {
    func testDefaultSummaryUsesFirstBetaContract() {
        let summary = GameSettingsSummary()

        XCTAssertEqual(summary.rules, "Standard")
        XCTAssertEqual(summary.board, "Balanced")
        XCTAssertEqual(summary.victory, "10 points")
    }

    func testEditionIsIndependentOfBoardAndVictory() {
        let summary = GameSettingsSummary(boardStrategy: .randomV1, is5896: true)
        XCTAssertEqual(summary.rules, "5896 Edition")
        XCTAssertEqual(summary.board, "Classic random")
        XCTAssertEqual(summary.victory, "10 points")
    }

    func testLegacyRandomBoardIsDescribedHonestly() {
        XCTAssertEqual(
            GameSettingsSummary(boardStrategy: .randomV1).board,
            "Classic random"
        )
    }
}
