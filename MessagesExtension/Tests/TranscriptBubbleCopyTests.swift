import Messages
import XCTest
import ULS_CoreGame
@testable import MessagesExtensionSupport

final class TranscriptBubbleCopyTests: XCTestCase {
    func testEditionInviteExplainsCapBeforeJoining() {
        let state = makeLobbyState(roster: ["host"], customNames: [:], edition: .edition5896)
        let copy = TranscriptBubbleCopyBuilder.invite(for: state)
        XCTAssertNil(copy.subcaption)
        XCTAssertEqual(copy.caption, "5896 Edition Invite")
        XCTAssertEqual(copy.summary, GameSettingsSummary.houseRule)
        XCTAssertTrue(copy.summary.contains("Cities and additional settlements don't increase the bonus."))
        XCTAssertFalse(TranscriptBubbleCopyBuilder.invite(for: makeLobbyState(roster: ["host"], customNames: [:])).caption.contains("5896"))
    }

    func testLobbyJoinUsesProductCaptionAndSummary() {
        let state = makeLobbyState(roster: ["host", "guest"], customNames: ["guest": "Kunal"])

        let copy = TranscriptBubbleCopyBuilder.lobbyJoin(to: state, joiningPlayer: "guest")

        XCTAssertEqual(copy.caption, "Unlucky Sevens: Kunal Joined")
        XCTAssertEqual(copy.summary, "2 players at the table.")
        guard case let .lobby(model) = copy.visual else {
            return XCTFail("Expected the updated lobby table visual.")
        }
        XCTAssertEqual(model.participants.count, 2)
        XCTAssertEqual(model.participants.last?.displayName, "Kunal")
    }

    func testLongJoinKeepsFullNameForAccessibility() {
        let name = "AlexandriaTheMagnificent"
        let state = makeLobbyState(roster: ["host", "guest"], customNames: ["guest": name])
        let copy = TranscriptBubbleCopyBuilder.lobbyJoin(to: state, joiningPlayer: "guest")
        XCTAssertLessThanOrEqual(copy.caption.count, 28)
        XCTAssertTrue(copy.caption.hasSuffix(" Joined"))
        XCTAssertTrue(copy.accessibilityLabel.contains(name))
    }

    func testLobbyReconciliationNamesAllAdmittedPlayers() {
        let state = makeLobbyState(
            roster: ["host", "alice", "ben"],
            customNames: ["alice": "Alice", "ben": "Ben"]
        )

        let copy = TranscriptBubbleCopyBuilder.lobbyReconciled(
            to: state,
            admittedPlayers: ["alice", "ben"]
        )

        XCTAssertEqual(copy.caption, "Unlucky Sevens: Lobby Updated")
        XCTAssertEqual(copy.summary, "Alice and Ben joined the table. 3 players are ready.")
    }

    func testLobbyVisualsTrackCurrentRosterAndNames() {
        let state = makeLobbyState(roster: ["host", "guest"], customNames: ["guest": "Kunal"])

        XCTAssertNil(TranscriptBubbleCopyBuilder.resend(state).subcaption)
        let inviteCopy = TranscriptBubbleCopyBuilder.invite(for: state)
        let renameCopy = TranscriptBubbleCopyBuilder.lobbyRename(
            from: state,
            to: state,
            player: "guest",
            previousDisplayName: "Kunal"
        )

        guard case let .lobby(inviteModel) = inviteCopy.visual else {
            return XCTFail("Expected an invite lobby table visual.")
        }
        guard case let .lobby(renameModel) = renameCopy.visual else {
            return XCTFail("Expected a renamed lobby table visual.")
        }
        XCTAssertEqual(inviteModel.participants.count, 2)
        XCTAssertEqual(renameModel.participants.last?.displayName, "Kunal")
    }

    func testStartGameUsesNumberlessBoardVisual() throws {
        let fromState = makeLobbyState(roster: ["A", "B"], customNames: [:])
        let toState = makeSetupState()

        let copy = TranscriptBubbleCopyBuilder.startGame(from: fromState, to: toState)

        let visual = try XCTUnwrap(boardVisual(from: copy))
        XCTAssertFalse(visual.showsNumberTokens)
    }

