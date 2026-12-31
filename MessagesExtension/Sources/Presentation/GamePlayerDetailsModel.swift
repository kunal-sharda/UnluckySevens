import ULS_CoreGame

struct GamePlayerDetailsModel: Identifiable {
    var id: String { player.id }
    let player: GameInfoPlayerSummary
    let hiddenVictoryPoints: Int?
    let roadLength: Int
    let playedCards: [GameEndDevelopmentCardGroup]
    let savedWins: Int
    let savedDecidedGames: Int

    var totalVictoryPoints: Int { player.victoryPoints + (hiddenVictoryPoints ?? 0) }
    var resourceCountText: String { counted(player.resourceCardCount, "resource") }
    var developmentCountText: String { counted(player.developmentCardCount, "Dev Card") + " held" }

    var heldCardsDescription: String {
        counted(player.resourceCardCount, "resource card") + ", " + counted(player.developmentCardCount, "development card")
    }

    var savedRecordText: String {
        guard savedDecidedGames > 0 else { return "No finished games saved on this device" }
        return "\(counted(savedWins, "win")) · \(counted(savedDecidedGames, "game")) saved on this device"
    }

    private func counted(_ count: Int, _ noun: String) -> String {
        "\(count) \(noun)\(count == 1 ? "" : "s")"
    }

    var winRate: String {
        guard savedDecidedGames > 0 else { return "—" }
        return "\(Int((Double(savedWins) / Double(savedDecidedGames) * 100).rounded()))%"
    }

    static func hiddenPoints(player: String, viewer: String?, state: CoreGameStateV1) -> Int? {
        guard player == viewer else { return nil }
        guard let cards = state.visibleDevCards(for: viewer).first(where: { $0.player == player }),
              let playable = cards.revealedPlayable, let newCards = cards.revealedNew else { return nil }
        return playable.victoryPoint + newCards.victoryPoint
    }

    static func select(playerID: String, players: [GameInfoPlayerSummary], state: CoreGameStateV1,
                       viewer: String?, savedStates: [CoreGameStateV1]) -> Self? {
        guard state.roster.contains(playerID), let player = players.first(where: { $0.id == playerID }) else { return nil }
        return build(player: player, state: state, viewer: viewer, savedStates: savedStates)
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
