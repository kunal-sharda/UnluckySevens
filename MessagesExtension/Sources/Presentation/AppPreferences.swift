import Foundation
import Observation

@MainActor
@Observable
final class AppPreferences {
    static let tutorialPopupsKey = "uls.tutorialPopupsEnabled"
    static let disabledTutorialTipsKey = "uls.disabledTutorialTips"
    static let skipAnimationsKey = "uls.skipAnimations"
    static let learnedDevCardKindsKey = "uls.learnedDevCardKinds"
    static let devCardGeneralIntroSeenKey = "uls.devCardGeneralIntroSeen"

    private static let devTeachingTurnsKey = "uls.devTeachingTurns"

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

    /// Consume only when the card can actually appear. Closing/reopening the host does not repeat it.
    func claimDevPurchaseTeaching(context: GameDevPurchaseTeachingContext?, canBuy: Bool, isBusy: Bool) -> Bool {
        guard shouldShowTip(.devPurchase), canBuy, !isBusy, let context else { return false }
        var turns = userDefaults.dictionary(forKey: Self.devTeachingTurnsKey) as? [String: String] ?? [:]
        guard turns[context.gameID] != context.turnID else { return false }
        turns[context.gameID] = context.turnID
        userDefaults.set(turns, forKey: Self.devTeachingTurnsKey)
        return true
    }

    private let userDefaults: UserDefaults

    var skipsAnimations: Bool {
        didSet {
            userDefaults.set(skipsAnimations, forKey: Self.skipAnimationsKey)
        }
    }

    var tutorialPopupsEnabled: Bool {
        didSet { userDefaults.set(tutorialPopupsEnabled, forKey: Self.tutorialPopupsKey) }
    }

    private var disabledTutorialTips: Set<String> {
        didSet { userDefaults.set(disabledTutorialTips.sorted(), forKey: Self.disabledTutorialTipsKey) }
    }

    func isTipEnabled(_ tip: GameTutorialTip) -> Bool {
        !disabledTutorialTips.contains(tip.rawValue)
    }

    func shouldShowTip(_ tip: GameTutorialTip) -> Bool {
        tutorialPopupsEnabled && isTipEnabled(tip)
    }

    func setTip(_ tip: GameTutorialTip, enabled: Bool) {
        if enabled {
            let wasDisabled = disabledTutorialTips.remove(tip.rawValue) != nil
            if wasDisabled {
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
        userDefaults.removeObject(forKey: Self.learnedDevCardKindsKey)
        userDefaults.removeObject(forKey: Self.devCardGeneralIntroSeenKey)
        tutorialPopupsEnabled = true
    }

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        disabledTutorialTips = Set(userDefaults.stringArray(forKey: Self.disabledTutorialTipsKey) ?? [])
        tutorialPopupsEnabled = userDefaults.object(forKey: Self.tutorialPopupsKey) as? Bool ?? true
        skipsAnimations = userDefaults.bool(forKey: Self.skipAnimationsKey)
    }
}
