import XCTest
import ULS_CoreGame
@testable import MessagesExtensionSupport

final class TranscriptGameLedgerTests: XCTestCase {
    func testRecordStateBootstrapsLatestKnownStateAndLastActiveGame() {
        let userDefaults = makeUserDefaults()
        let store = TranscriptGameLedgerStore(userDefaults: userDefaults)
        let state = makeLobbyState(gameId: "game-1", rev: 2, roster: ["host", "guest"])

        store.record(state: state)
        store.markActiveGame(state.gameId)

        let snapshot = store.bootstrapSnapshot()

        XCTAssertEqual(snapshot.latestKnownStatesByGameId[state.gameId]?.rev, 2)
        XCTAssertEqual(snapshot.lastActiveGameId, state.gameId)
        XCTAssertEqual(store.observedJoiners(for: state.gameId), ["guest"])
    }

    func testRecordPersistsLocalActorWithoutChangingCanonicalState() {
        let userDefaults = makeUserDefaults()
        let store = TranscriptGameLedgerStore(userDefaults: userDefaults)
        let state = makeLobbyState(gameId: "game-actor", rev: 2, roster: ["host", "guest"])

        store.record(state: state, localActor: "guest")

        let recovered = store.recoveredStates().first
        XCTAssertEqual(recovered?.state, state)
        XCTAssertEqual(recovered?.localActor, "guest")
    }

    func testRecordBackfillsLocalActorWithoutReplacingNewerState() {
        let userDefaults = makeUserDefaults()
        let store = TranscriptGameLedgerStore(userDefaults: userDefaults)
        let newer = makeLobbyState(gameId: "game-backfill", rev: 3, roster: ["host", "guest"])
        let older = makeLobbyState(gameId: "game-backfill", rev: 2, roster: ["host", "guest"])
        store.record(state: newer)

        store.record(state: older, localActor: "guest")

        XCTAssertEqual(store.recoveredStates().first?.state, newer)
        XCTAssertEqual(store.recoveredStates().first?.localActor, "guest")
    }

    func testRecordJoinDeduplicatesObservedJoiners() {
        let userDefaults = makeUserDefaults()
        let store = TranscriptGameLedgerStore(userDefaults: userDefaults)

        store.recordJoin(actor: "guest-a", gameId: "game-1")
        store.recordJoin(actor: "guest-a", gameId: "game-1")
        store.recordJoin(actor: "guest-b", gameId: "game-1")

        XCTAssertEqual(store.observedJoiners(for: "game-1"), ["guest-a", "guest-b"])
    }

    func testRecordOlderStateDoesNotReplaceNewerLatestState() {
        let userDefaults = makeUserDefaults()
        let store = TranscriptGameLedgerStore(userDefaults: userDefaults)
        let newer = makeLobbyState(gameId: "game-1", rev: 3, roster: ["host", "guest-a"])
        let older = makeLobbyState(gameId: "game-1", rev: 1, roster: ["host"])

        store.record(state: newer)
        store.record(state: older)

        XCTAssertEqual(store.latestState(for: "game-1")?.rev, 3)
        XCTAssertEqual(store.observedJoiners(for: "game-1"), ["guest-a"])
    }

    func testMostRecentStatePrefersNewestRevisionAcrossGames() {
        let userDefaults = makeUserDefaults()
        let store = TranscriptGameLedgerStore(userDefaults: userDefaults)
        let older = makeLobbyState(gameId: "game-1", rev: 1, roster: ["host"])
        let newer = makeLobbyState(gameId: "game-2", rev: 4, roster: ["host", "guest"])

        store.record(state: older)
        store.record(state: newer)

        XCTAssertEqual(store.mostRecentState()?.gameId, "game-2")
        XCTAssertEqual(store.mostRecentState()?.rev, 4)
    }