    func testSetupIntentUsesNumberlessBoardVisual() throws {
        let state = makeSetupState()

        let copy = TranscriptBubbleCopyBuilder.setupIntent(
            .placeSetupSettlement(node: 0),
            resultingState: state,
            actor: "A"
        )

        let visual = try XCTUnwrap(boardVisual(from: copy))
        XCTAssertFalse(visual.showsNumberTokens)
    }

    func testTurnEndKeepsReceiptFirstInMessageSummary() throws {
        let state = makeTurnState(currentPlayer: "B", customNames: ["A": "Avery", "B": "Kunal"])
        let intent = TurnIntentV1.endTurn

        let copy = TranscriptBubbleCopyBuilder.turnIntent(intent, actor: "A", resultingState: state)

        XCTAssertEqual(copy.caption, "Kunal’s turn to roll")
        XCTAssertEqual(copy.accessibilityLabel, "Kunal’s turn to roll. Avery ended the turn.")
        let built = try TranscriptTransportSupport.buildMessage(
            encodedEnvelope: "fixture", caption: copy.caption, summaryLabel: copy.messageSummary,
            subcaption: copy.subcaption, session: MSSession(), sessionPolicy: .state(gameId: state.gameId)
        )
        XCTAssertEqual(built.message.summaryText, "Avery ended the turn. Kunal’s turn to roll.")
        XCTAssertEqual((built.message.layout as? MSMessageTemplateLayout)?.subcaption, "Avery ended the turn.")
        XCTAssertEqual(boardVisual(from: copy)?.showsNumberTokens, true)
    }

    func testGameOverUsesFinalScoreVisual() {
        let state = makeTurnState(
            currentPlayer: "A",
            customNames: ["A": "Avery"],
            phase: .gameOver,
            winnerPlayer: "A",
            winningVictoryPoints: 10,
            turnState: nil
        )

        let copy = TranscriptBubbleCopyBuilder.turnIntent(.endTurn, actor: "A", resultingState: state)

        XCTAssertEqual(copy.caption, "Avery wins")
        XCTAssertEqual(copy.messageSummary, "Avery won with 10 points.")
        guard case let .gameOver(visual) = copy.visual else {
            return XCTFail("Expected the final board and score visual.")
        }
        XCTAssertEqual(visual.winnerIDs, ["A"])
        XCTAssertTrue(visual.scoreLine.contains("Avery"))
    }

    func testWinnerUsesFirstNameOrUsernameAndDisambiguatesMatchingNames() {
        for (name, other, expected) in [
            ("Alexandria Morgan", "Blake", "Alexandria"),
            ("Brick_runner7", "Blake", "Brick_runner7"),
            ("Sam Park", "Sam Park", "1 · Sam"),
            ("葵", "葵", "1 · 葵"),
            ("Sam Park", "Sam Lee", "Sam P"),
            ("Sam Park", "Sam Price", "Sam Pa"),
        ] {
            let state = makeTurnState(currentPlayer: "A", customNames: ["A": name, "B": other],
                                      phase: .gameOver, winnerPlayer: "A", winningVictoryPoints: 10, turnState: nil)
            let copy = TranscriptBubbleCopyBuilder.turnIntent(.endTurn, actor: "A", resultingState: state)
            XCTAssertEqual(copy.caption, expected + " wins")
            XCTAssertEqual(copy.summary, expected + " won with 10 points.")
            XCTAssertTrue(copy.accessibilityLabel.contains(name))
        }
    }

    func testSharedVictoryCaptionFitsWholeNamesOrUsesCount() {
        for (name, expected) in [("Avery", "Avery and Blake win"), ("Alexandria Morgan", "Alexandria and Blake win"),
                                 ("LongUsernameForTesting", "2 winners")] {
            let state = makeTurnState(
                currentPlayer: "A", customNames: ["A": name, "B": "Blake"], phase: .gameOver,
                winningVictoryPoints: 10,
                gameResult: GameResultV1(reason: .victory, winnerPlayers: ["A", "B"],
                                         finalScoresByPlayer: ["A": 10, "B": 10]), turnState: nil
            )
            let copy = TranscriptBubbleCopyBuilder.turnIntent(.endTurn, actor: "A", resultingState: state)
            XCTAssertEqual(copy.caption, expected)
            XCTAssertTrue(copy.accessibilityLabel.contains(name + " and Blake win"))
        }
    }

