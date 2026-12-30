import XCTest
@testable import ULS_CoreGame

final class Edition5896Tests: XCTestCase {
    private let topology = StandardBoardTopologyV1.standard()

    private func state(_ resource: ResourceV1 = .ore, house: Bool = true, knight: Bool = false,
                       bank: ResourceHandV1 = .standardBank, victim: Bool = false,
                       resigned: [String] = [], revision: Int = 12, cityOnly: Bool = false) -> CoreGameStateV1 {
        let nodes = topology.tiles[0].nodes
        var settlements = [nodes[0]: "A", nodes[2]: "B"]
        if cityOnly { settlements[nodes[0]] = nil }
        if victim { settlements[topology.tiles[18].nodes[0]] = "B" }
        let board = BoardSetupV1(
            resourcesByTile: [.desert] + Array(repeating: .wood, count: 17) + [resource],
            numbersByTile: [nil] + Array(repeating: 6, count: 18),
            portsByIndex: topology.ports.map(\.kind), robberTile: 1, generator: .randomV1, boardHash: ""
        ).rehashed()
        return CoreGameStateV1(
            gameId: "edition", rev: revision, prevHash: "previous", stateHash: "",
            roster: ["A", "B", "C"], currentPlayer: "A", phase: .turn,
            seed: 7, diceRngState: 8, robberRngState: 9,
            resourcesByPlayer: ["A": .zero, "B": .zero, "C": .zero], bankResources: bank,
            devCardsByPlayer: ["A": DevCardInventoryV1(knight: 1)],
            resignedPlayers: resigned, settlementsByNode: settlements, citiesByNode: [nodes[4]: "A"],
            boardRules: BoardRulesV1(edition: house ? .edition5896 : nil), board: board,
            turnState: TurnStateV1(step: knight ? .needsRoll : .needsRobberMove,
                                   lastRoll: knight ? nil : DiceRollV1(d1: 4, d2: 3))
        ).rehashed()
    }

    func testSevenPaysOncePerOwnerForEveryResourceAndRejectsOmission() throws {
        for resource in [ResourceV1.wood, .brick, .sheep, .wheat, .ore] {
            let start = state(resource)
            let next = try apply(intent: .moveRobber(tileID: 18), to: start, actor: "A")
            try validateTransition(from: start, to: next, actor: "A")
            XCTAssertEqual(next.resourcesByPlayer["A"], ResourceHandV1.zero.addingOne(for: resource))
            XCTAssertEqual(next.resourcesByPlayer["B"], next.resourcesByPlayer["A"])
            XCTAssertEqual(next.resourcesByPlayer["C"], .zero)
            XCTAssertEqual(next.bankResources, start.bankResources.subtracting(2, for: resource))
            XCTAssertEqual(try apply(intent: .moveRobber(tileID: 18), to: start, actor: "A"), next)
            XCTAssertThrowsError(try apply(intent: .moveRobber(tileID: 18), to: next, actor: "A"))
            var json = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(next)) as? [String: Any])
            json["bankResources"] = try JSONSerialization.jsonObject(with: JSONEncoder().encode(start.bankResources))
            let forged = try JSONDecoder().decode(CoreGameStateV1.self, from: JSONSerialization.data(withJSONObject: json)).rehashed()
            XCTAssertThrowsError(try validateTransition(from: start, to: forged, actor: "A"))
        }
    }

    func testIncomingSnapshotCannotSwitchKnownEditionAcrossRevisionGap() throws {
        let house = state()
        let standard = state(house: false, revision: 4)
        let received = try apply(intent: .moveRobber(tileID: 18), to: house, actor: "A")
        try validateCanonicalSnapshot(received, knownState: state(revision: 4))
        XCTAssertThrowsError(try validateCanonicalSnapshot(received, knownState: standard)) {
            XCTAssertEqual($0 as? CoreGameError, .boardRulesChanged)
        }
        XCTAssertThrowsError(try validateCanonicalSnapshot(standard, knownState: received))
    }

    func testNoBonusOnDesertStandardOrShortage() throws {
        for (start, tile) in [(state(), 0), (state(house: false), 18), (state(bank: .init(ore: 1)), 18)] {
            let next = try apply(intent: .moveRobber(tileID: tile), to: start, actor: "A")
            try validateTransition(from: start, to: next, actor: "A")
            XCTAssertEqual(next.resourcesByPlayer, start.resourcesByPlayer)
            XCTAssertEqual(next.bankResources, start.bankResources)
        }
        XCTAssertEqual(state(cityOnly: true).desertBonus(landingOn: 18)?.recipients, ["A", "B"])
        XCTAssertEqual(state(resigned: ["B"]).desertBonus(landingOn: 18)?.recipients, ["A"])
    }

    func testBonusMakesEmptyHandStealableOnKnightAndSeven() throws {
        for knight in [true, false] {
            let start = state(knight: knight, victim: true)
            XCTAssertEqual(start.legalKnightVictims(for: 18, actor: "A"), ["B"])
            let intent: TurnIntentV1 = knight ? .playKnight(tileID: 18, victimPlayer: "B") : .moveRobber(tileID: 18)
            var next = try apply(intent: intent, to: start, actor: "A")
            try validateTransition(from: start, to: next, actor: "A")
            if !knight {
                XCTAssertEqual(next.turnState?.eligibleStealVictims, ["B"])
                let stolen = try apply(intent: .selectStealVictim(victimPlayer: "B"), to: next, actor: "A")
                try validateTransition(from: next, to: stolen, actor: "A")
                next = stolen
            }
            XCTAssertEqual(next.resourcesByPlayer["A"], ResourceHandV1(ore: 2))
            XCTAssertEqual(next.resourcesByPlayer["B"], .zero)
            XCTAssertEqual(next.bankResources.ore, 17)
        }
    }
}