    func testRecoveredStatesPrioritizeLastActiveGameThenNewestUpdate() {
        let userDefaults = makeUserDefaults()
        let store = TranscriptGameLedgerStore(userDefaults: userDefaults)
        let older = makeLobbyState(gameId: "game-1", rev: 2, roster: ["host", "guest-a"])
        let newer = makeLobbyState(gameId: "game-2", rev: 5, roster: ["host", "guest-b"])

        store.record(state: older)
        store.record(state: newer)
        store.markActiveGame("game-1")

        let recovered = store.recoveredStates()

        XCTAssertEqual(recovered.map(\.state.gameId), ["game-1", "game-2"])
        XCTAssertTrue(recovered.first?.isLastActive == true)
    }

    func testRecordEqualRevisionKeepsLexicographicallyGreatestHash() {
        let userDefaults = makeUserDefaults()
        let store = TranscriptGameLedgerStore(userDefaults: userDefaults)
        let first = makeLobbyState(gameId: "game-1", rev: 3, roster: ["host"])
        let sibling = CoreGameStateV1(
            gameId: first.gameId,
            rev: first.rev,
            prevHash: first.prevHash,
            stateHash: "",
            roster: ["host", "guest"],
            currentPlayer: "host",
            phase: .lobby,
            seed: nil,
            diceRngState: nil,
            resourcesByPlayer: ["host": .zero, "guest": .zero]
        ).rehashed()

        store.record(state: first)
        store.record(state: sibling)

        XCTAssertEqual(
            store.latestState(for: "game-1")?.stateHash,
            max(first.stateHash, sibling.stateHash)
        )
        XCTAssertEqual(Set(store.lobbyStates(for: "game-1").map(\.stateHash)), [first.stateHash, sibling.stateHash])
    }

    func testReopenRetainsEveryLobbyBranchAsReconciliationEvidence() {
        let userDefaults = makeUserDefaults()
        let store = TranscriptGameLedgerStore(userDefaults: userDefaults)
        let root = makeLobbyState(gameId: "branches", rev: 0, roster: ["host"])
        let alice = makeJoinedLobbyState(parent: root, actor: "alice")
        let ben = makeJoinedLobbyState(parent: root, actor: "ben")

        store.record(state: root)
        store.record(state: alice)
        store.record(state: ben)

        let reopened = TranscriptGameLedgerStore(userDefaults: userDefaults)
        XCTAssertEqual(
            Set(reopened.lobbyStates(for: root.gameId).map(\.stateHash)),
            [root.stateHash, alice.stateHash, ben.stateHash]
        )
    }

    func testStartedStateClearsEvidenceAndLateLobbyStateCannotRestoreIt() {
        let userDefaults = makeUserDefaults()
        let store = TranscriptGameLedgerStore(userDefaults: userDefaults)
        let root = makeLobbyState(gameId: "closed-lobby", rev: 0, roster: ["host"])
        let alice = makeJoinedLobbyState(parent: root, actor: "alice")
        let lobby = makeJoinedLobbyState(parent: alice, actor: "ben")
        store.record(state: root)
        store.record(state: alice)
        store.record(state: lobby)
        let started = CoreGameStateV1(
            gameId: lobby.gameId,
            rev: lobby.rev + 1,
            prevHash: lobby.stateHash,
            stateHash: "",
            roster: lobby.roster,
            currentPlayer: "host",
            phase: .setup,
            seed: 1,
            diceRngState: 2,
            resourcesByPlayer: lobby.resourcesByPlayer,
            setupState: initializeSetupState(roster: lobby.roster)
        ).rehashed()

        store.record(state: started)
        let lateHigherRevisionLobby = makeLobbyState(
            gameId: lobby.gameId,
            rev: started.rev + 100,
            roster: ["host", "late-a", "late-b", "late-c"]
        )
        store.record(
            state: lateHigherRevisionLobby
        )

        XCTAssertTrue(store.lobbyStates(for: lobby.gameId).isEmpty)
        XCTAssertEqual(store.latestState(for: lobby.gameId), started)
    }

