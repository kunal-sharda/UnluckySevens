import SwiftUI
import UIKit
import ULS_CoreGame
import XCTest
@testable import MessagesExtensionSupport

@MainActor
final class TranscriptBubbleImageRendererTests: XCTestCase {
    func testLobbySnapshotsUseCurrentRoster() throws {
        let waiting = makeLobbyState(roster: ["host"])
        let joined = makeLobbyState(roster: ["host", "guest-a", "guest-b"])

        let waitingImage = try render(copy: TranscriptBubbleCopyBuilder.invite(for: waiting))
        let joinedImage = try render(
            copy: TranscriptBubbleCopyBuilder.lobbyJoin(
                to: joined,
                joiningPlayer: "guest-b"
            )
        )

        attach(waitingImage, name: "Transcript - Lobby waiting for players")
        attach(joinedImage, name: "Transcript - Lobby with three players")
    }

    func testFullLobbyUsesAnEmptyTable() throws {
        let state = makeLobbyState(roster: ["host", "a", "b", "c"])
        let copy = TranscriptBubbleCopyBuilder.lobbyJoin(to: state, joiningPlayer: "c")
        guard case let .lobby(model) = copy.visual else { return XCTFail("Missing roster") }
        XCTAssertEqual(model.participants.count, 4)
        let board = TranscriptLobbySnapshotRenderer.emptyBoard(for: model)
        XCTAssertEqual(board.tiles.count, 19)
        XCTAssertTrue(board.tiles.allSatisfy { $0.number == nil && !$0.hasRobber })
        XCTAssertTrue(board.ports.isEmpty && board.roads.isEmpty && board.structures.isEmpty)
        attach(try render(copy: copy), name: "Transcript - Full lobby")
    }

    func testSetupSnapshotUsesActualBoardWithoutNumberTokens() throws {
        let state = makeBoardState(phase: .setup)
        let copy = TranscriptBubbleCopyBuilder.startGame(
            from: makeLobbyState(roster: state.roster),
            to: state
        )

        let image = try render(copy: copy)

        guard case let .board(visual) = copy.visual else {
            return XCTFail("Expected a board visual.")
        }
        XCTAssertFalse(visual.showsNumberTokens)
        attach(image, name: "Transcript - Setup board without number tokens")
    }

    func testTurnSnapshotUsesActualBoardWithNumberTokens() throws {
        let state = makeBoardState(phase: .turn)
        let copy = TranscriptBubbleCopyBuilder.turnIntent(
            .endTurn,
            actor: "A",
            resultingState: state
        )

        let image = try render(copy: copy)

        guard case let .board(visual) = copy.visual else {
            return XCTFail("Expected a board visual.")
        }
        XCTAssertTrue(visual.showsNumberTokens)
        assertBubbleImage(image)
    }

    func testGameOverSnapshotUsesActualBoardWithNumberTokens() throws {
        let state = makeBoardState(phase: .gameOver)
        let copy = TranscriptBubbleCopyBuilder.turnIntent(
            .endTurn,
            actor: "A",
            resultingState: state
        )

        let image = try render(copy: copy)

        guard case let .gameOver(visual) = copy.visual else {
            return XCTFail("Expected a game-over visual.")
        }
        XCTAssertEqual(visual.winnerIDs, ["A"])
        attach(image, name: "Transcript - Game over board with number tokens")
    }