    func testLifecycleReceiptsShowVictoryWhenActionEndsWinningGame() {
        let state = makeTurnState(currentPlayer: "A", customNames: ["A": "Avery"],
                                  phase: .gameOver, winnerPlayer: "A",
                                  winningVictoryPoints: 10, turnState: nil)
        let copies = [
            TranscriptBubbleCopyBuilder.resignation(resultingState: state, actor: "B"),
            TranscriptBubbleCopyBuilder.drawProposed(resultingState: state, actor: "A"),
            TranscriptBubbleCopyBuilder.drawVote(resultingState: state, actor: "A", approved: true),
            TranscriptBubbleCopyBuilder.hostEnded(resultingState: state, actor: "A"),
        ]
        for copy in copies {
            XCTAssertEqual(copy.caption, "Avery wins")
            guard case .gameOver = copy.visual else { return XCTFail("Expected victory visual") }
        }
    }

    func testResignationReceiptSaysPlayContinues() throws {
        let active = makeTurnState(
            currentPlayer: "A",
            customNames: ["A": "Avery", "B": "Blake"]
        )
        let continued = try apply(
            intent: .resign(anchoredTo: active),
            to: active,
            actor: "A"
        )

        let copy = TranscriptBubbleCopyBuilder.resignation(
            resultingState: continued,
            actor: "A"
        )

        XCTAssertEqual(copy.caption, "Blake’s turn to roll")
        XCTAssertEqual(copy.summary, "Avery resigned.")
        guard case .board = copy.visual else {
            return XCTFail("Expected the continuing board visual.")
        }
        XCTAssertEqual(continued.phase, .turn)
        XCTAssertEqual(continued.resignedPlayers, ["A"])
    }

    func testDrawProposalAndRejectionReceiptsKeepPlayActive() throws {
        let active = makeTurnState(
            currentPlayer: "A",
            customNames: ["A": "Avery", "B": "Blake"]
        )
        let proposed = try apply(
            intent: .proposeDraw(anchoredTo: active),
            to: active,
            actor: "A"
        )
        let proposalCopy = TranscriptBubbleCopyBuilder.drawProposed(
            resultingState: proposed,
            actor: "A"
        )

        XCTAssertEqual(proposalCopy.caption, "Blake to vote on a draw")
        XCTAssertEqual(
            proposalCopy.summary,
            "Avery proposed a draw."
        )

        let rejected = try apply(
            intent: .voteDraw(approve: false, anchoredTo: proposed),
            to: proposed,
            actor: "B"
        )
        let rejectionCopy = TranscriptBubbleCopyBuilder.drawVote(
            resultingState: rejected,
            actor: "B",
            approved: false
        )

        XCTAssertEqual(rejectionCopy.caption, "Avery’s turn to roll")
        XCTAssertEqual(rejectionCopy.summary, "Blake declined the draw.")
        XCTAssertEqual(rejected.phase, .turn)
        XCTAssertNil(rejected.drawVote)
    }

    func testUnanimousDrawAndHostEndReceiptsAreNeutral() throws {
        let active = makeTurnState(
            currentPlayer: "A",
            customNames: ["A": "Avery", "B": "Blake"]
        )
        let proposed = try apply(
            intent: .proposeDraw(anchoredTo: active),
            to: active,
            actor: "A"
        )
        let drawn = try apply(
            intent: .voteDraw(approve: true, anchoredTo: proposed),
            to: proposed,
            actor: "B"
        )
        let drawCopy = TranscriptBubbleCopyBuilder.drawVote(
            resultingState: drawn,
            actor: "B",
            approved: true
        )

        XCTAssertNil(drawCopy.subcaption)
        XCTAssertEqual(drawCopy.caption, "It’s a draw!")
        XCTAssertEqual(drawCopy.summary, "All active players agreed to a draw.")

        let ended = try apply(
            intent: .endGame(anchoredTo: active),
            to: active,
            actor: "A"
        )
        let endedCopy = TranscriptBubbleCopyBuilder.hostEnded(
            resultingState: ended,
            actor: "A"
        )

        XCTAssertEqual(endedCopy.caption, "Unlucky Sevens: Game Ended")
        XCTAssertEqual(
            endedCopy.summary,
            "Avery ended the game as host. No winner was declared."
        )
        XCTAssertTrue(ended.gameResult?.winnerPlayers.isEmpty == true)
    }

