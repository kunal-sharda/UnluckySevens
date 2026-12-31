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

    func testPileDiscoveryNeedsBothControlsAcrossLaunchesInEitherOrder() {
        for first in AppPreferences.PublicPile.allCases {
            let prefs = AppPreferences(userDefaults: userDefaults)
            prefs.enableAllTutorialTips()
            prefs.discover(first)
            prefs.discover(first)
            let reopened = AppPreferences(userDefaults: userDefaults)
            XCTAssertTrue(reopened.hasUnreadLesson(.devPurchase))
            reopened.discover(first == .bank ? .devCards : .bank)
            XCTAssertFalse(AppPreferences(userDefaults: userDefaults).claimLesson(.devPurchase))
        }
    }

    func testPileDiscoveryResetsAndPreservesCombinedReads() {
        userDefaults.set(["devPurchase"], forKey: "uls.seenLessons")
        let prefs = AppPreferences(userDefaults: userDefaults)
        XCTAssertFalse(prefs.hasUnreadLesson(.devPurchase))
        prefs.enableAllTutorialTips()
        prefs.discover(.bank)
        prefs.setTip(.devPurchase, enabled: false)
        XCTAssertFalse(prefs.claimLesson(.devPurchase))
        prefs.setTip(.devPurchase, enabled: true)
        prefs.discover(.devCards)
        XCTAssertTrue(prefs.claimLesson(.devPurchase))
        XCTAssertFalse(prefs.claimLesson(.devPurchase))
        prefs.enableAllTutorialTips()
        prefs.tutorialPopupsEnabled = false
        prefs.discover(.bank)
        XCTAssertFalse(prefs.claimLesson(.devPurchase))
        prefs.tutorialPopupsEnabled = true
        XCTAssertTrue(prefs.hasUnreadLesson(.devPurchase))
        prefs.markRead(.devPurchase)
        XCTAssertFalse(prefs.claimLesson(.devPurchase))
    }

    func testProductionLessonSharesManualReadAndSurvivesReopening() throws {
        let prefs = AppPreferences(userDefaults: userDefaults)
        let manual = try XCTUnwrap(GameHelpTopic.production.lesson)
        XCTAssertEqual(manual, .production)
        XCTAssertTrue(prefs.claimCue(GameHelpTopic.production.cueID))
        XCTAssertTrue(prefs.hasUnreadLesson(.production))
        prefs.tutorialPopupsEnabled = false
        XCTAssertFalse(prefs.claimLesson(.production))
        prefs.tutorialPopupsEnabled = true
        XCTAssertTrue(prefs.hasUnreadLesson(.production))
        prefs.markRead(manual)
        XCTAssertFalse(AppPreferences(userDefaults: userDefaults).claimLesson(.production))
        prefs.setTip(.production, enabled: false)
        XCTAssertFalse(prefs.claimLesson(.production))
        prefs.setTip(.production, enabled: true)
        XCTAssertTrue(prefs.claimLesson(.production))
        XCTAssertFalse(AppPreferences(userDefaults: userDefaults).hasUnreadLesson(manual))
    }

    func testColorBlindModeIsOffByDefaultAndPersistsBothChoices() {
        let prefs = AppPreferences(userDefaults: userDefaults)
        XCTAssertFalse(prefs.colorBlindMode)
        prefs.colorBlindMode = true
        let reopened = AppPreferences(userDefaults: userDefaults)
        XCTAssertTrue(reopened.colorBlindMode)
        reopened.colorBlindMode = false
        XCTAssertFalse(AppPreferences(userDefaults: userDefaults).colorBlindMode)
    }

    func testContextualLessonsAreOncePerLearnerAndReadHelpSuppressesAutomaticTeaching() {
        let prefs = AppPreferences(userDefaults: userDefaults)
        let topics: [GameTutorialTip] = [.firstSettlement, .secondSettlement, .discard, .moveRobber, .devPurchase]
        for tip in topics {
            XCTAssertTrue(prefs.hasUnreadLesson(tip))
            XCTAssertTrue(prefs.claimLesson(tip))
            XCTAssertFalse(prefs.hasUnreadLesson(tip))
            XCTAssertFalse(prefs.claimCue(tip.rawValue))
            XCTAssertFalse(AppPreferences(userDefaults: userDefaults).claimLesson(tip))
        }
        prefs.setTip(.discard, enabled: false)
        prefs.setTip(.discard, enabled: true)
        XCTAssertTrue(prefs.claimLesson(.discard))
        XCTAssertFalse(prefs.claimLesson(.devPurchase))
        prefs.enableAllTutorialTips()
        prefs.markRead(.devPurchase)
        XCTAssertFalse(AppPreferences(userDefaults: userDefaults).claimLesson(.devPurchase))
        XCTAssertTrue(prefs.claimLesson(.firstSettlement))
    }

    func testDisabledLessonsWaitAndCuesPersistByTopicWithoutPrivateValues() {
        let prefs = AppPreferences(userDefaults: userDefaults)
        prefs.tutorialPopupsEnabled = false
        XCTAssertFalse(prefs.claimLesson(.devPurchase))
        let id = GameHelpTopic.score(shown: 5, hidden: 2, total: 7).cueID
        XCTAssertTrue(prefs.claimCue(id))
        let reopened = AppPreferences(userDefaults: userDefaults)
        XCTAssertFalse(reopened.claimCue(GameHelpTopic.score(shown: 1, hidden: 0, total: 1).cueID))
        XCTAssertTrue(reopened.claimCue(GameHelpTopic.playerTrade.cueID))
        reopened.setTip(.devPurchase, enabled: false)
        reopened.tutorialPopupsEnabled = true
        XCTAssertFalse(reopened.claimLesson(.devPurchase))
        reopened.setTip(.devPurchase, enabled: true)
        XCTAssertTrue(reopened.claimLesson(.devPurchase))
        reopened.enableAllTutorialTips()
        XCTAssertTrue(reopened.claimCue(id))
    }

    func testFreshProfileWaitsForDecisionWithoutConsumingTeaching() {
        userDefaults.removeObject(forKey: AppPreferences.tutorialPopupsKey)
        let preferences = AppPreferences(userDefaults: userDefaults)
        XCTAssertTrue(preferences.needsTutorialOptIn)
        XCTAssertFalse(preferences.tutorialPopupsEnabled)
        XCTAssertNil(preferences.claimNewDevCardTeaching(kind: .knight))
        XCTAssertFalse(preferences.claimLesson(.devPurchase))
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
            XCTAssertEqual(userDefaults.object(forKey: AppPreferences.tutorialPopupsKey) as? Bool, enabled)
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
        preferences.setTip(.firstSettlement, enabled: false)
        let reopened = AppPreferences(userDefaults: userDefaults)
        XCTAssertFalse(reopened.shouldShowTip(.firstSettlement))
        XCTAssertTrue(reopened.shouldShowTip(.devPurchase))
        XCTAssertTrue(reopened.shouldShowTip(.actionCardTiming))
        XCTAssertTrue(reopened.shouldShowTip(.victoryPointScoring))
        reopened.setTip(.firstSettlement, enabled: true)
        XCTAssertTrue(AppPreferences(userDefaults: userDefaults).shouldShowTip(.firstSettlement))
    }

    func testGlobalPausePreservesIndividualChoicesAndOffPreference() {
        userDefaults.set(false, forKey: AppPreferences.tutorialPopupsKey)
        let preferences = AppPreferences(userDefaults: userDefaults)
        XCTAssertTrue(GameTutorialTip.allCases.allSatisfy { !preferences.shouldShowTip($0) })
        preferences.setTip(.firstSettlement, enabled: false)
        preferences.tutorialPopupsEnabled = true
        XCTAssertFalse(preferences.shouldShowTip(.firstSettlement))
        XCTAssertTrue(preferences.shouldShowTip(.devPurchase))
        preferences.tutorialPopupsEnabled = false
        let reopened = AppPreferences(userDefaults: userDefaults)
        reopened.tutorialPopupsEnabled = true
        XCTAssertFalse(reopened.shouldShowTip(.firstSettlement))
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