    func testRecordPersistsCanonicalAcceptBranchOverLaterLosingDescendant() throws {
        let userDefaults = makeUserDefaults()
        let store = TranscriptGameLedgerStore(userDefaults: userDefaults)
        let branches = try makeCompetingTradeAcceptBranches()

        store.record(state: branches.loser)
        store.record(state: branches.losingDescendant)
        store.record(state: branches.winner)
        XCTAssertEqual(store.latestState(for: branches.winner.gameId), branches.winner)
        XCTAssertEqual(
            store.bootstrapSnapshot()
                .convergenceContextsByGameId[branches.winner.gameId]?
                .tradeAcceptanceClaims.count,
            2
        )

        let restartedStore = TranscriptGameLedgerStore(userDefaults: userDefaults)
        restartedStore.record(
            state: branches.losingDescendant
        )
        XCTAssertEqual(restartedStore.latestState(for: branches.winner.gameId), branches.winner)
    }

    func testArchiveRemovesStateAndClearsLastActiveGame() {
        let userDefaults = makeUserDefaults()
        let store = TranscriptGameLedgerStore(userDefaults: userDefaults)
        let state = makeLobbyState(gameId: "game-archive", rev: 1, roster: ["host"])
        store.record(state: state)
        store.markActiveGame(state.gameId)

        store.archive(gameId: state.gameId)

        XCTAssertNil(store.latestState(for: state.gameId))
        XCTAssertNil(store.lastActiveGameId())
    }

    func testBootstrapRemovesCorruptEntryAndRepairsIndex() {
        let userDefaults = makeUserDefaults()
        userDefaults.set(["corrupt"], forKey: "uls.gameLedger.index")
        userDefaults.set(Data("not-json".utf8), forKey: "uls.gameLedger.corrupt")
        let store = TranscriptGameLedgerStore(userDefaults: userDefaults)

        let snapshot = store.bootstrapSnapshot()

        XCTAssertTrue(snapshot.latestKnownStatesByGameId.isEmpty)
        XCTAssertEqual(userDefaults.stringArray(forKey: "uls.gameLedger.index"), [])
        XCTAssertNil(userDefaults.data(forKey: "uls.gameLedger.corrupt"))
    }

