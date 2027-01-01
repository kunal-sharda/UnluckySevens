import ULS_CoreGame

struct TranscriptBubbleCopy: Equatable {
    let caption: String
    let summary: String
    let showsAction: Bool
    var subcaption: String? { showsAction ? summary : nil }
    // Messages can also show this text in a collapsed session. Keep the receipt first.
    var messageSummary: String { showsAction ? "\(summary) \(caption)." : summary }
    let visual: TranscriptBubbleVisual
    let accessibilityLabel: String

    init(caption: String, summary: String, visual: TranscriptBubbleVisual,
         spokenCaption: String? = nil, showsAction: Bool = false) {
        self.caption = caption
        self.summary = summary
        self.showsAction = showsAction
        self.visual = visual
        let headline = spokenCaption ?? caption
        let separator = headline.hasSuffix("!") ? " " : ". "
        let label = headline + separator + summary
        switch visual {
        case .trade(let trade): accessibilityLabel = "\(label) \(trade.accessibilityLabel)"
        case .board(let board):
            accessibilityLabel = [label, board.renderModel.ownershipDescription]
                .filter { !$0.isEmpty }.joined(separator: " ")
        case .gameOver(let result):
            accessibilityLabel = [label, result.scoreLine, result.renderModel.ownershipDescription]
                .filter { !$0.isEmpty }.joined(separator: " ")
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
    private static let captionLimit = 28

    static func invite(for state: CoreGameStateV1) -> TranscriptBubbleCopy {
        if state.boardRules?.edition == .edition5896 {
            return TranscriptBubbleCopy(caption: "5896 Edition Invite", summary: GameSettingsSummary.houseRule,
                                        visual: lobbyVisual(for: state))
        }
        return titled(
            "Game Invite",
            summary: "Open this bubble to join the game.",
            visual: lobbyVisual(for: state)
        )
    }

    static func lobbyJoin(to state: CoreGameStateV1, joiningPlayer: String) -> TranscriptBubbleCopy {
        let joiningName = displayName(for: joiningPlayer, in: state)
        let count = state.roster.count
        let playerCountCopy = count == 1 ? "1 player at the table." : "\(count) players at the table."
        let title = "Unlucky Sevens: \(joiningName) Joined"
        let caption = title.count > captionLimit ? compactName(joiningName, alongside: " Joined") + " Joined" : title
        return TranscriptBubbleCopy(
            caption: caption,
            summary: playerCountCopy,
            visual: lobbyVisual(for: state), spokenCaption: title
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
        return update(state, receipt: receipt)
    }

    static func turnIntent(
        _ intent: TurnIntentV1,
        actor: String,
        resultingState state: CoreGameStateV1,
        bonus: DesertBonusV1? = nil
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
        case .endTurn: return update(state, receipt: "\(name) ended the turn.")
        }
        return update(state, receipt: receipt + (bonus.map { " " + $0.publicDescription } ?? ""))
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
        _ state: CoreGameStateV1, receipt: String, kind: PublicUpdateKindV1 = .gameplay
    ) -> TranscriptBubbleCopy {
        if state.phase == .gameOver {
            let visual = gameOverVisual(for: state)
            switch state.gameResult?.reason {
            case .draw:
                return TranscriptBubbleCopy(
                    caption: "It’s a draw!", summary: "All active players agreed to a draw.", visual: visual
                )
            case .hostEnded:
                let host = displayName(for: state.gameResult?.endedByPlayer, in: state)
                return titled("Game Ended", summary: "\(host) ended the game as host. No winner was declared.",
                              visual: visual)
            case .victory, nil:
                let names = winnerNames(in: state)
                let roster = state.roster.map { displayName(for: $0, in: state) }
                let winners = englishList(names.map { TranscriptGameOverScore.shortName($0, among: roster) })
                let count = names.count
                let suffix = count > 1 ? " win" : " wins"
                let caption = count > 1 && winners.count + suffix.count > captionLimit
                    ? "\(count) winners"
                    : compactName(winners, alongside: suffix) + suffix
                return TranscriptBubbleCopy(
                    caption: caption, summary: "\(winners) won with \(state.winningVictoryPoints) points.",
                    visual: visual, spokenCaption: englishList(names) + suffix
                )
            }
        }

        let next = state.publicContinuation(for: kind)
        let visual = kind == .trade && state.activeTradeOffer != nil
            ? liveTradeVisual(for: state, next: next)
            : boardVisual(for: state, showsNumberTokens: state.phase == .turn)
        let headline = next.map { continuation($0, in: state, compact: true) } ?? "Game update"
        let spoken = next.map { continuation($0, in: state, compact: false) } ?? headline
        return TranscriptBubbleCopy(caption: headline, summary: receipt, visual: visual,
                                    spokenCaption: spoken, showsAction: state.phase == .setup || state.phase == .turn)
    }

    private static func compactName(_ name: String, alongside text: String) -> String {
        let limit = max(1, captionLimit - text.count)
        return name.count > limit ? String(name.prefix(limit - 1)) + "…" : name
    }

    private static func continuation(
        _ action: PublicContinuationV1, in state: CoreGameStateV1, compact: Bool
    ) -> String {
        func player(_ id: String, _ suffix: String) -> String {
            let name = displayName(for: id, in: state)
            let visible = compact ? compactName(name, alongside: suffix) : name
            return visible + suffix
        }
        func tradeReplies(_ ids: [String]) -> String {
            let prefix = "Waiting on "
            let names = ids.map { displayName(for: $0, in: state) }
            if !compact { return prefix + englishList(names) }
            if names.count == 1 {
                return prefix + compactName(names[0], alongside: prefix)
            }
            let text = prefix + names.joined(separator: " & ")
            return text.count > captionLimit ? "\(ids.count) trade replies pending" : text
        }
        switch action {
        case let .settlement(id):
            return player(id, compact ? "’s turn to place" : "’s turn to place a settlement")
        case let .road(id):
            let full = "’s turn to place a road"
            let short = compact && displayName(for: id, in: state).count + full.count > captionLimit
            return player(id, short ? " to place a road" : full)
        case let .roll(id): return player(id, "’s turn to roll")
        case let .discard(id): return player(id, "’s turn to discard")
        case let .moveRobber(id): return player(id, " must move the robber")
        case let .chooseVictim(id): return player(id, "’s turn to steal")
        case let .continueTurn(id): return player(id, "’s turn to play")
        case let .reviewCounter(id): return player(id, "’s turn to review")
        case let .tradeReplies(ids):
            return tradeReplies(ids)
        case let .drawVotes(ids):
            if !compact { return "Draw vote pending from " + englishList(ids.map { displayName(for: $0, in: state) }) }
            let voters = ids.map { displayName(for: $0, in: state) }.joined(separator: " & ")
            let suffix = " to vote on a draw"
            if ids.count == 1 { return player(ids[0], suffix) }
            if ids.count == 2, voters.count + " to vote".count <= captionLimit { return voters + " to vote" }
            return "\(ids.count) draw votes pending"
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

    private static func liveTradeVisual(for state: CoreGameStateV1, next: PublicContinuationV1?) -> TranscriptBubbleVisual {
        guard
            let panel = GameTradePanelModelBuilder.build(state: state, actingAs: nil),
            let offer = panel.activeOffer
        else {
            return boardVisual(for: state, showsNumberTokens: true)
        }

        let participants = panel.participantStatuses.filter(\.isTargeted)
        let counters = participants.filter { $0.state == .countered }
        // Pending respondents still act on the original offer. Once the proposer
        // has a single reply to review, show that player's actual terms.
        let review: GameTradeParticipantStatus?
        if case .reviewCounter = next, counters.count == 1, let counter = counters.first,
           !counter.counterGive.isEmpty, !counter.counterReceive.isEmpty {
            review = counter
        } else {
            review = nil
        }

        let allEligibleRecipients = Set(state.roster.filter { $0 != offer.proposerPlayerID })
        let recipientScopeLabel = Set(offer.recipientPlayerIDs) == allEligibleRecipients
            ? "To everyone"
            : offer.recipientsLabel

        return .trade(
            TranscriptTradeVisual(
                offer: offer,
                participantStatuses: participants,
                recipientScopeLabel: recipientScopeLabel,
                playerOrder: state.roster,
                counterForReview: review
            )
        )
    }

    private static func gameOverVisual(for state: CoreGameStateV1) -> TranscriptBubbleVisual {
        guard let renderModel = GameBoardRenderModelBuilder.build(state: state) else {
            return .none
        }

        let scores = state.roster.map { player in
            TranscriptGameOverScore(
                id: player,
                displayName: displayName(for: player, in: state),
                points: state.gameResult?.finalScoresByPlayer[player] ?? victoryPoints(for: player, in: state)
            )
        }
        return .gameOver(
            TranscriptGameOverVisual(
                renderModel: renderModel,
                scores: scores,
                winnerIDs: state.gameResult?.winnerPlayers ?? state.winnerPlayer.map { [$0] } ?? [],
                isDraw: state.gameResult?.reason == .draw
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
        PlayerPseudonymResolver.tableName(for: playerID, in: state)
    }

    private static func winnerNames(in state: CoreGameStateV1) -> [String] {
        state.gameResult?.winnerPlayers.map {
            displayName(for: $0, in: state)
        } ?? state.winnerPlayer.map { [displayName(for: $0, in: state)] } ?? []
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
