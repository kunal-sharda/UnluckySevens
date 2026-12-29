@testable import MessagesExtensionSupport
import XCTest

final class GameTutorialStepTests: XCTestCase {
    func testTutorialHasExactlySixteenOrderedGameplaySteps() {
        XCTAssertEqual(GameTutorialStep.all.count, 16)
        XCTAssertEqual(GameTutorialStep.all.map(\.id), GameTutorialStep.ID.allCases)
        XCTAssertTrue(GameTutorialStep.all.allSatisfy { $0.callouts.count <= 3 })
    }

    func testWalkthroughExplainsSetupOrderAndImmediateVP() throws {
        let setup = try XCTUnwrap(GameTutorialStep.all.first { $0.id == .setupSettlement })
        let order = try XCTUnwrap(setup.callouts.first { $0.target == .setupOrder })
        XCTAssertTrue(order.text.contains("shuffle the order for round 1"))
        XCTAssertTrue(order.text.contains("reverse it for round 2"))
        XCTAssertTrue(setup.guidance.contains(order.text))
        XCTAssertTrue(setup.guidance.contains("settlement and a connected road"))

        let dev = try XCTUnwrap(GameTutorialStep.all.first { $0.id == .developmentCards })
        let chooser = try XCTUnwrap(dev.callouts.first { $0.target == .devChooser })
        for text in [dev.guidance, chooser.text] {
            XCTAssertTrue(text.contains("per turn"))
            XCTAssertTrue(text.contains("wait"))
            XCTAssertTrue(text.contains("VP cards count right away"))
        }
        XCTAssertTrue(dev.guidance.contains("stay hidden until you win"))

        XCTAssertTrue(setup.orderedGuideIntroduction.contains("connected road"))
        XCTAssertFalse(setup.orderedGuideIntroduction.contains(order.text))
        XCTAssertTrue(dev.orderedGuideIntroduction.contains("before or after you roll"))
        XCTAssertTrue(dev.orderedGuideIntroduction.contains("stay hidden until you win"))
        XCTAssertFalse(dev.orderedGuideIntroduction.contains("wait"))
    }

    func testFinalStepCombinesStrategyAndScoring() {
        let final = GameTutorialStep.all.last

        XCTAssertEqual(final?.id, .strategy)
        XCTAssertEqual(final?.title, "Strategy")
        XCTAssertTrue(final?.guidance.localizedCaseInsensitiveContains("roads") == true)
        XCTAssertTrue(final?.guidance.contains("Settlements") == true)
        XCTAssertTrue(final?.guidance.contains("cities") == true)
        XCTAssertTrue(final?.callouts.isEmpty == true)
    }

    func testTutorialContainsOnlyReadOnlyPresentationData() {
        XCTAssertTrue(GameTutorialStep.all.allSatisfy { !$0.title.isEmpty })
        XCTAssertTrue(GameTutorialStep.all.allSatisfy { !$0.guidance.isEmpty })
        XCTAssertTrue(GameTutorialStep.all.allSatisfy { !$0.previewAccessibilityLabel.isEmpty })
    }

    func testPreviewAccessibilityLabelsDoNotUseSyntheticRealSurfaceCopy() {
        XCTAssertTrue(
            GameTutorialStep.all.allSatisfy {
                !$0.previewAccessibilityLabel.localizedCaseInsensitiveContains("the real")
            }
        )
    }

    func testEveryTradeStepHasVisibleGuidanceAnchoredToProductionControls() throws {
        let steps = Dictionary(
            uniqueKeysWithValues: GameTutorialStep.all.map { ($0.id, $0) }
        )

        XCTAssertEqual(
            try XCTUnwrap(steps[.playerTrade]).callouts.map(\.target),
            [.tradeGive]
        )
        XCTAssertEqual(
            try XCTUnwrap(steps[.tradeRecipients]).callouts.map(\.target),
            [.tradeRecipients]
        )
        XCTAssertEqual(
            try XCTUnwrap(steps[.bankTrade]).callouts.map(\.target),
            [.maritimeOptions]
        )
    }

    func testApprovedTutorialCorrectionCopyAndVictimAnchor() throws {
        let steps = Dictionary(
            uniqueKeysWithValues: GameTutorialStep.all.map { ($0.id, $0) }
        )

        XCTAssertEqual(
            try XCTUnwrap(steps[.legalPlacement]).callouts.map(\.text),
            ["Settlements must be at least two road lengths apart."]
        )
        XCTAssertEqual(
            try XCTUnwrap(steps[.bankTrade]).callouts.map(\.text),
            ["You can swipe through to see which ports and trades are available."]
        )
        XCTAssertEqual(
            try XCTUnwrap(steps[.discard]).callouts.map(\.text),
            ["Holding 8+ cards when a seven rolls? You’ll have to discard half, rounded down."]
        )

        let victimStep = try XCTUnwrap(steps[.chooseVictim])
        let victimCallout = try XCTUnwrap(victimStep.callouts.first)
        XCTAssertEqual(victimCallout.targetPoint.x, 0.42, accuracy: 0.001)
        XCTAssertEqual(victimCallout.targetPoint.y, 0.55, accuracy: 0.001)
    }
}