    func testTradeNamesDistinguishSameNameRecipients() {
        let state = makeTradeState(recipients: ["B", "C"], thirdName: "Maya")
        let copy = TranscriptBubbleCopyBuilder.turnIntent(
            .proposeTrade(give: ResourceHandV1(wheat: 2), receive: ResourceHandV1(ore: 1),
                          recipients: ["B", "C"]), actor: "A", resultingState: state)
        XCTAssertTrue(copy.accessibilityLabel.contains("2 · Maya:"), copy.accessibilityLabel)
        XCTAssertTrue(copy.accessibilityLabel.contains("3 · Maya:"), copy.accessibilityLabel)
    }

    func testLiveTradeToAllPlayersUsesSharedReceipt() {
        let state = makeTradeState(recipients: ["B", "C"])

        let copy = TranscriptBubbleCopyBuilder.turnIntent(
            .proposeTrade(
                give: ResourceHandV1(wheat: 2),
                receive: ResourceHandV1(ore: 1),
                recipients: ["B", "C"]
            ),
            actor: "A",
            resultingState: state
        )

        guard case let .trade(visual) = copy.visual else {
            return XCTFail("Expected the shared live-trade receipt.")
        }
        XCTAssertEqual(copy.caption, "Waiting on Maya & Theo")
        XCTAssertEqual(copy.summary, "Avery offered a trade.")
        XCTAssertEqual(visual.offer.proposerDisplay, "Avery")
        XCTAssertEqual(visual.recipientScopeLabel, "To everyone")
        XCTAssertEqual(visual.playerOrder, state.roster, "Trade pieces must use the board roster, not recipient positions")
    }

    func testPartialTradeDeclineKeepsSharedReceipt() {
        let state = makeTradeState(recipients: ["B", "C"], responses: [
            TradeResponseV1(respondingPlayer: "B", offerHash: "offer", kind: .decline, respondedAtRev: 5)
        ])

        let copy = TranscriptBubbleCopyBuilder.turnIntent(
            .declineTrade(decliningPlayer: "B", offerHash: "offer"),
            actor: "B",
            resultingState: state
        )

        XCTAssertEqual(copy.caption, "Waiting on Theo")
        XCTAssertEqual(copy.summary, "Maya declined the trade.")
        guard case .trade = copy.visual else {
            return XCTFail("Expected the live receipt while another recipient can respond.")
        }
    }

    func testResolvedTradeReturnsToBoard() {
        let state = makeTurnState(currentPlayer: "A", customNames: ["A": "Avery"])

        let accepted = TranscriptBubbleCopyBuilder.turnIntent(
            .acceptTrade(acceptingPlayer: "B", offerHash: "offer"),
            actor: "B",
            resultingState: state
        )
        let finalDecline = TranscriptBubbleCopyBuilder.turnIntent(
            .declineTrade(decliningPlayer: "B", offerHash: "offer"),
            actor: "B",
            resultingState: state
        )

        XCTAssertNotNil(boardVisual(from: accepted))
        XCTAssertNotNil(boardVisual(from: finalDecline))
    }