    func testFiveFamilyCheckpointGalleryUsesProductionComponents() throws {
        let lobbyState = makeLobbyState(roster: ["A", "B", "C"])
        let setupState = makeBoardState(phase: .setup)
        let turnState = makeBoardState(phase: .turn)
        let tradeState = makeTradeState()
        let gameOverState = makeBoardState(phase: .gameOver)

        let lobby = try render(
            copy: TranscriptBubbleCopyBuilder.lobbyJoin(
                to: lobbyState,
                joiningPlayer: "C"
            )
        )
        let setup = try render(
            copy: TranscriptBubbleCopyBuilder.startGame(
                from: lobbyState,
                to: setupState
            )
        )
        let gameplay = try render(
            copy: TranscriptBubbleCopyBuilder.turnIntent(
                .endTurn,
                actor: "A",
                resultingState: turnState
            )
        )
        let trade = try render(
            copy: TranscriptBubbleCopyBuilder.turnIntent(
                .proposeTrade(
                    give: ResourceHandV1(wheat: 2),
                    receive: ResourceHandV1(ore: 1),
                    recipients: ["B", "C"]
                ),
                actor: "A",
                resultingState: tradeState
            )
        )
        let gameOver = try render(
            copy: TranscriptBubbleCopyBuilder.turnIntent(
                .endTurn,
                actor: "A",
                resultingState: gameOverState
            )
        )

        let families = ["lobby", "setup", "gameplay", "trade", "game over"]
        let samples = try [lobby, setup, gameplay, trade, gameOver].map(VisualSample.init)
        for i in samples.indices {
            for j in 0..<i {
                XCTAssertGreaterThan(samples[i].changedPixels(from: samples[j]), 100,
                                     "Indistinguishable \(families[i]) and \(families[j]) bubbles")
            }
        }

        attach(lobby, name: "Preview family 1 - Lobby")
        attach(setup, name: "Preview family 2 - Setup")
        attach(gameplay, name: "Preview family 3 - Gameplay")
        attach(trade, name: "Preview family 4 - Trade")
        attach(gameOver, name: "Preview family 5 - Game over")
    }

    func testCounterofferArtworkUsesPublicResponse() throws {
        let state = makeTradeState(counter: true)
        let copy = TranscriptBubbleCopyBuilder.turnIntent(
            .counterTrade(counteringPlayer: "B", offerHash: "checkpoint-offer",
                          give: ResourceHandV1(wood: 3), receive: ResourceHandV1(brick: 1)),
            actor: "B", resultingState: state
        )
        XCTAssertEqual(copy.caption, "Avery’s turn to review")
        attach(try render(copy: copy), name: "Trade - Counteroffer")
    }

    func testSharedGameOverDesignComparison() throws {
        let shortVictory = makeBoardState(phase: .gameOver)
        attach(
            try render(copy: TranscriptBubbleCopyBuilder.turnIntent(
                .endTurn, actor: "A", resultingState: shortVictory
            )),
            name: "Shared result 1 - Production victory"
        )

        let victory = makeBoardState(phase: .gameOver, longNames: true)
        let victoryCopy = TranscriptBubbleCopyBuilder.turnIntent(
            .endTurn, actor: "A", resultingState: victory
        )
        guard case let .gameOver(victoryVisual) = victoryCopy.visual else {
            return XCTFail("Expected final-result artwork.")
        }
        XCTAssertEqual(victoryVisual.winnerIDs, ["A"])
        XCTAssertEqual(victoryCopy.caption, "Alexandria Morgan wins")
        XCTAssertTrue(victoryCopy.accessibilityLabel.contains("Alexandria Morgan"))
        XCTAssertEqual(victoryVisual.scores.map(\.id), victory.roster)
        XCTAssertEqual(victoryVisual.scores.map(\.displayName), [
            "Alexandria Morgan", "Christopher James", "Samantha Williams", "Theodore Anderson",
        ])
        XCTAssertEqual(victoryVisual.scores.map(\.points), [10, 1, 0, 0])
        let victoryImage = try render(copy: victoryCopy)
        XCTAssertFalse(victoryVisual.isDraw)
        attach(victoryImage, name: "Shared result 2 - Production long-name victory")

        let draw = makeBoardState(phase: .gameOver, longNames: true, resultReason: .draw)
        let drawCopy = TranscriptBubbleCopyBuilder.drawVote(
            resultingState: draw, actor: "A", approved: true
        )
        guard case let .gameOver(drawVisual) = drawCopy.visual else {
            return XCTFail("Expected draw artwork.")
        }
        XCTAssertTrue(drawVisual.winnerIDs.isEmpty)
        XCTAssertEqual(drawVisual.standings, drawVisual.scores)
        let reversed = TranscriptGameOverVisual(renderModel: victoryVisual.renderModel,
            scores: Array(victoryVisual.scores.reversed()), winnerIDs: ["A"], isDraw: false)
        XCTAssertEqual(reversed.standings.map(\.id), ["A", "B", "D", "C"])
        XCTAssertEqual(drawCopy.caption, "It’s a draw!")
        XCTAssertEqual(drawVisual.scores.map(\.id), draw.roster)
        XCTAssertEqual(drawVisual.scores.map(\.points), [7, 1, 0, 0])
        let drawImage = try render(copy: drawCopy)
        XCTAssertTrue(drawVisual.isDraw)
        attach(drawImage, name: "Shared result 3 - Production draw")

        let hostState = makeBoardState(phase: .gameOver, resultReason: .hostEnded)
        let hostCopy = TranscriptBubbleCopyBuilder.hostEnded(resultingState: hostState, actor: "A")
        guard case let .gameOver(host) = hostCopy.visual else { return XCTFail("Expected final scores") }
        XCTAssertFalse(host.isDraw)
        XCTAssertTrue(host.winnerIDs.isEmpty)
        let hostImage = try render(copy: hostCopy)
        attach(hostImage, name: "Shared result 4 - Host ended")

        // Same final island, distinct outcome badges above the table.
        func sample(_ image: UIImage, _ rect: CGRect) throws -> VisualSample {
            let pixels = rect.applying(CGAffineTransform(scaleX: image.scale, y: image.scale))
            let crop = try XCTUnwrap(image.cgImage?.cropping(to: pixels))
            return try VisualSample(UIImage(cgImage: crop))
        }
        let island = CGRect(x: 24, y: 85, width: 110, height: 110)
        let badge = CGRect(x: 58, y: 24, width: 42, height: 42)
        XCTAssertLessThan(try sample(victoryImage, island).changedPixels(from: sample(drawImage, island)), 100)
        for image in [victoryImage, hostImage] {
            XCTAssertGreaterThan(try sample(image, badge).changedPixels(from: sample(drawImage, badge)), 100)
        }
    }

