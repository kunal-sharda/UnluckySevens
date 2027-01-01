struct GameActionAvailability: Equatable {
    let canRoll: Bool
    let canBuild: Bool
    let canTrade: Bool
    let canBuyDevCard: Bool
    let canPlayDevCards: Bool
    let canEndTurn: Bool

    static let none = GameActionAvailability(
        canRoll: false,
        canBuild: false,
        canTrade: false,
        canBuyDevCard: false,
        canPlayDevCards: false,
        canEndTurn: false
    )
}

enum EndTurnReminder: Equatable {
    case off
    case immediate
    case afterIdle(gameId: String)

    static let delay: Duration = .seconds(60)

    static func resolve(_ actions: GameActionAvailability, gameId: String) -> Self {
        guard actions.canEndTurn, !actions.canRoll else { return .off }
        // Use legal builds, not the action dock’s generic Build entry.
        if actions.canBuild || actions.canTrade || actions.canBuyDevCard || actions.canPlayDevCards {
            return .afterIdle(gameId: gameId)
        }
        return .immediate
    }
}
