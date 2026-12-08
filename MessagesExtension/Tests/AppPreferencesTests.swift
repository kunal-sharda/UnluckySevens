@testable import MessagesExtensionSupport
import XCTest

@MainActor
final class AppPreferencesTests: XCTestCase {
    private var userDefaults: UserDefaults!
    private var suiteName: String!

    override func setUp() {
        super.setUp()
        suiteName = "AppPreferencesTests.\(UUID().uuidString)"
        userDefaults = UserDefaults(suiteName: suiteName)
        // Existing cadence tests describe a player who already enabled teaching.
        userDefaults.set(true, forKey: AppPreferences.tutorialPopupsKey)
    }

    override func tearDown() {
        userDefaults.removePersistentDomain(forName: suiteName)
        userDefaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testDevTeachingWaitsForEligibilityAndFreeSurfaceThenPersistsForTurn() {
        let preferences = AppPreferences(userDefaults: userDefaults)
        let turn = GameDevPurchaseTeachingContext(gameID: "game", turnID: "A:123")
        XCTAssertFalse(preferences.claimDevPurchaseTeaching(context: turn, canBuy: false, isBusy: false))
        XCTAssertFalse(preferences.claimDevPurchaseTeaching(context: turn, canBuy: true, isBusy: true))
        XCTAssertTrue(preferences.claimDevPurchaseTeaching(context: turn, canBuy: true, isBusy: false))
        XCTAssertFalse(preferences.claimDevPurchaseTeaching(context: turn, canBuy: false, isBusy: false))
        XCTAssertFalse(preferences.claimDevPurchaseTeaching(context: turn, canBuy: true, isBusy: false))
        let reopened = AppPreferences(userDefaults: userDefaults)
        XCTAssertFalse(reopened.claimDevPurchaseTeaching(context: turn, canBuy: true, isBusy: false))
        XCTAssertTrue(reopened.claimDevPurchaseTeaching(context: .init(gameID: "game", turnID: "A:456"), canBuy: true, isBusy: false))
        XCTAssertTrue(reopened.claimDevPurchaseTeaching(context: .init(gameID: "other", turnID: "A:123"), canBuy: true, isBusy: false))
    }

    func testDevTeachingSuppressionDoesNotConsumeAnUnseenTurn() {
        let preferences = AppPreferences(userDefaults: userDefaults)
        let turn = GameDevPurchaseTeachingContext(gameID: "game", turnID: "A:123")
        preferences.setTip(.devPurchase, enabled: false)
        XCTAssertFalse(preferences.claimDevPurchaseTeaching(context: turn, canBuy: true, isBusy: false))
        preferences.setTip(.devPurchase, enabled: true)
        preferences.tutorialPopupsEnabled = false
        XCTAssertFalse(preferences.claimDevPurchaseTeaching(context: turn, canBuy: true, isBusy: false))
        preferences.tutorialPopupsEnabled = true
        XCTAssertFalse(preferences.claimDevPurchaseTeaching(context: nil, canBuy: true, isBusy: false))
        XCTAssertTrue(preferences.claimDevPurchaseTeaching(context: turn, canBuy: true, isBusy: false))
    }

    func testFreshProfileWaitsForDecisionWithoutConsumingTeaching() {
        userDefaults.removeObject(forKey: AppPreferences.tutorialPopupsKey)
        let preferences = AppPreferences(userDefaults: userDefaults)
        XCTAssertTrue(preferences.needsTutorialOptIn)
        XCTAssertFalse(preferences.tutorialPopupsEnabled)
        XCTAssertNil(preferences.claimNewDevCardTeaching(kind: .knight))
        XCTAssertFalse(preferences.claimDevPurchaseTeaching(context: .init(gameID: "g", turnID: "t"), canBuy: true, isBusy: false))
        XCTAssertNil(userDefaults.object(forKey: AppPreferences.learnedDevCardKindsKey))
        XCTAssertTrue(AppPreferences(userDefaults: userDefaults).needsTutorialOptIn)
    }

    func testEachOptInChoicePersistsAndPreservesTopicsLearningAndOtherSettings() {
        for enabled in [true, false] {
            userDefaults.removePersistentDomain(forName: suiteName)
            userDefaults.set([GameTutorialTip.actionCardTiming.rawValue], forKey: AppPreferences.disabledTutorialTipsKey)
            userDefaults.set(["knight"], forKey: AppPreferences.learnedDevCardKindsKey)
            userDefaults.set(true, forKey: AppPreferences.devCardGeneralIntroSeenKey)
            userDefaults.set(true, forKey: AppPreferences.skipAnimationsKey)
            let preferences = AppPreferences(userDefaults: userDefaults)
            preferences.chooseTutorialTips(enabled: enabled)
            let reopened = AppPreferences(userDefaults: userDefaults)
            XCTAssertFalse(reopened.needsTutorialOptIn)
            XCTAssertTrue(userDefaults.bool(forKey: AppPreferences.tutorialOptInHandledKey))
            XCTAssertEqual(reopened.tutorialPopupsEnabled, enabled)
            XCTAssertFalse(reopened.isTipEnabled(.actionCardTiming))
            XCTAssertEqual(userDefaults.stringArray(forKey: AppPreferences.learnedDevCardKindsKey), ["knight"])
            XCTAssertTrue(userDefaults.bool(forKey: AppPreferences.devCardGeneralIntroSeenKey))
            XCTAssertTrue(reopened.skipsAnimations)
            reopened.tutorialPopupsEnabled = !enabled
            let afterSettings = AppPreferences(userDefaults: userDefaults)
            XCTAssertFalse(afterSettings.needsTutorialOptIn)
            XCTAssertEqual(afterSettings.tutorialPopupsEnabled, !enabled)
            XCTAssertFalse(afterSettings.isTipEnabled(.actionCardTiming))
            XCTAssertEqual(userDefaults.stringArray(forKey: AppPreferences.learnedDevCardKindsKey), ["knight"])
        }
    }

    func testLegacyExplicitGlobalValuesSkipPromptWithoutResettingPreferences() {
        for enabled in [true, false] {
            userDefaults.removePersistentDomain(forName: suiteName)
            userDefaults.set(enabled, forKey: AppPreferences.tutorialPopupsKey)
            userDefaults.set([GameTutorialTip.buildCosts.rawValue], forKey: AppPreferences.disabledTutorialTipsKey)
            let preferences = AppPreferences(userDefaults: userDefaults)
            XCTAssertFalse(preferences.needsTutorialOptIn)
            XCTAssertEqual(preferences.tutorialPopupsEnabled, enabled)
            XCTAssertFalse(preferences.isTipEnabled(.buildCosts))
            XCTAssertFalse(AppPreferences(userDefaults: userDefaults).needsTutorialOptIn)
        }
    }

    func testNewDevTeachingShowsGeneralGuidanceOnceAndEachEffectOnceAcrossReopen() {
        let preferences = AppPreferences(userDefaults: userDefaults)
        XCTAssertEqual(preferences.claimNewDevCardTeaching(kind: .knight), true)
        XCTAssertNil(preferences.claimNewDevCardTeaching(kind: .knight))
        XCTAssertEqual(preferences.claimNewDevCardTeaching(kind: .monopoly), false)
        let reopened = AppPreferences(userDefaults: userDefaults)
        XCTAssertNil(reopened.claimNewDevCardTeaching(kind: .knight))
        XCTAssertNil(reopened.claimNewDevCardTeaching(kind: .monopoly))
        XCTAssertEqual(reopened.claimNewDevCardTeaching(kind: .yearOfPlenty), false)
        XCTAssertEqual(reopened.claimNewDevCardTeaching(kind: .roadBuilding), false)
        XCTAssertEqual(reopened.claimNewDevCardTeaching(kind: .victoryPoint), false)
        XCTAssertEqual(Set(userDefaults.stringArray(forKey: AppPreferences.learnedDevCardKindsKey) ?? []),
                       Set(GameDevCardVisualKind.allCases.map(\.rawValue)))
    }

    func testVictoryPointCanBeTheFirstLearnedTypeWithoutRepeatingGeneralGuidance() {
        let preferences = AppPreferences(userDefaults: userDefaults)
        XCTAssertEqual(preferences.claimNewDevCardTeaching(kind: .victoryPoint), true)
        XCTAssertEqual(preferences.claimNewDevCardTeaching(kind: .knight), false)
        XCTAssertNil(preferences.claimNewDevCardTeaching(kind: .victoryPoint))
    }

    func testSuppressedNewCardTeachingDoesNotConsumeGeneralOrTypeGuidance() {
        let preferences = AppPreferences(userDefaults: userDefaults)
        preferences.tutorialPopupsEnabled = false
        XCTAssertNil(preferences.claimNewDevCardTeaching(kind: .knight))
        preferences.tutorialPopupsEnabled = true
        preferences.setTip(.actionCardTiming, enabled: false)
        XCTAssertNil(preferences.claimNewDevCardTeaching(kind: .monopoly))
        XCTAssertNil(userDefaults.object(forKey: AppPreferences.devCardGeneralIntroSeenKey))
        preferences.setTip(.actionCardTiming, enabled: true)
        XCTAssertEqual(preferences.claimNewDevCardTeaching(kind: .monopoly), true)
        XCTAssertEqual(preferences.claimNewDevCardTeaching(kind: .knight), false)
    }

    func testGlobalPauseAndEnabledNoOpPreserveLearnedTypes() {
        let preferences = AppPreferences(userDefaults: userDefaults)
        XCTAssertEqual(preferences.claimNewDevCardTeaching(kind: .knight), true)
        preferences.setTip(.actionCardTiming, enabled: true)
        XCTAssertNil(preferences.claimNewDevCardTeaching(kind: .knight))
        preferences.tutorialPopupsEnabled = false
        XCTAssertNil(preferences.claimNewDevCardTeaching(kind: .yearOfPlenty))
        preferences.tutorialPopupsEnabled = true
        XCTAssertNil(preferences.claimNewDevCardTeaching(kind: .knight))
        XCTAssertEqual(preferences.claimNewDevCardTeaching(kind: .yearOfPlenty), false)
    }

    func testReenabledCategoryReplaysOnlyItsTypesWithoutRepeatingGeneralGuidance() {
        let preferences = AppPreferences(userDefaults: userDefaults)
        XCTAssertEqual(preferences.claimNewDevCardTeaching(kind: .knight), true)
        XCTAssertEqual(preferences.claimNewDevCardTeaching(kind: .monopoly), false)
        XCTAssertEqual(preferences.claimNewDevCardTeaching(kind: .victoryPoint), false)
        preferences.setTip(.actionCardTiming, enabled: false)
        preferences.setTip(.actionCardTiming, enabled: true)
        let reopened = AppPreferences(userDefaults: userDefaults)
        XCTAssertEqual(reopened.claimNewDevCardTeaching(kind: .knight), false)
        XCTAssertEqual(reopened.claimNewDevCardTeaching(kind: .monopoly), false)
        XCTAssertNil(reopened.claimNewDevCardTeaching(kind: .victoryPoint))
        reopened.setTip(.victoryPointScoring, enabled: false)
        reopened.setTip(.victoryPointScoring, enabled: true)
        XCTAssertEqual(reopened.claimNewDevCardTeaching(kind: .victoryPoint), false)
        XCTAssertNil(reopened.claimNewDevCardTeaching(kind: .knight))
    }

    func testEnableAllRestartsGeneralAndTypeGuidanceWithoutChangingOtherSettings() {
        let preferences = AppPreferences(userDefaults: userDefaults)
        preferences.skipsAnimations = true
        XCTAssertEqual(preferences.claimNewDevCardTeaching(kind: .knight), true)
        XCTAssertEqual(preferences.claimNewDevCardTeaching(kind: .victoryPoint), false)
        preferences.enableAllTutorialTips()
        let reopened = AppPreferences(userDefaults: userDefaults)
        XCTAssertEqual(reopened.claimNewDevCardTeaching(kind: .knight), true)
        XCTAssertEqual(reopened.claimNewDevCardTeaching(kind: .victoryPoint), false)
        XCTAssertTrue(reopened.skipsAnimations)
    }

    func testLearnedTypeStorageRejectsUnknownValues() {
        userDefaults.set(["unknown", "knight"], forKey: AppPreferences.learnedDevCardKindsKey)
        userDefaults.set(true, forKey: AppPreferences.devCardGeneralIntroSeenKey)
        let preferences = AppPreferences(userDefaults: userDefaults)
        XCTAssertNil(preferences.claimNewDevCardTeaching(kind: .knight))
        XCTAssertEqual(preferences.claimNewDevCardTeaching(kind: .monopoly), false)
        XCTAssertEqual(userDefaults.stringArray(forKey: AppPreferences.learnedDevCardKindsKey),
                       ["knight", "monopoly"])
    }

    func testTutorialDisableAndReenablePersistAcrossPreferenceInstances() {
        let initial = AppPreferences(userDefaults: userDefaults)
        initial.tutorialPopupsEnabled = false
        let reopened = AppPreferences(userDefaults: userDefaults)
        XCTAssertFalse(reopened.tutorialPopupsEnabled)
        XCTAssertFalse(userDefaults.bool(forKey: AppPreferences.tutorialPopupsKey))
        reopened.tutorialPopupsEnabled = true
        XCTAssertTrue(AppPreferences(userDefaults: userDefaults).tutorialPopupsEnabled)
        XCTAssertFalse(reopened.skipsAnimations, "Tutorial preferences must not change animation settings")
    }

    func testIndividualTipsDefaultOnAndPersistIndependently() {
        let preferences = AppPreferences(userDefaults: userDefaults)
        XCTAssertTrue(GameTutorialTip.allCases.allSatisfy { preferences.shouldShowTip($0) })
        preferences.setTip(.buildCosts, enabled: false)
        let reopened = AppPreferences(userDefaults: userDefaults)
        XCTAssertFalse(reopened.shouldShowTip(.buildCosts))
        XCTAssertTrue(reopened.shouldShowTip(.devPurchase))
        XCTAssertTrue(reopened.shouldShowTip(.actionCardTiming))
        XCTAssertTrue(reopened.shouldShowTip(.victoryPointScoring))
        reopened.setTip(.buildCosts, enabled: true)
        XCTAssertTrue(AppPreferences(userDefaults: userDefaults).shouldShowTip(.buildCosts))
    }

    func testGlobalPausePreservesIndividualChoicesAndLegacyOffPreference() {
        userDefaults.set(false, forKey: AppPreferences.tutorialPopupsKey)
        let preferences = AppPreferences(userDefaults: userDefaults)
        XCTAssertTrue(GameTutorialTip.allCases.allSatisfy { !preferences.shouldShowTip($0) })
        preferences.setTip(.buildCosts, enabled: false)
        preferences.tutorialPopupsEnabled = true
        XCTAssertFalse(preferences.shouldShowTip(.buildCosts))
        XCTAssertTrue(preferences.shouldShowTip(.devPurchase))
        preferences.tutorialPopupsEnabled = false
        let reopened = AppPreferences(userDefaults: userDefaults)
        reopened.tutorialPopupsEnabled = true
        XCTAssertFalse(reopened.shouldShowTip(.buildCosts))
        XCTAssertTrue(reopened.shouldShowTip(.devPurchase))
    }

    func testEnableAllRestoresMasterAndEveryTipWithoutChangingOtherSettings() {
        let preferences = AppPreferences(userDefaults: userDefaults)
        preferences.skipsAnimations = true
        for tip in GameTutorialTip.allCases { preferences.setTip(tip, enabled: false) }
        preferences.tutorialPopupsEnabled = false
        preferences.enableAllTutorialTips()
        let reopened = AppPreferences(userDefaults: userDefaults)
        XCTAssertTrue(GameTutorialTip.allCases.allSatisfy { reopened.shouldShowTip($0) })
        XCTAssertTrue(reopened.skipsAnimations)
    }

    func testActionTimingAndVictoryPointTipsCanBeDisabledSeparately() {
        let preferences = AppPreferences(userDefaults: userDefaults)
        preferences.setTip(.newCard(.knight), enabled: false)
        for kind: GameDevCardVisualKind in [.knight, .monopoly, .yearOfPlenty, .roadBuilding] {
            XCTAssertFalse(preferences.shouldShowTip(.newCard(kind)))
        }
        XCTAssertTrue(preferences.shouldShowTip(.newCard(.victoryPoint)))
        preferences.setTip(.victoryPointScoring, enabled: false)
        preferences.setTip(.actionCardTiming, enabled: true)
        XCTAssertFalse(preferences.shouldShowTip(.newCard(.victoryPoint)))
        XCTAssertTrue(preferences.shouldShowTip(.newCard(.knight)))
    }

    func testSkipAnimationsDefaultsOff() {
        XCTAssertFalse(AppPreferences(userDefaults: userDefaults).skipsAnimations)
    }

    func testSkipAnimationsPersistsLocally() {
        let preferences = AppPreferences(userDefaults: userDefaults)
        preferences.skipsAnimations = true

        XCTAssertTrue(AppPreferences(userDefaults: userDefaults).skipsAnimations)
        XCTAssertTrue(userDefaults.bool(forKey: AppPreferences.skipAnimationsKey))
    }
}
