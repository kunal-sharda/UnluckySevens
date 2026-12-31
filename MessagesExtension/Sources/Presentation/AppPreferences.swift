import Foundation
import Observation

@MainActor
@Observable
final class AppPreferences {
    static let tutorialPopupsKey = "uls.tutorialPopupsEnabled"
    static let disabledTutorialTipsKey = "uls.disabledTutorialTips"
    static let colorBlindModeKey = "uls.colorBlindMode"
    static let skipAnimationsKey = "uls.skipAnimations"
    static let learnedDevCardKindsKey = "uls.learnedDevCardKinds"
    static let devCardGeneralIntroSeenKey = "uls.devCardGeneralIntroSeen"

    private static let seenLessonsKey = "uls.seenLessons"
    private static let seenCuesKey = "uls.seenHelpCues"

    // Only store stable lesson IDs. Never persist hands, scores, quotes or game IDs.
    private func record(_ id: String, key: String) -> Bool {
        var ids = Set(userDefaults.stringArray(forKey: key) ?? [])
        guard ids.insert(id).inserted else { return false }
        userDefaults.set(ids.sorted(), forKey: key)
        return true
    }

    func claimCue(_ id: String) -> Bool {
        record(id, key: Self.seenCuesKey)
    }

    enum PublicPile: String, CaseIterable {
        case bank = "pile.bank"
        case devCards = "pile.devCards"
    }

    // The combined lesson is satisfied by reading it or by discovering both controls.
    func discover(_ pile: PublicPile) {
        guard record(pile.rawValue, key: Self.seenLessonsKey) else { return }
        let seen = Set(userDefaults.stringArray(forKey: Self.seenLessonsKey) ?? [])
        if PublicPile.allCases.allSatisfy({ seen.contains($0.rawValue) }) {
            markRead(.devPurchase)
        }
    }

    func markRead(_ lesson: GameTutorialTip) {
        _ = record(lesson.rawValue, key: Self.seenLessonsKey)
        _ = claimCue(lesson.rawValue)
    }

    func hasUnreadLesson(_ lesson: GameTutorialTip) -> Bool {
        shouldShowTip(lesson)
            && !(userDefaults.stringArray(forKey: Self.seenLessonsKey) ?? []).contains(lesson.rawValue)
    }

    func claimLesson(_ lesson: GameTutorialTip) -> Bool {
        guard shouldShowTip(lesson), record(lesson.rawValue, key: Self.seenLessonsKey) else { return false }
        _ = claimCue(lesson.rawValue)
        return true
    }

    /// Call only for an accepted local purchase whose tutorial can be presented.
    /// The result selects general guidance on the first presentation, then only
    /// the effect for each newly encountered type. No card inventory is stored.
    func claimNewDevCardTeaching(kind: GameDevCardVisualKind) -> Bool? {
        guard shouldShowTip(.newCard(kind)) else { return nil }
        var learned = learnedDevCardKinds
        guard learned.insert(kind.rawValue).inserted else { return nil }
        let showsGeneralIntro = !userDefaults.bool(forKey: Self.devCardGeneralIntroSeenKey)
        userDefaults.set(learned.sorted(), forKey: Self.learnedDevCardKindsKey)
        userDefaults.set(true, forKey: Self.devCardGeneralIntroSeenKey)
        return showsGeneralIntro
    }

    private var learnedDevCardKinds: Set<String> {
        let knownKinds = Set(GameDevCardVisualKind.allCases.map(\.rawValue))
        return Set(userDefaults.stringArray(forKey: Self.learnedDevCardKindsKey) ?? [])
            .intersection(knownKinds)
    }

    private let userDefaults: UserDefaults

    var colorBlindMode: Bool {
        didSet { userDefaults.set(colorBlindMode, forKey: Self.colorBlindModeKey) }
    }

    var skipsAnimations: Bool {
        didSet {
            userDefaults.set(skipsAnimations, forKey: Self.skipAnimationsKey)
        }
    }

    private(set) var tutorialOptInHandled: Bool

    var needsTutorialOptIn: Bool { !tutorialOptInHandled }

    var tutorialPopupsEnabled: Bool {
        didSet {
            userDefaults.set(tutorialPopupsEnabled, forKey: Self.tutorialPopupsKey)
            tutorialOptInHandled = true
        }
    }

    /// A first-lobby choice changes only the master switch, never topic/learning history.
    func chooseTutorialTips(enabled: Bool) {
        tutorialPopupsEnabled = enabled
    }

    private var disabledTutorialTips: Set<String> {
        didSet { userDefaults.set(disabledTutorialTips.sorted(), forKey: Self.disabledTutorialTipsKey) }
    }

    func isTipEnabled(_ tip: GameTutorialTip) -> Bool {
        !disabledTutorialTips.contains(tip.rawValue)
    }

    func shouldShowTip(_ tip: GameTutorialTip) -> Bool {
        tutorialOptInHandled && tutorialPopupsEnabled && isTipEnabled(tip)
    }

    func setTip(_ tip: GameTutorialTip, enabled: Bool) {
        if enabled {
            let wasDisabled = disabledTutorialTips.remove(tip.rawValue) != nil
            if wasDisabled {
                var reset: Set<String> = [tip.rawValue]
                if tip == .devPurchase { reset.formUnion(PublicPile.allCases.map(\.rawValue)) }
                for key in [Self.seenLessonsKey, Self.seenCuesKey] {
                    let remaining = (userDefaults.stringArray(forKey: key) ?? []).filter { !reset.contains($0) }
                    userDefaults.set(remaining, forKey: key)
                }
                let replayedKinds = Set(GameDevCardVisualKind.allCases
                    .filter { GameTutorialTip.newCard($0) == tip }
                    .map(\.rawValue))
                userDefaults.set(learnedDevCardKinds.subtracting(replayedKinds).sorted(),
                                 forKey: Self.learnedDevCardKindsKey)
            }
        }
        else { disabledTutorialTips.insert(tip.rawValue) }
    }

    func enableAllTutorialTips() {
        disabledTutorialTips.removeAll()
        userDefaults.removeObject(forKey: Self.seenLessonsKey)
        userDefaults.removeObject(forKey: Self.seenCuesKey)
        userDefaults.removeObject(forKey: Self.learnedDevCardKindsKey)
        userDefaults.removeObject(forKey: Self.devCardGeneralIntroSeenKey)
        tutorialPopupsEnabled = true
    }

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        disabledTutorialTips = Set(userDefaults.stringArray(forKey: Self.disabledTutorialTipsKey) ?? [])
        let storedGlobal = userDefaults.object(forKey: Self.tutorialPopupsKey) as? Bool
        tutorialOptInHandled = storedGlobal != nil
        tutorialPopupsEnabled = storedGlobal ?? false
        colorBlindMode = userDefaults.bool(forKey: Self.colorBlindModeKey)
        skipsAnimations = userDefaults.bool(forKey: Self.skipAnimationsKey)
    }
}
