#if DEBUG
import ULS_CoreGame

struct GamePlayerDetailsPreviewModel: Identifiable {
    var id: String { player.id }
    let player: GameInfoPlayerSummary
    let hiddenVictoryPoints: Int?
    let roadLength: Int
    let playedCards: [GameEndDevelopmentCardGroup]
    let savedWins: Int
    let savedDecidedGames: Int

    var totalVictoryPoints: Int { player.victoryPoints + (hiddenVictoryPoints ?? 0) }
    var winRate: String {
        guard savedDecidedGames > 0 else { return "—" }
        return "\(Int((Double(savedWins) / Double(savedDecidedGames) * 100).rounded()))%"
    }

    static func hiddenPoints(player: String, viewer: String?, state: CoreGameStateV1) -> Int? {
        guard let cards = state.visibleDevCards(for: viewer).first(where: { $0.player == player }),
              let playable = cards.revealedPlayable, let newCards = cards.revealedNew else { return nil }
        return playable.victoryPoint + newCards.victoryPoint
    }

    static func build(player: GameInfoPlayerSummary, state: CoreGameStateV1,
                      viewer: String?, savedStates: [CoreGameStateV1]) -> Self {
        let decided = savedStates.filter {
            $0.roster.contains(player.id) && $0.phase == .gameOver
                && ($0.gameResult?.reason == .victory || $0.gameResult?.reason == .draw)
        }
        return Self(player: player,
            hiddenVictoryPoints: hiddenPoints(player: player.id, viewer: viewer, state: state),
            roadLength: longestRoadLength(for: player.id, in: state),
            playedCards: GameEndScreenModelBuilder.playedDevelopmentCards(for: player.id, in: state),
            savedWins: decided.filter { $0.gameResult?.winnerPlayers.contains(player.id) == true }.count,
            savedDecidedGames: decided.count)
    }
}
#endif
