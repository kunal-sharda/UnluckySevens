import ULS_CoreGame

struct TranscriptBubbleCopy: Equatable {
    let caption: String
    let summary: String
    let visual: TranscriptBubbleVisual
    let subcaption: String?
    let accessibilityLabel: String

    init(caption: String, summary: String, visual: TranscriptBubbleVisual,
         spokenCaption: String? = nil, subcaption: String? = nil) {
        self.caption = caption
        self.summary = summary
        self.visual = visual
        self.subcaption = subcaption
        let label = "\(spokenCaption ?? caption). \(summary)"
        switch visual {
        case .trade(let trade): accessibilityLabel = "\(label) \(trade.accessibilityLabel)"
        case .gameOver(let result): accessibilityLabel = "\(label) \(result.scoreLine)"
        default: accessibilityLabel = label
        }
    }
}

enum TranscriptBubbleVisual: Equatable {
    case none
    case lobby(LobbyScreenModel)
    case board(TranscriptBoardVisual)
    case trade(TranscriptTradeVisual)
    case gameOver(TranscriptGameOverVisual)
}

struct TranscriptBoardVisual: Equatable {
    let renderModel: GameBoardRenderModel
    let showsNumberTokens: Bool
}

enum TranscriptBubbleCopyBuilder {
    static func invite(for state: CoreGameStateV1) -> TranscriptBubbleCopy {
        titled(
            "Game Invite",
            summary: "Open this bubble to join the game.",
            visual: lobbyVisual(for: state)
        )
    }

    static func lobbyJoin(to state: CoreGameStateV1, joiningPlayer: String) -> TranscriptBubbleCopy {
        let joiningName = displayName(for: joiningPlayer, in: state)
        let count = state.roster.count
        let playerCountCopy = count == 1 ? "1 player at the table." : "\(count) players at the table."
        return titled(
            "\(joiningName) Joined",
            summary: playerCountCopy,
            visual: lobbyVisual(for: state)
        )
    }

    static func lobbyReconciled(to state: CoreGameStateV1, admittedPlayers: [String]) -> TranscriptBubbleCopy {
        let names = admittedPlayers.map { displayName(for: $0, in: state) }
        let joinedCopy = names.count == 1
            ? "\(names[0]) joined the table."
            : "\(names.joined(separator: " and ")) joined the table."
        return titled(
            "Lobby Updated",
            summary: "\(joinedCopy) \(state.roster.count) players are ready.",
            visual: lobbyVisual(for: state)
        )
    }

    static func lobbyRename(
        from _: CoreGameStateV1,
        to: CoreGameStateV1,
        player: String,
        previousDisplayName: String
    ) -> TranscriptBubbleCopy {
        let updatedDisplayName = displayName(for: player, in: to)
        if previousDisplayName == updatedDisplayName {
            return titled(
                "Name Updated",
                summary: "\(updatedDisplayName) updated their display name.",
                visual: lobbyVisual(for: to)
            )
        }

        return titled(
            "Name Updated",
            summary: "\(previousDisplayName) is now \(updatedDisplayName).",
            visual: lobbyVisual(for: to)
        )
    }

    static func startGame(from _: CoreGameStateV1, to state: CoreGameStateV1) -> TranscriptBubbleCopy {
        update(state, receipt: "Game started with \(state.roster.count) players.")
    }

    static func setupIntent(
        _ intent: SetupIntentV1,
        resultingState state: CoreGameStateV1,
        actor: String
    ) -> TranscriptBubbleCopy {
        let name = displayName(for: actor, in: state)
        let receipt = switch intent {
        case .placeSetupSettlement: "\(name) placed a settlement."
        case .placeSetupRoad: "\(name) placed a road."
        case .placeSetupPair: "\(name) placed a settlement and road."
        }
        return update(state, receipt: state.phase == .turn ? "\(name) finished setup." : receipt)
    }

