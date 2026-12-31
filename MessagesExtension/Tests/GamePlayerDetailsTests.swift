import ULS_CoreGame
import XCTest
@testable import MessagesExtensionSupport

final class GamePlayerDetailsTests: XCTestCase {
    func testCompactTabNamesKeepTheDistinguishingCharacters() {
        let names = ["alexander_17", "alexander_27", "山田あかり"]
        XCTAssertEqual(names.map { GameInfoPlayerSummary.compactName($0, among: names) },
                       ["al…17", "al…27", "山田あかり"])
        let unequal = ["alexander_17", "alexander_117"]
        XCTAssertEqual(unequal.map { GameInfoPlayerSummary.compactName($0, among: unequal) },
                       ["al…7", "al…17"])
        let prefix = ["alexander", "alexander_17"]
        XCTAssertEqual(prefix.map { GameInfoPlayerSummary.compactName($0, among: prefix) },
                       ["alexander", "al…_1…"])
        let shared = ["山田あかり姉さん", "山田あかり妹さん"]
        XCTAssertEqual(shared.map { GameInfoPlayerSummary.compactName($0, among: shared) },
                       ["山田…姉さ…", "山田…妹さ…"])
    }

    func testHiddenScoreIsVisibleOnlyToOwnerAndIncludesNewCards() {
        let state = makeState()
        let local = model(player: "A", viewer: "A", state: state)
        XCTAssertEqual(local.hiddenVictoryPoints, 2)
        XCTAssertEqual(local.totalVictoryPoints, local.player.victoryPoints + 2)
        XCTAssertNil(model(player: "B", viewer: "A", state: state).hiddenVictoryPoints)
        XCTAssertNil(model(player: "A", viewer: nil, state: state).hiddenVictoryPoints)
    }

    func testPlayedCountsComeFromPublicActionsNotHeldInventory() {
        let result = model(player: "A", viewer: "A", state: makeState())
        let counts = Dictionary(uniqueKeysWithValues: result.playedCards.map { ($0.kind, $0.count) })
        XCTAssertEqual(counts[.knight], 3)
        XCTAssertEqual(counts[.monopoly], 2)
        XCTAssertEqual(counts[.yearOfPlenty], 1)
        XCTAssertEqual(counts[.roadBuilding], 1)
        XCTAssertEqual(counts[.victoryPoint], 1)
        let other = model(player: "B", viewer: "A", state: makeState())
        XCTAssertTrue(other.playedCards.isEmpty)
        XCTAssertEqual(other.player.developmentCardCount, 5)
        XCTAssertEqual(GameEndDevelopmentCardGroup.accessibilitySummary(for: other.playedCards),
                       "No development cards played or revealed")
        let summary = GameEndDevelopmentCardGroup.accessibilitySummary(for: result.playedCards)
        XCTAssertTrue(summary.contains("Knight: 3 played"))
        XCTAssertTrue(summary.contains("Victory Point: 1 revealed"))
    }

    func testHeldAndRecordCopyMatchesCounts() {
        let zero = model(player: "B", viewer: "A", state: makeState(handB: .init(), cardsB: .init()))
        XCTAssertEqual(zero.resourceCountText, "0 resources")
        XCTAssertEqual(zero.developmentCountText, "0 Dev Cards held")
        XCTAssertEqual(zero.heldCardsDescription, "0 resource cards, 0 development cards")
        XCTAssertEqual(zero.savedRecordText, "No finished games saved on this device")

        let win = makeState(reason: .victory, winner: "B")
        let one = model(player: "B", viewer: "A", state: makeState(handB: .init(wood: 1), cardsB: .init(knight: 1)), saved: [win])
        XCTAssertEqual(one.resourceCountText, "1 resource")
        XCTAssertEqual(one.developmentCountText, "1 Dev Card held")
        XCTAssertEqual(one.heldCardsDescription, "1 resource card, 1 development card")
        XCTAssertEqual(one.savedRecordText, "1 win · 1 game saved on this device")

        let many = model(player: "B", viewer: "A", state: makeState(), saved: [win, win])
        XCTAssertEqual(many.resourceCountText, "4 resources")
        XCTAssertEqual(many.developmentCountText, "5 Dev Cards held")
        XCTAssertEqual(many.heldCardsDescription, "4 resource cards, 5 development cards")
        XCTAssertEqual(many.savedRecordText, "2 wins · 2 games saved on this device")
    }

