struct GameInfoPlayerSummary: Identifiable, Equatable {
    let id: String
    let displayName: String
    let playerTint: GamePlayerTint
    let victoryPoints: Int
    let resourceCardCount: Int
    let developmentCardCount: Int
    let isCurrentPlayer: Bool
    let isLocalPlayer: Bool
    let knightsPlayedCount: Int
    let awardLabels: [String]
}

extension GameInfoPlayerSummary {
    /// Only used if the full tab name cannot fit. Keep the first difference
    /// from the closest matching opponent, including when the suffix is shared.
    static func compactName(_ name: String, among others: [String]) -> String {
        let shared = others.filter { $0 != name }.map {
            zip(name, $0).prefix { pair in pair.0 == pair.1 }.count
        }.max() ?? 0
        guard shared >= 3, shared < name.count, name.count > 5 else { return name }
        let end = name.dropFirst(shared)
        return String(name.prefix(2)) + "…" + String(end.prefix(2)) + (end.count > 2 ? "…" : "")
    }
}