    static func turnIntent(
        _ intent: TurnIntentV1,
        actor: String,
        resultingState state: CoreGameStateV1
    ) -> TranscriptBubbleCopy {
        let name = displayName(for: actor, in: state)
        let receipt: String
        switch intent {
        case .rollDice:
            if let roll = state.turnState?.lastRoll {
                receipt = "\(name) rolled \(roll.d1) + \(roll.d2) = \(roll.d1 + roll.d2)."
            } else {
                receipt = "\(name) rolled the dice."
            }
        case .submitDiscard: receipt = "\(name) discarded."
        case .moveRobber: receipt = "\(name) moved the robber."
        case let .selectStealVictim(victim):
            receipt = "\(name) stole from \(displayName(for: victim, in: state))."
        case .buildRoad: receipt = "\(name) built a road."
        case .buildSettlement: receipt = "\(name) built a settlement."
        case .buildCity: receipt = "\(name) built a city."
        case .proposeTrade:
            return update(state, receipt: "\(name) offered a trade.", kind: .trade)
        case .acceptTrade:
            return update(state, receipt: "\(name) accepted the trade.", kind: .trade)
        case .declineTrade:
            return update(state, receipt: "\(name) declined the trade.", kind: .trade)
        case .counterTrade:
            return update(state, receipt: "\(name) made a counteroffer.", kind: .trade)
        case .maritimeTrade: receipt = "\(name) traded with the bank or a port."
        case .buyDevCard: receipt = "\(name) bought a Dev Card."
        case .playKnight: receipt = "\(name) played a Knight."
        case .playMonopoly: receipt = "\(name) played Monopoly."
        case .playYearOfPlenty: receipt = "\(name) played Year of Plenty."
        case .playRoadBuilding: receipt = "\(name) played Road Building."
        case .revealVictoryPoint: receipt = "\(name) revealed a victory point."
        case .endTurn: return update(state, receipt: "\(name) ended the turn.", endedTurn: true)
        }
        return update(state, receipt: receipt)
    }

    static func resignation(resultingState state: CoreGameStateV1, actor: String) -> TranscriptBubbleCopy {
        update(state, receipt: "\(displayName(for: actor, in: state)) resigned.")
    }

    static func drawProposed(resultingState state: CoreGameStateV1, actor: String) -> TranscriptBubbleCopy {
        update(state, receipt: "\(displayName(for: actor, in: state)) proposed a draw.", kind: .draw)
    }

    static func drawVote(
        resultingState state: CoreGameStateV1,
        actor: String,
        approved: Bool
    ) -> TranscriptBubbleCopy {
        let name = displayName(for: actor, in: state)
        return update(state, receipt: approved ? "\(name) voted for a draw." : "\(name) declined the draw.",
                      kind: .draw)
    }

    static func hostEnded(resultingState state: CoreGameStateV1, actor: String) -> TranscriptBubbleCopy {
        update(state, receipt: "\(displayName(for: actor, in: state)) ended the game as host.")
    }

    static func resend(_ state: CoreGameStateV1) -> TranscriptBubbleCopy {
        update(state, receipt: "Game update resent.")
    }

    private static func update(
        _ state: CoreGameStateV1, receipt: String, kind: PublicUpdateKindV1 = .gameplay,
        endedTurn: Bool = false
    ) -> TranscriptBubbleCopy {
        if state.phase == .gameOver {
            switch state.gameResult?.reason {
            case .draw:
                return titled("Draw Agreed", summary: "All active players agreed to a draw.",
                              visual: gameOverVisual(for: state, winnerTitle: "Draw"))
            case .hostEnded:
                let host = displayName(for: state.gameResult?.endedByPlayer, in: state)
                return titled("Game Ended", summary: "\(host) ended the game as host. No winner was declared.",
                              visual: gameOverVisual(for: state, winnerTitle: "Game ended"))
            case .victory, nil:
                let winners = winnerNames(in: state)
                let verb = (state.gameResult?.winnerPlayers.count ?? 1) > 1 ? "Win" : "Wins"
                return titled("\(winners) \(verb)", summary: "\(winners) won with \(state.winningVictoryPoints) points.",
                              visual: gameOverVisual(for: state, winnerTitle: "\(winners) won"))
            }
        }

        let next = state.publicContinuation(for: kind)
        let visual = kind == .trade && state.activeTradeOffer != nil
            ? liveTradeVisual(for: state)
            : boardVisual(for: state, showsNumberTokens: state.phase == .turn)
        let headline = next.map { continuation($0, in: state, compact: true) } ?? "Game update"
        let spoken = next.map { continuation($0, in: state, compact: false) } ?? headline
        if endedTurn, case let .roll(id) = next {
            let suffix = "’s turn to roll"
            let name = compactName(displayName(for: id, in: state), suffix: suffix)
            return TranscriptBubbleCopy(caption: name + suffix, summary: receipt, visual: visual,
                                        spokenCaption: spoken)
        }
        let subcaption = receipt.hasSuffix(".") ? String(receipt.dropLast()) : receipt
        return TranscriptBubbleCopy(caption: headline, summary: receipt, visual: visual,
                                    spokenCaption: spoken, subcaption: subcaption)
    }

    private static func compactName(_ name: String, suffix: String) -> String {
        let limit = max(8, 28 - suffix.count)
        return name.count > limit ? String(name.prefix(limit - 1)) + "…" : name
    }

