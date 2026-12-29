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

    private func makeState(reason: GameEndReasonV1? = nil, winner: String? = nil) -> CoreGameStateV1 {
        CoreGameStateV1(gameId: "details", rev: 10, prevHash: nil, stateHash: "", roster: ["A", "B"],
            currentPlayer: "A", phase: reason == nil ? .turn : .gameOver,
            seed: 1, diceRngState: 2,
            resourcesByPlayer: ["A": ResourceHandV1(wood: 3, brick: 2), "B": ResourceHandV1(ore: 4)],
            devCardsByPlayer: ["A": DevCardInventoryV1(monopoly: 1, victoryPoint: 1),
                               "B": DevCardInventoryV1(knight: 2, victoryPoint: 3)],
            newDevCardsByPlayer: ["A": DevCardInventoryV1(victoryPoint: 1)],
            revealedVictoryPointsByPlayer: ["A": 1], knightsPlayedByPlayer: ["A": 3],
            gameResult: reason.map { GameResultV1(reason: $0, winnerPlayers: winner.map { [$0] } ?? [],
                                                  finalScoresByPlayer: ["A": 10, "B": 5]) },
            auditLog: [AuditActionV1.playKnight, .playMonopoly, .playMonopoly, .playYearOfPlenty, .playRoadBuilding, .revealVictoryPoint]
                .enumerated().map { AuditEntryV1(rev: $0.offset + 1, actor: "A", action: $0.element) })
    }
}