    func testWinRateCountsOnlySavedDecidedGamesContainingPlayer() {
        let state = makeState()
        let saved = [makeState(reason: .victory, winner: "A"), makeState(reason: .victory, winner: "B"),
                     makeState(reason: .draw), makeState(reason: .hostEnded), state]
        let result = model(player: "A", viewer: "A", state: state, saved: saved)
        XCTAssertEqual(result.savedDecidedGames, 3)
        XCTAssertEqual(result.savedWins, 1)
        XCTAssertEqual(result.winRate, "33%")
        XCTAssertEqual(model(player: "A", viewer: "A", state: state).winRate, "—")
    }

    func testSelectionUsesCurrentMembershipAndActualViewerForPrivateScore() throws {
        let state = makeState()
        let screen = GameScreenModelBuilder.build(context: GameScreenContext(selectedState: state,
            actingAs: "A", contextBanner: "", contextMeta: "", actionAvailability: .none, modeAvailability: .none))
        let local = try XCTUnwrap(GamePlayerDetailsModel.select(playerID: "A", players: screen.gameInfo.players,
            state: state, viewer: "A", savedStates: []))
        XCTAssertEqual(local.player.resourceCardCount, 5)
        XCTAssertEqual(local.player.developmentCardCount, 3)
        XCTAssertEqual(local.hiddenVictoryPoints, 2)
        // A stale summary's isLocalPlayer flag must never grant private access after actor changes.
        let changedViewer = try XCTUnwrap(GamePlayerDetailsModel.select(playerID: "A", players: screen.gameInfo.players,
            state: state, viewer: "B", savedStates: []))
        XCTAssertNil(changedViewer.hiddenVictoryPoints)
        XCTAssertNil(GamePlayerDetailsModel.select(playerID: "missing", players: screen.gameInfo.players,
            state: state, viewer: "A", savedStates: []))
        XCTAssertNil(GamePlayerDetailsModel.select(playerID: "A", players: [],
            state: state, viewer: "A", savedStates: []))
    }

    private func model(player: String, viewer: String?, state: CoreGameStateV1,
                       saved: [CoreGameStateV1] = []) -> GamePlayerDetailsModel {
        let screen = GameScreenModelBuilder.build(context: GameScreenContext(selectedState: state,
            actingAs: viewer, contextBanner: "", contextMeta: "", actionAvailability: .none, modeAvailability: .none))
        return .build(player: screen.gameInfo.players.first { $0.id == player }!,
                      state: state, viewer: viewer, savedStates: saved)
    }

    private func makeState(reason: GameEndReasonV1? = nil, winner: String? = nil,
                           handB: ResourceHandV1 = .init(ore: 4),
                           cardsB: DevCardInventoryV1 = .init(knight: 2, victoryPoint: 3)) -> CoreGameStateV1 {
        CoreGameStateV1(gameId: "details", rev: 10, prevHash: nil, stateHash: "", roster: ["A", "B"],
            currentPlayer: "A", phase: reason == nil ? .turn : .gameOver,
            seed: 1, diceRngState: 2,
            resourcesByPlayer: ["A": ResourceHandV1(wood: 3, brick: 2), "B": handB],
            devCardsByPlayer: ["A": DevCardInventoryV1(monopoly: 1, victoryPoint: 1),
                               "B": cardsB],
            newDevCardsByPlayer: ["A": DevCardInventoryV1(victoryPoint: 1)],
            revealedVictoryPointsByPlayer: ["A": 1], knightsPlayedByPlayer: ["A": 3],
            gameResult: reason.map { GameResultV1(reason: $0, winnerPlayers: winner.map { [$0] } ?? [],
                                                  finalScoresByPlayer: ["A": 10, "B": 5]) },
            auditLog: [AuditActionV1.playKnight, .playMonopoly, .playMonopoly, .playYearOfPlenty, .playRoadBuilding, .revealVictoryPoint]
                .enumerated().map { AuditEntryV1(rev: $0.offset + 1, actor: "A", action: $0.element) })
    }
}