    private static func continuation(
        _ action: PublicContinuationV1, in state: CoreGameStateV1, compact: Bool
    ) -> String {
        func player(_ id: String, _ verb: String) -> String {
            let name = displayName(for: id, in: state)
            let visible = compact ? compactName(name, suffix: " " + verb) : name
            return "\(visible) \(verb)"
        }
        func group(_ ids: [String], single: String, plural: String, fallback: String) -> String {
            if ids.count == 1 { return player(ids[0], single) }
            let names = ids.map { displayName(for: $0, in: state) }
            let list = compact ? names.joined(separator: " & ") : englishList(names)
            let text = "\(list) \(plural)"
            return compact && text.count > 28 ? "\(ids.count) \(fallback)" : text
        }
        switch action {
        case let .settlement(id): return player(id, "places a settlement")
        case let .road(id): return player(id, "places a road")
        case let .roll(id): return player(id, "rolls next")
        case let .discard(id): return player(id, "must discard")
        case let .moveRobber(id): return player(id, "moves the robber")
        case let .chooseVictim(id): return player(id, "chooses whom to rob")
        case let .continueTurn(id): return player(id, "continues")
        case let .reviewCounter(id): return player(id, "reviews the offer")
        case let .tradeReplies(ids):
            return group(ids, single: "replies to the trade", plural: "reply to trade", fallback: "trade replies pending")
        case let .drawVotes(ids):
            return group(ids, single: "votes on a draw", plural: "vote on a draw", fallback: "draw votes pending")
        }
    }

    private static func titled(
        _ title: String,
        summary: String,
        visual: TranscriptBubbleVisual = .none
    ) -> TranscriptBubbleCopy {
        TranscriptBubbleCopy(
            caption: "Unlucky Sevens: \(title)",
            summary: summary,
            visual: visual
        )
    }

    private static func lobbyVisual(for state: CoreGameStateV1) -> TranscriptBubbleVisual {
        .lobby(LobbyScreenModelBuilder.transcriptSnapshot(state: state))
    }

    private static func liveTradeVisual(for state: CoreGameStateV1) -> TranscriptBubbleVisual {
        guard
            let panel = GameTradePanelModelBuilder.build(state: state, actingAs: nil),
            let offer = panel.activeOffer
        else {
            return boardVisual(for: state, showsNumberTokens: true)
        }

        let allEligibleRecipients = Set(state.roster.filter { $0 != offer.proposerPlayerID })
        let recipientScopeLabel = Set(offer.recipientPlayerIDs) == allEligibleRecipients
            ? "To everyone"
            : offer.recipientsLabel

        return .trade(
            TranscriptTradeVisual(
                offer: offer,
                participantStatuses: panel.participantStatuses.filter(\.isTargeted),
                recipientScopeLabel: recipientScopeLabel,
                playerOrder: state.roster
            )
        )
    }

    private static func gameOverVisual(
        for state: CoreGameStateV1,
        winnerTitle: String
    ) -> TranscriptBubbleVisual {
        guard let renderModel = GameBoardRenderModelBuilder.build(state: state) else {
            return .none
        }

        let scores = state.roster.map { player in
            TranscriptGameOverScore(
                id: player,
                displayName: displayName(for: player, in: state),
                points: victoryPoints(for: player, in: state)
            )
        }
        return .gameOver(
            TranscriptGameOverVisual(
                renderModel: renderModel,
                winnerTitle: winnerTitle,
                scores: scores
            )
        )
    }

    private static func boardVisual(
        for state: CoreGameStateV1,
        showsNumberTokens: Bool
    ) -> TranscriptBubbleVisual {
        guard let renderModel = GameBoardRenderModelBuilder.build(state: state) else {
            return .none
        }

        return .board(
            TranscriptBoardVisual(
                renderModel: renderModel,
                showsNumberTokens: showsNumberTokens
            )
        )
    }

    private static func displayName(for playerID: String?, in state: CoreGameStateV1) -> String {
        PlayerPseudonymResolver.displayName(for: playerID, in: state)
    }

    private static func winnerNames(in state: CoreGameStateV1) -> String {
        let names = state.gameResult?.winnerPlayers.map {
            displayName(for: $0, in: state)
        } ?? state.winnerPlayer.map { [displayName(for: $0, in: state)] } ?? []
        return englishList(names)
    }

    private static func englishList(_ values: [String]) -> String {
        switch values.count {
        case 0:
            return ""
        case 1:
            return values[0]
        case 2:
            return "\(values[0]) and \(values[1])"
        default:
            return values.dropLast().joined(separator: ", ") + ", and " + (values.last ?? "")
        }
    }
}