    func testSetupFollowsActualSnakeOrderThroughOpeningRoll() throws {
        var state = makeSetupState()
        let first = TranscriptBubbleCopyBuilder.startGame(from: state, to: state)
        let session = MSSession()
        XCTAssertEqual(first.caption, "Avery’s turn to place")
        XCTAssertTrue(first.accessibilityLabel.hasPrefix("Avery’s turn to place a settlement."))
        XCTAssertEqual(first.summary, "Game started with 2 players.")
        for (index, expected) in ["Blake", "Blake", "Avery", "Avery"].enumerated() {
            let actor = state.currentPlayer
            let node = try XCTUnwrap(state.legalSetupSettlementNodes(for: actor).first)
            let settlement = SetupIntentV1.placeSetupSettlement(node: node)
            let interim = try apply(intent: settlement, to: state, actor: actor)
            let roadPrompt = TranscriptBubbleCopyBuilder.setupIntent(settlement, resultingState: interim, actor: actor)
            let name = try XCTUnwrap(state.playerDisplayNamesByPlayer[actor])
            XCTAssertEqual(roadPrompt.caption, "\(name)’s turn to place a road")
            XCTAssertEqual(roadPrompt.summary, "\(name) placed a settlement.")
            let edge = try XCTUnwrap(interim.legalSetupRoadEdges(for: actor).first)
            let road = SetupIntentV1.placeSetupRoad(edge: edge)
            state = try apply(intent: road, to: interim, actor: actor)
            let next = TranscriptBubbleCopyBuilder.setupIntent(road, resultingState: state, actor: actor)
            let pair = TranscriptBubbleCopyBuilder.setupIntent(
                .placeSetupPair(settlementNode: node, roadEdge: edge), resultingState: state, actor: actor
            )
            XCTAssertEqual(next.caption, index == 3 ? "Avery’s turn to roll" : "\(expected)’s turn to place")
            XCTAssertEqual(pair.caption, next.caption)
            for copy in [roadPrompt, next, pair] {
                let built = try TranscriptTransportSupport.buildMessage(
                    encodedEnvelope: "fixture", caption: copy.caption, summaryLabel: copy.messageSummary,
                    subcaption: copy.subcaption, session: session, sessionPolicy: .state(gameId: state.gameId)
                )
                let layout = try XCTUnwrap(built.message.layout as? MSMessageTemplateLayout)
                XCTAssertEqual(layout.caption, copy.caption)
                XCTAssertEqual(layout.subcaption, copy.summary)
                XCTAssertEqual(built.message.summaryText, "\(copy.summary) \(copy.caption).")
                XCTAssertTrue(built.message.session === session)
            }
            XCTAssertEqual(next.summary, "\(name) placed a road.")
            XCTAssertEqual(pair.summary, "\(name) placed a settlement and road.")
            XCTAssertEqual(boardVisual(from: pair)?.showsNumberTokens, index == 3)
        }
    }

    func testSevenUsesOrderedDiscardsThenRobberThenVictimWithoutPrivateCards() {
        let seven = DiceRollV1(d1: 4, d2: 3)
        func copy(_ intent: TurnIntentV1, _ step: TurnStepV1, submitted: [String: ResourceHandV1] = [:],
                  actor: String = "B") -> TranscriptBubbleCopy {
            let state = makeTurnState(currentPlayer: "B", customNames: ["A": "Avery", "B": "Blake"],
                turnState: TurnStateV1(step: step, lastRoll: seven, discardRequirementsByPlayer: ["B": 4, "A": 4],
                                       submittedDiscardsByPlayer: submitted))
            return TranscriptBubbleCopyBuilder.turnIntent(intent, actor: actor, resultingState: state)
        }
        let roll = copy(.rollDice, .pendingDiscards)
        XCTAssertEqual(roll.caption, "Avery’s turn to discard")
        XCTAssertEqual(roll.summary, "Blake rolled 4 + 3 = 7.")
        let hand = ResourceHandV1(ore: 4)
        let first = copy(.submitDiscard(player: "A", discarded: hand), .pendingDiscards,
                         submitted: ["A": hand], actor: "A")
        XCTAssertEqual(first.caption, "Blake’s turn to discard")
        XCTAssertEqual(first.accessibilityLabel, "Blake’s turn to discard. Avery discarded.")
        XCTAssertEqual(first.summary, "Avery discarded.")
        let last = copy(.submitDiscard(player: "B", discarded: hand), .needsRobberMove)
        XCTAssertEqual(last.caption, "Blake must move the robber")
        XCTAssertEqual(copy(.rollDice, .needsRobberMove).caption, last.caption)
        let moved = copy(.moveRobber(tileID: 2), .needsRobberSteal)
        XCTAssertEqual(moved.caption, "Blake’s turn to steal")
        XCTAssertEqual(moved.accessibilityLabel, "Blake’s turn to steal. Blake moved the robber.")
        XCTAssertEqual(moved.summary, "Blake moved the robber.")
        XCTAssertEqual(moved.messageSummary, "Blake moved the robber. Blake’s turn to steal.")
        let steal = copy(.selectStealVictim(victimPlayer: "A"), .afterRoll)
        XCTAssertEqual(steal.accessibilityLabel, "Blake’s turn to play. Blake stole from Avery.")
        XCTAssertEqual(copy(.selectStealVictim(victimPlayer: "A"), .needsRoll).caption, "Blake’s turn to roll")
    }

