/// Stable device-local categories for implemented contextual tutorials.
enum GameTutorialTip: String, CaseIterable, Identifiable {
    case firstSettlement
    case secondSettlement
    case production
    case discard
    case moveRobber
    case devPurchase
    case actionCardTiming
    case victoryPointScoring

    var id: String { rawValue }

    var title: String {
        switch self {
        case .firstSettlement: "Your first settlement"
        case .secondSettlement: "Your second settlement"
        case .production: "Collecting resources"
        case .discard: "Discarding on a seven"
        case .moveRobber: "Moving the robber"
        case .devPurchase: "Bank and Development Cards"
        case .actionCardTiming: "Playing Development Cards"
        case .victoryPointScoring: "Victory Point cards"
        }
    }

    static func newCard(_ kind: GameDevCardVisualKind) -> Self {
        kind == .victoryPoint ? .victoryPointScoring : .actionCardTiming
    }
}