    func testBootstrapDiscardsPreviousBetaAndUnversionedRecordsWithoutLosingNewGames() throws {
        let defaults = makeUserDefaults()
        let store = TranscriptGameLedgerStore(userDefaults: defaults)
        let current = makeLobbyState(gameId: "current", rev: 1, roster: ["host"])
        store.record(state: current)
        let ids = ["old", "missing", "future"]
        for (index, id) in ids.enumerated() {
            let state = makeLobbyState(gameId: id, rev: 1, roster: ["host"])
            let entry = TranscriptGameLedgerEntry(gameId: id, latestStateData: try JSONEncoder().encode(state))
            var fields = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(entry)) as? [String: Any])
            fields["schemaVersion"] = [5, nil, 7][index] as Int?
            defaults.set(try JSONSerialization.data(withJSONObject: fields), forKey: "uls.gameLedger.\(id)")
        }
        defaults.set(ids + [current.gameId], forKey: "uls.gameLedger.index")
        store.markActiveGame("old")
        let snapshot = store.bootstrapSnapshot()
        XCTAssertEqual(snapshot.latestKnownStatesByGameId, [current.gameId: current])
        XCTAssertNil(store.lastActiveGameId())
        XCTAssertEqual(store.recoveredStates().map(\.state), [current])
        for id in ids { XCTAssertNil(defaults.data(forKey: "uls.gameLedger.\(id)")) }
    }

    func testRecordRejectsInvalidCanonicalSnapshot() throws {
        let userDefaults = makeUserDefaults()
        let store = TranscriptGameLedgerStore(userDefaults: userDefaults)
        let state = makeLobbyState(gameId: "invalid", rev: 1, roster: ["host"])
        let invalid = CoreGameStateV1(
            gameId: state.gameId,
            rev: state.rev,
            prevHash: state.prevHash,
            stateHash: "tampered",
            roster: state.roster,
            currentPlayer: state.currentPlayer,
            phase: state.phase,
            seed: state.seed,
            diceRngState: state.diceRngState,
            resourcesByPlayer: state.resourcesByPlayer
        )

        store.record(state: invalid)

        XCTAssertNil(store.latestState(for: invalid.gameId))
        XCTAssertTrue(store.recoveredStates().isEmpty)
    }

    func testFinishedGameRetentionKeepsOnlyEightMostRecentResults() throws {
        let userDefaults = makeUserDefaults()
        let store = TranscriptGameLedgerStore(userDefaults: userDefaults)

        for index in 0..<10 {
            let active = makeTurnState(gameId: "finished-\(index)", rev: index + 1)
            let finished = try apply(
                intent: GameLifecycleIntentV1.endGame(anchoredTo: active),
                to: active,
                actor: "host"
            )
            store.record(state: finished)
        }

        let recovered = store.recoveredStates()

        XCTAssertEqual(recovered.count, 8)
        XCTAssertTrue(recovered.allSatisfy(\.isFinished))
        XCTAssertNil(store.latestState(for: "finished-0"))
        XCTAssertNil(store.latestState(for: "finished-1"))
    }

    func testFinishedPruningDoesNotRemoveActiveGames() throws {
        let userDefaults = makeUserDefaults()
        let store = TranscriptGameLedgerStore(userDefaults: userDefaults)
        let active = makeTurnState(gameId: "active-forever", rev: 1)
        store.record(state: active)

        for index in 0..<10 {
            let turn = makeTurnState(gameId: "ended-\(index)", rev: index + 1)
            let finished = try apply(
                intent: .endGame(anchoredTo: turn),
                to: turn,
                actor: "host"
            )
            store.record(state: finished)
        }

        XCTAssertEqual(store.latestState(for: active.gameId), active)
        XCTAssertEqual(store.recoveredStates().filter { !$0.isFinished }.count, 1)
        XCTAssertEqual(store.recoveredStates().filter(\.isFinished).count, 8)
    }

    private func makeUserDefaults() -> UserDefaults {
        let suiteName = "TranscriptGameLedgerTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }

    private func makeLobbyState(
        gameId: String,
        rev: Int,
        roster: [String]
    ) -> CoreGameStateV1 {
        CoreGameStateV1(
            gameId: gameId,
            rev: rev,
            prevHash: rev == 0 ? nil : "hash-\(rev - 1)",
            stateHash: "",
            roster: roster,
            currentPlayer: roster.first ?? "host",
            phase: .lobby,
            seed: nil,
            diceRngState: nil,
            resourcesByPlayer: Dictionary(uniqueKeysWithValues: roster.map { ($0, .zero) }),
            boardRules: nil,
            board: nil
        ).rehashed()
    }

    private func makeJoinedLobbyState(
        parent: CoreGameStateV1,
        actor: String
    ) -> CoreGameStateV1 {
        let roster = parent.roster + [actor]
        return CoreGameStateV1(
            gameId: parent.gameId,
            rev: parent.rev + 1,
            prevHash: parent.stateHash,
            stateHash: "",
            roster: roster,
            currentPlayer: parent.currentPlayer,
            phase: .lobby,
            seed: nil,
            diceRngState: nil,
            resourcesByPlayer: Dictionary(uniqueKeysWithValues: roster.map { ($0, .zero) })
        ).rehashed()
    }

    private func makeTurnState(gameId: String, rev: Int) -> CoreGameStateV1 {
        CoreGameStateV1(
            gameId: gameId,
            rev: rev,
            prevHash: "hash-\(rev - 1)",
            stateHash: "",
            roster: ["host", "guest-a", "guest-b"],
            currentPlayer: "host",
            phase: .turn,
            seed: 1,
            diceRngState: 2,
            resourcesByPlayer: [
                "host": .zero,
                "guest-a": .zero,
                "guest-b": .zero,
            ],
            turnState: TurnStateV1(
                step: .afterRoll,
                lastRoll: DiceRollV1(d1: 3, d2: 4)
            )
        ).rehashed()
    }
}