    func testOptionalActionsHaveHistoricalReceiptsWithoutPrescribingAMove() {
        let state = makeTurnState(currentPlayer: "A", customNames: ["A": "Avery"],
                                  turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 5, d2: 3)))
        let cases: [(TurnIntentV1, String)] = [
            (.rollDice, "rolled 5 + 3 = 8"),
            (.buildRoad(edgeID: 3), "built a road"),
            (.buildSettlement(nodeID: 4), "built a settlement"),
            (.buildCity(nodeID: 4), "built a city"),
            (.maritimeTrade(give: .zero, receive: .zero), "traded with the bank or a port"),
            (.buyDevCard, "bought a Dev Card"),
            (.playKnight(tileID: 2, victimPlayer: nil), "played a Knight"),
            (.playMonopoly(resource: .ore), "played Monopoly"),
            (.playRoadBuilding(firstEdgeID: 1, secondEdgeID: 2), "played Road Building"),
            (.playYearOfPlenty(first: .ore, second: .wood), "played Year of Plenty"),
            (.revealVictoryPoint, "revealed a victory point")
        ]
        for (intent, receipt) in cases {
            let copy = TranscriptBubbleCopyBuilder.turnIntent(intent, actor: "A", resultingState: state)
            XCTAssertEqual(copy.caption, "Avery’s turn to play")
            XCTAssertEqual(copy.subcaption, copy.summary)
            XCTAssertEqual(copy.summary, "Avery \(receipt).")
            XCTAssertEqual(copy.accessibilityLabel, "Avery’s turn to play. Avery \(receipt).")
        }
        let resend = TranscriptBubbleCopyBuilder.resend(state)
        XCTAssertEqual(resend.caption, "Avery’s turn to play")
        XCTAssertEqual(resend.summary, "Game update resent.")
        let missing = makeTurnState(currentPlayer: "A", customNames: ["A": "Avery"])
        XCTAssertEqual(TranscriptBubbleCopyBuilder.turnIntent(.rollDice, actor: "A", resultingState: missing).summary,
                       "Avery rolled the dice.")
    }

    func testUnrelatedEventsKeepBoardWhileTradeIsOpen() {
        let state = makeTradeState(recipients: ["B", "C"])
        let build = TranscriptBubbleCopyBuilder.turnIntent(.buildRoad(edgeID: 0), actor: "A", resultingState: state)
        let rejected = TranscriptBubbleCopyBuilder.drawVote(resultingState: state, actor: "B", approved: false)
        for copy in [build, rejected] {
            XCTAssertEqual(copy.caption, "Avery’s turn to play")
            XCTAssertNotNil(boardVisual(from: copy))
        }
    }

    func testCounterShowsTheRespondersTermsOnlyWhenReadyForReview() throws {
        let give = ResourceHandV1(wood: 3)
        let receive = ResourceHandV1(brick: 1)
        func counter(_ id: String) -> TradeResponseV1 {
            TradeResponseV1(respondingPlayer: id, offerHash: "offer", kind: .counter,
                            respondedAtRev: 5, counterGive: give, counterReceive: receive)
        }
        func message(_ recipients: [String], _ replies: [TradeResponseV1]) -> TranscriptBubbleCopy {
            TranscriptBubbleCopyBuilder.turnIntent(
                .counterTrade(counteringPlayer: "B", offerHash: "offer", give: give, receive: receive),
                actor: "B", resultingState: makeTradeState(recipients: recipients, responses: replies))
        }
        let copy = message(["B"], [counter("B")])
        XCTAssertEqual(copy.caption, "Avery’s turn to review")
        XCTAssertEqual(copy.summary, "Maya made a counteroffer.")
        XCTAssertTrue(copy.accessibilityLabel.contains("Maya: Countered with 3 Wood for 1 Brick"))
        guard case let .trade(review) = copy.visual else { return XCTFail("Missing counter") }
        XCTAssertEqual(review.title, "Maya’s counteroffer")
        XCTAssertEqual(review.gives, [.init(resource: .wood, count: 3)])
        XCTAssertEqual(review.wants, [.init(resource: .brick, count: 1)])
        XCTAssertEqual(review.offer.proposerDisplay, "Avery")
        let partial = message(["B", "C"], [counter("B")])
        XCTAssertEqual(partial.caption, "Waiting on Theo")
        let multiple = message(["B", "C"], [counter("C"), counter("B")])
        XCTAssertEqual(multiple.caption, "Avery’s turn to review")
        for update in [partial, multiple] {
            guard case let .trade(original) = update.visual else { return XCTFail("Missing original offer") }
            XCTAssertEqual(original.title, "Avery’s original offer")
            XCTAssertEqual(original.gives, original.offer.give)
            XCTAssertEqual(original.wants, original.offer.receive)
        }
    }

    func testDrawVotesNameOutstandingPlayersAndLeaveRegularMovesAlone() throws {
        let long = "AlexandriaTheMagnificent"
        let base = makeTurnState(currentPlayer: "A", customNames: ["A": long, "B": "Ben", "C": "Maya", "D": "Theo"],
                                 roster: ["A", "B", "C", "D"])
        let vote = try apply(intent: .proposeDraw(anchoredTo: base), to: base, actor: "A")
        let proposal = TranscriptBubbleCopyBuilder.drawProposed(resultingState: vote, actor: "A")
        XCTAssertEqual(proposal.caption, "3 draw votes pending")
        XCTAssertTrue(proposal.accessibilityLabel.contains("Draw vote pending from Ben, Maya, and Theo"))
        let approved = try apply(intent: .voteDraw(approve: true, anchoredTo: vote), to: vote, actor: "B")
        let copy = TranscriptBubbleCopyBuilder.drawVote(resultingState: approved, actor: "B", approved: true)
        XCTAssertEqual(copy.caption, "Maya & Theo to vote")
        XCTAssertEqual(copy.summary, "Ben voted for a draw.")
        let ordinary = TranscriptBubbleCopyBuilder.turnIntent(.endTurn, actor: "B", resultingState: approved)
        XCTAssertTrue(ordinary.caption.hasSuffix("…’s turn to roll"))
        XCTAssertLessThanOrEqual(ordinary.caption.count, 28)
        XCTAssertEqual(ordinary.accessibilityLabel, "\(long)’s turn to roll. Ben ended the turn.")
    }

    private func makeLobbyState(
        roster: [String],
        customNames: [String: String],
        edition: HouseEditionV1? = nil
    ) -> CoreGameStateV1 {
        CoreGameStateV1(
            gameId: "bubble-copy-lobby",
            rev: 1,
            prevHash: "prev",
            stateHash: "",
            roster: roster,
            currentPlayer: roster[0],
            playerDisplayNamesByPlayer: customNames,
            phase: .lobby,
            seed: nil,
            diceRngState: nil,
            resourcesByPlayer: Dictionary(uniqueKeysWithValues: roster.map { ($0, .zero) }),
            boardRules: edition.map { BoardRulesV1(edition: $0) },
            board: nil
        ).rehashed()
    }

    func testPublicBoardDescriptionDistinguishesDuplicateOwnersInTurnAndFinal() {
        for final in [false, true] {
            let state = makeTurnState(currentPlayer: "B", customNames: ["A": "葵", "B": "葵"],
                                      phase: final ? .gameOver : .turn, winnerPlayer: final ? "A" : nil,
                                      winningVictoryPoints: final ? 10 : 0, withPieces: true)
            let copy = TranscriptBubbleCopyBuilder.turnIntent(.endTurn, actor: "A", resultingState: state)
            XCTAssertTrue(copy.accessibilityLabel.contains("1 · 葵: 2 roads, 1 settlement."), copy.accessibilityLabel)
            XCTAssertTrue(copy.accessibilityLabel.contains("2 · 葵: 1 city."), copy.accessibilityLabel)
            XCTAssertFalse(copy.summary.contains("Board."))
        }
    }

    private func makeTurnState(
        currentPlayer: String,
        customNames: [String: String],
        roster: [String] = ["A", "B"],
        phase: PhaseV1 = .turn,
        winnerPlayer: String? = nil,
        winningVictoryPoints: Int = 0,
        gameResult: GameResultV1? = nil,
        withPieces: Bool = false,
        turnState: TurnStateV1? = TurnStateV1(step: .needsRoll, lastRoll: nil)
    ) -> CoreGameStateV1 {
        return CoreGameStateV1(
            gameId: "bubble-copy-turn",
            rev: 4,
            prevHash: "prev",
            stateHash: "",
            roster: roster,
            currentPlayer: currentPlayer,
            playerDisplayNamesByPlayer: customNames,
            phase: phase,
            seed: 1,
            diceRngState: 2,
            robberRngState: 3,
            resourcesByPlayer: Dictionary(uniqueKeysWithValues: roster.map { ($0, .zero) }),
            winnerPlayer: winnerPlayer,
            winningVictoryPoints: winningVictoryPoints,
            gameResult: gameResult,
            settlementsByNode: withPieces ? [1: "A"] : [:],
            citiesByNode: withPieces ? [9: "B"] : [:],
            roadsByEdge: withPieces ? [2: "A", 3: "A"] : [:],
            boardRules: BoardRulesV1(strategy: .randomV1),
            board: StandardBoardGeneratorV1.generate(
                boardSeed: SeedDeriver(masterSeed: 1).seed(for: .board),
                rules: BoardRulesV1(strategy: .randomV1)
            ),
            turnState: turnState
        ).rehashed()
    }

    private func makeSetupState() -> CoreGameStateV1 {
        let roster = ["A", "B"]
        return CoreGameStateV1(
            gameId: "bubble-copy-setup",
            rev: 2,
            prevHash: "prev",
            stateHash: "",
            roster: roster,
            currentPlayer: "A",
            playerDisplayNamesByPlayer: ["A": "Avery", "B": "Blake"],
            phase: .setup,
            seed: 1,
            diceRngState: 2,
            robberRngState: 3,
            resourcesByPlayer: Dictionary(uniqueKeysWithValues: roster.map { ($0, .zero) }),
            boardRules: BoardRulesV1(strategy: .randomV1),
            board: StandardBoardGeneratorV1.generate(
                boardSeed: SeedDeriver(masterSeed: 1).seed(for: .board),
                rules: BoardRulesV1(strategy: .randomV1)
            ),
            setupState: initializeSetupState(roster: roster)
        ).rehashed()
    }

    private func makeTradeState(recipients: [String], responses: [TradeResponseV1] = [], thirdName: String = "Theo") -> CoreGameStateV1 {
        let roster = ["A", "B", "C"]
        let base = CoreGameStateV1(
            gameId: "bubble-copy-trade",
            rev: 4,
            prevHash: "prev",
            stateHash: "",
            roster: roster,
            currentPlayer: "A",
            playerDisplayNamesByPlayer: [
                "A": "Avery",
                "B": "Maya",
                "C": thirdName,
            ],
            phase: .turn,
            seed: 1,
            diceRngState: 2,
            robberRngState: 3,
            resourcesByPlayer: Dictionary(uniqueKeysWithValues: roster.map { ($0, .zero) }),
            activeTradeOffer: TradeOfferV1(
                offerHash: "offer",
                proposer: "A",
                give: ResourceHandV1(wheat: 2),
                receive: ResourceHandV1(ore: 1),
                recipients: recipients,
                createdRev: 4
            ),
            tradeResponses: responses,
            boardRules: BoardRulesV1(strategy: .randomV1),
            board: StandardBoardGeneratorV1.generate(
                boardSeed: SeedDeriver(masterSeed: 1).seed(for: .board),
                rules: BoardRulesV1(strategy: .randomV1)
            ),
            turnState: TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 4, d2: 2))
        )
        return base.rehashed()
    }

    private func boardVisual(from copy: TranscriptBubbleCopy) -> TranscriptBoardVisual? {
        guard case let .board(visual) = copy.visual else {
            return nil
        }
        return visual
    }
}
