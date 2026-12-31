import XCTest
@testable import MessagesExtensionSupport

final class GamePhysicalDiceRollPhaseTests: XCTestCase {
    private let animated = GameMotionPolicy(skipsAnimations: false, reducesMotion: false)

    func testFirstTapSettlesAndSecondTapDismisses() {
        var settled = false
        var dismissals = 0
        func tap() {
            GamePhysicalDiceRollPhase(motionPolicy: animated, hasSettled: settled)
                .handleTap(settle: { settled = true }, dismiss: { dismissals += 1 })
        }

        tap()
        XCTAssertTrue(settled)
        XCTAssertEqual(dismissals, 0)
        tap()
        XCTAssertEqual(dismissals, 1)
    }

    func testNaturalFinishAndMotionPreferencesWaitForDismissal() {
        for (policy, hasSettled) in [
            (animated, true),
            (GameMotionPolicy(skipsAnimations: true, reducesMotion: false), false),
            (GameMotionPolicy(skipsAnimations: false, reducesMotion: true), false),
            (GameMotionPolicy(skipsAnimations: true, reducesMotion: true), false)
        ] {
            let phase = GamePhysicalDiceRollPhase(motionPolicy: policy, hasSettled: hasSettled)
            XCTAssertEqual(phase, .settled)
            var dismissed = false
            phase.handleTap(settle: { XCTFail("Already settled") }, dismiss: { dismissed = true })
            XCTAssertTrue(dismissed)
        }
    }

    func testAccessibilityHintsDescribeEachTap() {
        XCTAssertEqual(GamePhysicalDiceRollPhase.rolling.accessibilityHint, "Skips the remaining dice animation")
        XCTAssertEqual(GamePhysicalDiceRollPhase.settled.accessibilityHint, "Continues to your turn")
    }
}