    func testFinalResultVisualDoesNotExposePrivateResourcesOrDevCards() {
        for reason in [GameEndReasonV1.victory, .draw] {
            let publicState = makeBoardState(phase: .gameOver, longNames: true, resultReason: reason)
            let privateState = makeBoardState(
                phase: .gameOver, longNames: true, resultReason: reason,
                hiddenResources: ResourceHandV1(wood: 8, brick: 3, sheep: 5, wheat: 4, ore: 7),
                hiddenCards: DevCardInventoryV1(knight: 2, monopoly: 1, roadBuilding: 1, victoryPoint: 3)
            )
            XCTAssertNotEqual(publicState.stateHash, privateState.stateHash)
            let publicCopy = reason == .draw
                ? TranscriptBubbleCopyBuilder.drawVote(resultingState: publicState, actor: "A", approved: true)
                : TranscriptBubbleCopyBuilder.turnIntent(.endTurn, actor: "A", resultingState: publicState)
            let privateCopy = reason == .draw
                ? TranscriptBubbleCopyBuilder.drawVote(resultingState: privateState, actor: "A", approved: true)
                : TranscriptBubbleCopyBuilder.turnIntent(.endTurn, actor: "A", resultingState: privateState)
            XCTAssertEqual(publicCopy, privateCopy, "Private inventories must not change public artwork or copy")
        }
    }

    private func render(copy: TranscriptBubbleCopy) throws -> UIImage {
        let image = try XCTUnwrap(
            TranscriptBubbleImageRenderer.render(
                visual: copy.visual,
                assetBundle: Bundle(for: TranscriptBubbleImageRendererTests.self)
            )
        )
        assertBubbleImage(image)
        return image
    }

    private func attach(_ image: UIImage, name: String) {
        let attachment = XCTAttachment(image: image)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func assertBubbleImage(_ image: UIImage) {
        XCTAssertEqual(TranscriptBubbleImageRenderer.imageSize, CGSize(width: 360, height: 260))
        XCTAssertEqual(
            image.size.width,
            TranscriptBubbleImageRenderer.imageSize.width,
            accuracy: 0.5
        )
        XCTAssertEqual(
            image.size.height,
            TranscriptBubbleImageRenderer.imageSize.height,
            accuracy: 0.5
        )
        XCTAssertGreaterThan(image.pngData()?.count ?? 0, 1_000)
    }

    private func makeLobbyState(roster: [String]) -> CoreGameStateV1 {
        CoreGameStateV1(
            gameId: "transcript-lobby",
            rev: roster.count,
            prevHash: "prev",
            stateHash: "",
            roster: roster,
            currentPlayer: roster[0],
            playerDisplayNamesByPlayer: Dictionary(
                uniqueKeysWithValues: roster.enumerated().map {
                    ($0.element, ["Avery", "Maya", "Theo", "June"][$0.offset])
                }
            ),
            phase: .lobby,
            seed: nil,
            diceRngState: nil,
            resourcesByPlayer: Dictionary(uniqueKeysWithValues: roster.map { ($0, .zero) }),
            boardRules: nil,
            board: nil
        ).rehashed()
    }

    private func makeBoardState(
        phase: PhaseV1,
        longNames: Bool = false,
        resultReason: GameEndReasonV1 = .victory,
        hiddenResources: ResourceHandV1 = .zero,
        hiddenCards: DevCardInventoryV1 = .zero
    ) -> CoreGameStateV1 {
        let roster = longNames ? ["A", "B", "C", "D"] : ["A", "B", "C"]
        let boardRules = BoardRulesV1(strategy: .noRedAdjacentV1)
        let board = StandardBoardGeneratorV1.generate(
            boardSeed: SeedDeriver(masterSeed: 17).seed(for: .board),
            rules: boardRules
        )

        return CoreGameStateV1(
            gameId: "transcript-board",
            rev: phase == .setup ? 2 : 9,
            prevHash: "prev",
            stateHash: "",
            roster: roster,
            currentPlayer: "A",
            playerDisplayNamesByPlayer: longNames ? [
                "A": "Alexandria Morgan",
                "B": "Christopher James",
                "C": "Samantha Williams",
                "D": "Theodore Anderson",
            ] : ["A": "Avery", "B": "Maya", "C": "Theo"],
            phase: phase,
            seed: 17,
            diceRngState: 23,
            robberRngState: 29,
            resourcesByPlayer: Dictionary(uniqueKeysWithValues: roster.map { ($0, hiddenResources) }),
            devCardsByPlayer: Dictionary(uniqueKeysWithValues: roster.map { ($0, hiddenCards) }),
            newDevCardsByPlayer: Dictionary(uniqueKeysWithValues: roster.map { ($0, hiddenCards) }),
            revealedVictoryPointsByPlayer: phase == .gameOver ? ["A": resultReason == .victory ? 9 : 6] : [:],
            winnerPlayer: phase == .gameOver && resultReason == .victory ? "A" : nil,
            winningVictoryPoints: phase == .gameOver && resultReason == .victory ? 10 : 0,
            gameResult: phase == .gameOver && resultReason != .victory
                ? GameResultV1(
                    reason: resultReason, winnerPlayers: [],
                    finalScoresByPlayer: ["A": 7, "B": 1, "C": 0, "D": 0]
                ) : nil,
            settlementsByNode: phase == .setup ? [:] : [0: "A", 9: "B"],
            roadsByEdge: phase == .setup ? [:] : [3: "A"],
            boardRules: boardRules,
            board: board,
            setupState: phase == .setup ? initializeSetupState(roster: roster) : nil,
            turnState: phase == .turn
                ? TurnStateV1(step: .afterRoll, lastRoll: DiceRollV1(d1: 4, d2: 2))
                : nil
        ).rehashed()
    }

    private func makeTradeState(counter: Bool = false) -> CoreGameStateV1 {
        let base = makeBoardState(phase: .turn)
        let offer = TradeOfferV1(
            offerHash: "checkpoint-offer",
            proposer: "A",
            give: ResourceHandV1(wheat: 2),
            receive: ResourceHandV1(ore: 1),
            recipients: counter ? ["B"] : ["B", "C"],
            createdRev: base.rev
        )

        return CoreGameStateV1(
            gameId: base.gameId,
            rev: base.rev,
            prevHash: base.prevHash,
            stateHash: "",
            roster: base.roster,
            currentPlayer: base.currentPlayer,
            playerDisplayNamesByPlayer: base.playerDisplayNamesByPlayer,
            phase: base.phase,
            seed: base.seed,
            diceRngState: base.diceRngState,
            robberRngState: base.robberRngState,
            resourcesByPlayer: base.resourcesByPlayer,
            activeTradeOffer: offer,
            tradeResponses: counter ? [TradeResponseV1(
                respondingPlayer: "B", offerHash: offer.offerHash, kind: .counter, respondedAtRev: base.rev,
                counterGive: ResourceHandV1(wood: 3), counterReceive: ResourceHandV1(brick: 1)
            )] : [],
            settlementsByNode: base.settlementsByNode,
            citiesByNode: base.citiesByNode,
            roadsByEdge: base.roadsByEdge,
            boardRules: base.boardRules,
            board: base.board,
            turnState: base.turnState
        ).rehashed()
    }
}
