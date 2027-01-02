import XCTest

final class MessagesExtensionDesignSliceUITests: XCTestCase {
    private var messages: XCUIApplication!
    private var expectedTurnActionWellFrame: CGRect?

    override func setUpWithError() throws {
        continueAfterFailure = false
        messages = XCUIApplication(bundleIdentifier: "com.apple.MobileSMS")
        expectedTurnActionWellFrame = nil
    }

    private func checkDeckHint(_ expected: String) {
        let status = messages.descendants(matching: .any)["uls.turn.status"].firstMatch
        XCTAssertTrue(status.label.contains(expected), status.label)
    }

    func testDevPurchasePromptAndEndTurn() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "End turn action")
        hideUXLabChromeWithoutChangingFixture()
        let end = messages.buttons["uls.turnObject.endTurn"].firstMatch
        let deck = messages.buttons["uls.tabletop.devDeck"].firstMatch
        let status = messages.descendants(matching: .any)["uls.turn.status"].firstMatch
        XCTAssertTrue(waitForHittable(end, timeout: 5))
        XCTAssertEqual(end.label, "End Turn")
        let initialStatus = status.label
        let before = gameplayActionEvidenceValue()
        let initialRevision = try XCTUnwrap(evidenceField("rev", in: before).flatMap(Int.init))
        deck.tap()
        XCTAssertEqual(status.label, "Tap again to buy")
        attachScreenshot(named: "One more tap buys a Dev Card")
        let restored = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label == %@", initialStatus), object: status)
        wait(for: [restored], timeout: 5)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        deck.doubleTap()
        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("status=Published dev-card purchase"), after)
        XCTAssertEqual(evidenceField("rev", in: after), String(initialRevision + 1))
        attachGameplayActionEvidence(name: "Dev purchase after timeout", before: before, after: after)
    }

    func testDevInspectionBoundaries() {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Draw missing sheep")
        hideUXLabChromeWithoutChangingFixture()
        let deck = messages.buttons["uls.tabletop.devDeck"].firstMatch
        let stack = messages.buttons["uls.physicalProps.ownedDevCards"].firstMatch
        let back = messages.buttons["uls.devCards.back"].firstMatch
        func advance() {
            restoreUXLabChrome()
            let next = messages.buttons["uls.uxLab.nextCardScenario"].firstMatch
            XCTAssertTrue(waitForHittable(next, timeout: 6))
            next.tap()
            XCTAssertTrue(next.waitForNonExistence(timeout: 4))
        }
        for reason in ["Need 1 Sheep", "No Dev Cards left"] {
            XCTAssertTrue(waitForHittable(deck, timeout: 6))
            let before = gameplayActionEvidenceValue()
            deck.doubleTap()
            checkDeckHint(reason)
            attachScreenshot(named: reason)
            XCTAssertEqual(gameplayActionEvidenceValue(), before)
            advance()
        }
        for (index, reason) in ["Dev Card already played", "Wait for your turn",
                                "Finish required action", "Finish required action"].enumerated() {
            XCTAssertTrue(waitForHittable(stack, timeout: 6))
            let before = gameplayActionEvidenceValue()
            let board = turnElement(identifier: "uls.tabletop.board", labels: [])
            let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
            let frame = board.frame
            let mount = boardMountIdentity(of: host)
            let summary = stack.value as? String ?? ""
            XCTAssertTrue(summary.contains(reason), summary)
            XCTAssertFalse(summary.contains(" ready"), summary)
            stack.tap()
            XCTAssertTrue(waitForHittable(back, timeout: 5))
            checkDeckHint(reason)
            let knight = turnElement(identifier: "uls.physicalProps.devCard.knight", labels: [])
            XCTAssertTrue((knight.value as? String ?? "").contains("held"))
            XCTAssertFalse(messages.buttons["uls.physicalProps.devCard.knight"].firstMatch.exists)
            let footer = turnElement(identifier: "uls.physicalProps.devChooser", labels: [])
            XCTAssertGreaterThanOrEqual(footer.frame.minY, frame.maxY - 1)
            XCTAssertGreaterThanOrEqual(back.frame.height, 44)
            attachScreenshot(named: "Inspection \(index) " + reason)
            back.tap()
            XCTAssertTrue(back.waitForNonExistence(timeout: 4))
            XCTAssertTrue(stack.isHittable)
            assertFrame(of: board, matches: frame, message: "Keep the same table")
            XCTAssertEqual(boardMountIdentity(of: host), mount)
            XCTAssertEqual(gameplayActionEvidenceValue(), before)
            advance()
        }
        let dev = messages.buttons["uls.startTurn.devCards"].firstMatch
        XCTAssertTrue(waitForHittable(dev, timeout: 6))
        let before = gameplayActionEvidenceValue()
        XCTAssertTrue(messages.buttons["uls.startTurn.roll"].firstMatch.exists)
        attachScreenshot(named: "Pre-roll choice")
        dev.tap()
        XCTAssertTrue(waitForHittable(messages.buttons["uls.physicalProps.devCard.knight"].firstMatch, timeout: 5))
        XCTAssertFalse(messages.buttons["uls.physicalProps.devCard.victoryPoint"].firstMatch.exists)
        attachScreenshot(named: "Pre-roll playable")
        dev.tap()
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testDevInspectionPlay() {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Two different new Dev Cards")
        hideUXLabChromeWithoutChangingFixture()
        let before = gameplayActionEvidenceValue()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let frame = board.frame
        let stack = messages.buttons["uls.physicalProps.ownedDevCards"].firstMatch
        XCTAssertTrue(waitForHittable(stack, timeout: 5))
        XCTAssertTrue((stack.value as? String ?? "").contains("1 ready · 1 new"))
        stack.tap()
        let back = messages.buttons["uls.devCards.back"].firstMatch
        XCTAssertTrue(waitForHittable(back, timeout: 5))
        for kind in ["knight", "monopoly", "yearOfPlenty", "roadBuilding"] {
            let tile = messages.buttons["uls.physicalProps.devCard." + kind].firstMatch
            XCTAssertTrue(tile.isHittable, kind)
            if kind == "knight" || kind == "monopoly" { XCTAssertEqual(tile.value as? String, "1 ready · 1 new") }
        }
        XCTAssertTrue(messages.buttons["uls.turnObject.endTurn"].firstMatch.isHittable)
        let vp = turnElement(identifier: "uls.physicalProps.devCard.victoryPoint", labels: [])
        XCTAssertEqual(vp.label, "2 hidden VP")
        XCTAssertFalse(messages.buttons["uls.physicalProps.devCard.victoryPoint"].firstMatch.exists)
        let footer = turnElement(identifier: "uls.physicalProps.devChooser", labels: [])
        XCTAssertGreaterThanOrEqual(footer.frame.minY, frame.maxY - 1)
        attachScreenshot(named: "Mixed ready")
        back.tap()
        XCTAssertTrue(back.waitForNonExistence(timeout: 4))
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        openPlayableDevCard(identifier: "uls.physicalProps.devCard.monopoly")
        selectDevResource(prefix: "Wood,")
        confirmDevResourceSelection()
        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("rev=12"), after)
        XCTAssertTrue(after.contains("status=Published monopoly play"), after)
        attachGameplayActionEvidence(name: "Play old Monopoly", before: before, after: after)
        XCTAssertTrue(waitForHittable(stack, timeout: 6))
        stack.tap()
        XCTAssertTrue(waitForHittable(back, timeout: 4))
        checkDeckHint("Dev Card already played")
        XCTAssertFalse(messages.buttons["uls.physicalProps.devCard.knight"].firstMatch.exists)
        back.tap()
        XCTAssertEqual(gameplayActionEvidenceValue(), after)
    }

    func testStandingsIdentityAndScoreFit() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Standings stress")
        hideUXLabChromeWithoutChangingFixture()
        let settings = messages.buttons["uls.tabletop.settings"].firstMatch
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        XCTAssertEqual(settings.label, "Settings")
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let frame = board.frame
        let mount = boardMountIdentity(of: host)
        let before = gameplayActionEvidenceValue()
        var seats: [CGRect] = []
        let players = [("alice", "alexander_17", "2 VP"), ("ben", "alexander_27", "2 VP"),
                       ("jules", "山田あかり", "0 VP"), ("host", "You", "10 VP, current turn")]
        for (id, name, value) in players {
            let seat = turnElement(identifier: "uls.preview.cornerSeat." + id, labels: [])
            XCTAssertTrue(seat.isHittable)
            XCTAssertEqual(seat.label, name)
            XCTAssertEqual(seat.value as? String, value)
            XCTAssertGreaterThanOrEqual(seat.frame.height, 43.99)
            XCTAssertGreaterThanOrEqual(seat.frame.width, 43.99)
            assertElement(seat, isContainedIn: frame, message: "Keep each player within the ocean.")
            XCTAssertFalse(seats.contains { $0.intersects(seat.frame) })
            seats.append(seat.frame)
        }
        attachScreenshot(named: "Standings and matching names")
        for (id, name, value) in players {
            let seat = turnElement(identifier: "uls.preview.cornerSeat." + id, labels: [])
            seat.tap()
            let close = messages.buttons["uls.playerDetails.close"].firstMatch
            XCTAssertTrue(close.waitForExistence(timeout: 5))
            let score = turnElement(identifier: "uls.playerDetails.score", labels: [])
            if id == "host" {
                XCTAssertEqual(score.value as? String, "10 VP, 7 shown, 3 hidden")
            } else {
                XCTAssertTrue(messages.staticTexts[name].firstMatch.exists)
                XCTAssertEqual(score.value as? String, value + ", shown points")
            }
            if id == "alice" {
                let held = turnElement(identifier: "uls.playerDetails.heldCards", labels: [])
                XCTAssertEqual(held.value as? String, "8 resource cards, 1 development card")
                attachScreenshot(named: "Standings public detail")
            }
            close.tap()
            XCTAssertTrue(waitForHittable(seat, timeout: 5))
            assertFrame(of: board, matches: frame, message: "Reading scores must preserve the board.")
            XCTAssertEqual(boardMountIdentity(of: host), mount)
            XCTAssertEqual(gameplayActionEvidenceValue(), before)
        }
    }

    /// The long-name table has four real seats, a playable Knight, no sheep
    /// and enough material for both a road and a city. Use the shipping controls.
    func testMixedPurchaseAvailabilityAndStandings() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Long username table")
        hideUXLabChromeWithoutChangingFixture()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let frame = board.frame
        let mount = boardMountIdentity(of: host)
        let before = gameplayActionEvidenceValue()
        let close = messages.buttons["uls.purchase.close"].firstMatch
        func checkTable() {
            assertFrame(of: board, matches: frame, message: "Inspecting costs or cards must preserve the board.")
            XCTAssertEqual(boardMountIdentity(of: host), mount)
            XCTAssertEqual(gameplayActionEvidenceValue(), before)
        }

        var seats: [CGRect] = []
        for (id, name, points) in [("host", "You", "5 VP, current turn"), ("alice", "LongestRoadEnjoyer", "2 VP"),
                                   ("ben", "DefinitelyNotTheRobber", "2 VP"), ("jules", "brick_bandit", "0 VP")] {
            let seat = turnElement(identifier: "uls.preview.cornerSeat." + id, labels: [])
            XCTAssertTrue(seat.isHittable)
            XCTAssertEqual(seat.label, name)
            XCTAssertEqual(seat.value as? String, points)
            XCTAssertGreaterThanOrEqual(seat.frame.height, 43.99)
            assertElement(seat, isContainedIn: frame, message: "Score tab must stay on the ocean.")
            XCTAssertFalse(seats.contains { $0.intersects(seat.frame) })
            seats.append(seat.frame)
        }
        let status = turnElement(identifier: "uls.turn.status", labels: [])
        XCTAssertTrue(status.label.contains("3 + 5 = 8"), status.label)
        let info = messages.buttons["uls.setupHelp.info"].firstMatch
        let end = messages.buttons["uls.turnObject.endTurn"].firstMatch
        XCTAssertTrue(info.isHittable && end.isHittable)
        let originalEndFrame = end.frame
        XCTAssertFalse(info.frame.intersects(end.frame))
        attachScreenshot(named: "01 Long names and scores")
        info.tap()
        let dismissHelp = messages.buttons["uls.setupHelp.close"].firstMatch
        XCTAssertTrue(waitForHittable(dismissHelp, timeout: 5))
        dismissHelp.tap()
        XCTAssertTrue(dismissHelp.waitForNonExistence(timeout: 5))
        checkTable()
        let costs = messages.buttons["uls.buildCosts.open"].firstMatch
        XCTAssertTrue(waitForHittable(costs, timeout: 4))
        costs.tap()
        let reference = messages.scrollViews["uls.buildCosts.scroll"].firstMatch
        XCTAssertTrue(reference.waitForExistence(timeout: 5))
        attachScreenshot(named: "02 Planning costs")
        for label in ["Road", "Settlement", "City", "Dev Card", "0 VP", "1 VP", "2 VP total"] {
            XCTAssertTrue(reference.staticTexts[label].firstMatch.exists, label)
        }
        XCTAssertEqual(reference.staticTexts["Settlement"].firstMatch.value as? String, "Need 1 Sheep")
        XCTAssertEqual(reference.staticTexts["Dev Card"].firstMatch.value as? String, "Need 1 Sheep")
        // Keyed lookup also matches accessibility values. Only a separate printed label is redundant.
        XCTAssertEqual(reference.staticTexts.matching(NSPredicate(format: "label == %@", "Need 1 Sheep")).count, 0)
        let last = reference.staticTexts["Dev Card"].firstMatch
        if !last.isHittable || last.frame.maxY > reference.frame.maxY {
            reference.swipeUp()
            attachScreenshot(named: "02b Scrolled costs")
        }
        XCTAssertTrue(waitForHittable(last, timeout: 4))
        close.tap()
        XCTAssertTrue(close.waitForNonExistence(timeout: 4))
        checkTable()

        let build = messages.buttons["uls.turnObject.build"].firstMatch
        XCTAssertTrue(waitForHittable(build, timeout: 4))
        build.tap()
        let road = messages.buttons["uls.preview.build.choice.buildRoad"].firstMatch
        let city = messages.buttons["uls.preview.build.choice.buildCity"].firstMatch
        XCTAssertTrue(waitForHittable(road, timeout: 4))
        XCTAssertTrue(city.isHittable)
        XCTAssertFalse(messages.buttons["uls.preview.build.choice.buildSettlement"].firstMatch.exists)
        XCTAssertEqual(road.value as? String, "12 left, 1 Wood, 1 Brick")
        XCTAssertEqual(city.value as? String, "3 left, 2 Wheat, 3 Ore")
        let blocked = turnElement(identifier: "uls.build.stock.buildSettlement", labels: [])
        XCTAssertEqual(blocked.value as? String, "4 left, Need 1 Sheep")
        attachScreenshot(named: "03 Only Road and City")
        messages.buttons["uls.preview.build.cancel"].firstMatch.tap()
        XCTAssertTrue(road.waitForNonExistence(timeout: 4))
        checkTable()

        let deck = messages.buttons["uls.tabletop.devDeck"].firstMatch
        XCTAssertTrue(waitForHittable(deck, timeout: 5))
        deck.tap()
        checkDeckHint("Need 1 Sheep")
        assertFrame(of: end, matches: originalEndFrame, message: "Purchase inspection must preserve End turn.")
        attachScreenshot(named: "04 Unavailable purchase")
        deck.doubleTap()
        checkDeckHint("Need 1 Sheep")
        checkTable()

        let owned = messages.buttons["uls.physicalProps.ownedDevCards"].firstMatch
        XCTAssertTrue(waitForHittable(owned, timeout: 5))
        owned.tap()
        let knight = turnElement(identifier: "uls.physicalProps.devCard.knight", labels: [])
        let vp = turnElement(identifier: "uls.physicalProps.devCard.victoryPoint", labels: [])
        assertFrame(of: end, matches: originalEndFrame, message: "Owned cards must preserve End turn.")
        attachScreenshot(named: "05 Owned cards after blocked purchase")
        XCTAssertTrue(knight.isHittable)
        XCTAssertEqual(knight.value as? String, "1 ready")
        XCTAssertEqual(vp.label, "2 hidden VP")
        XCTAssertEqual(vp.value as? String ?? "", "")
        checkTable()
    }

    func testConstructionLimitReference() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Construction limits")
        hideUXLabChromeWithoutChangingFixture()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let frame = board.frame
        let mount = boardMountIdentity(of: host)
        let before = gameplayActionEvidenceValue()
        let costs = messages.buttons["uls.buildCosts.open"].firstMatch
        XCTAssertTrue(waitForHittable(costs, timeout: 4))
        costs.tap()
        let reference = messages.scrollViews["uls.buildCosts.scroll"].firstMatch
        XCTAssertTrue(reference.waitForExistence(timeout: 5))
        attachScreenshot(named: "Construction limits")
        for (name, reason) in [("Settlement", "No legal placement"), ("City", "No cities left")] {
            let row = reference.staticTexts[name].firstMatch
            XCTAssertTrue(row.isHittable)
            XCTAssertEqual(row.value as? String, reason)
        }
        messages.buttons["uls.purchase.close"].firstMatch.tap()
        XCTAssertTrue(reference.waitForNonExistence(timeout: 5))
        XCTAssertTrue(costs.isHittable)
        assertFrame(of: board, matches: frame, message: "Inspection keeps the same board.")
        XCTAssertEqual(boardMountIdentity(of: host), mount)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testPreRollRulesReturn() throws { verifyRulesReturn("Turn needs roll") }
    func testApprovedTableNudgeDraft() throws {
        let draft = "🎲 Maya, it’s your turn to roll!"
        let field = messages.textFields["messageBodyField"].firstMatch
        func clearFixtureDraft() throws {
            guard (field.value as? String) == draft else {
                throw NSError(domain: "Unexpected composer text", code: 1)
            }
            field.tap()
            let delete = messages.keys["delete"].firstMatch
            XCTAssertTrue(delete.waitForExistence(timeout: 5))
            field.coordinate(withNormalizedOffset: CGVector(dx: 0.96, dy: 0.5)).tap()
            delete.press(forDuration: 5)
            let empty = XCTNSPredicateExpectation(
                predicate: NSPredicate(format: "value == nil OR value == '' OR value == 'iMessage'"), object: field)
            wait(for: [empty], timeout: 5)
        }
        messages.launch()
        handleFirstRunPrompts()
        openExistingConversation()
        if field.exists, (field.value as? String) == draft { try clearFixtureDraft() }
        openMessagesAppDrawer()
        openUnluckySevensFromDrawer()
        assertLaunchFixtureLoaded(title: "Waiting on another player")
        hideUXLabChromeWithoutChangingFixture()
        let nudge = messages.buttons["uls.turn.nudge"].firstMatch
        let heading = turnElement(identifier: "uls.turn.status", labels: [])
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        XCTAssertTrue(waitForHittable(nudge, timeout: 8))
        assertMinimumTarget(nudge, message: "Nudge must have a full tap target")
        XCTAssertTrue(heading.label.contains("Maya"))
        XCTAssertFalse(heading.frame.intersects(nudge.frame))
        XCTAssertLessThanOrEqual(nudge.frame.maxY, board.frame.minY)
        XCTAssertFalse(messages.buttons["uls.turnObject.endTurn"].firstMatch.exists)
        let before = gameplayActionEvidenceValue()
        attachScreenshot(named: "Waiting with Nudge")
        nudge.tap()
        let composed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", draft), object: field)
        wait(for: [composed], timeout: 10)
        attachScreenshot(named: "Editable group reminder")
        try clearFixtureDraft()
        attachScreenshot(named: "Cancelled group reminder")
        openMessagesAppDrawer()
        openUnluckySevensFromDrawer()
        XCTAssertTrue(nudge.waitForExistence(timeout: 10))
        XCTAssertFalse(nudge.isEnabled)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        attachScreenshot(named: "Cooldown after cancellation")
    }

    func testWaitingRulesReturn() throws { verifyRulesReturn("Waiting on another player") }
    func testTerminalRulesReturn() throws { verifyRulesReturn("Game over") }

    private func verifyRulesReturn(_ fixture: String) {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: fixture)
        hideUXLabChromeWithoutChangingFixture()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let frame = board.frame
        let mount = boardMountIdentity(of: host)
        let before = gameplayActionEvidenceValue()
        let settings = messages.buttons[fixture == "Game over" ? "uls.endScreen.settings" : "Settings"].firstMatch
        let inspect = messages.buttons["uls.preRoll.map.inspect"].firstMatch
        let resume = messages.buttons["uls.preRoll.map.return"].firstMatch
        if fixture == "Turn needs roll" {
            XCTAssertTrue(waitForHittable(inspect, timeout: 5))
            XCTAssertFalse(settings.isHittable)
            messages.buttons["uls.startTurn.devCards"].firstMatch.tap()
            XCTAssertTrue(messages.descendants(matching: .any)["uls.startTurn.devChooser"].firstMatch.waitForExistence(timeout: 5))
            inspect.tap()
            XCTAssertTrue(waitForHittable(resume, timeout: 5))
            XCTAssertFalse(messages.buttons["uls.startTurn.roll"].exists)
            XCTAssertEqual(gameplayActionEvidenceValue(), before)
        }
        XCTAssertTrue(waitForHittable(settings, timeout: 5))
        settings.tap()
        let panel = messages.descendants(matching: .any)["uls.settings.surface"].firstMatch
        XCTAssertTrue(panel.waitForExistence(timeout: 5))
        let rules = messages.buttons["uls.settings.showRules"].firstMatch
        for _ in 0..<4 where !rules.isHittable { panel.scrollViews.firstMatch.swipeUp() }
        XCTAssertTrue(rules.isHittable)
        XCTAssertEqual(messages.buttons["uls.settings.gameInformation"].exists, fixture == "Waiting on another player")
        rules.tap()
        let back = messages.buttons["Back to Settings"].firstMatch
        XCTAssertTrue(waitForHittable(back, timeout: 5))
        XCTAssertTrue(messages.buttons["uls.rules.topic.Setup"].firstMatch.exists)
        back.tap()
        XCTAssertTrue(waitForHittable(rules, timeout: 5))
        messages.buttons["Done"].firstMatch.tap()
        XCTAssertTrue(panel.waitForNonExistence(timeout: 5))
        XCTAssertTrue(waitForHittable(settings, timeout: 5))
        assertFrame(of: board, matches: frame, message: "Rules must leave board geometry intact.")
        XCTAssertEqual(boardMountIdentity(of: host), mount)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        attachScreenshot(named: "Rules returned to " + fixture)
        if fixture == "Turn needs roll" {
            XCTAssertTrue(resume.isHittable)
            resume.tap()
            XCTAssertTrue(waitForHittable(inspect, timeout: 5))
            XCTAssertTrue(messages.descendants(matching: .any)["uls.startTurn.devChooser"].firstMatch.waitForExistence(timeout: 5))
            XCTAssertTrue(messages.buttons["uls.startTurn.roll"].firstMatch.exists)
            XCTAssertTrue(messages.buttons["uls.startTurn.devCards"].firstMatch.exists)
            attachScreenshot(named: "Back to the open Dev chooser")
            XCTAssertEqual(boardMountIdentity(of: host), mount)
            XCTAssertEqual(gameplayActionEvidenceValue(), before)
        }
    }

    func testBuildCostsAwardsReference() throws {
        openCanonicalPostRollActionFixture()
        checkBuildCostsAwards(capture: true, captureCosts: true)
    }

    func testBuildCostsAwardsReferenceLargeText() throws {
        openCanonicalPostRollActionFixture()
        checkBuildCostsAwards(capture: false)
    }

    func testScoreHelpPreview() throws {
        checkScoreAndAwards(capture: true)
    }

    func testScoreHelpPreviewLargeText() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "End turn action")
        hideUXLabChromeWithoutChangingFixture()
        let end = messages.buttons["uls.turnObject.endTurn"].firstMatch
        XCTAssertTrue(end.waitForExistence(timeout: 5))
        XCTAssertEqual(end.label, "End Turn")
        assertElement(end, isContainedIn: messages.frame, message: "End turn remains on screen")
        verifyPersonalScoreAndAwards(capture: false)
    }

    private func checkScoreAndAwards(capture: Bool) {
        openCanonicalPostRollActionFixture()
        verifyPersonalScoreAndAwards(capture: capture)
    }

    private func verifyPersonalScoreAndAwards(capture: Bool) {
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let frame = board.frame
        let initial = gameplayActionEvidenceValue()
        let done = messages.buttons["uls.setupHelp.close"].firstMatch
        let close = messages.buttons["uls.playerDetails.close"].firstMatch
        let score = messages.descendants(matching: .any)["uls.playerDetails.score"].firstMatch
        func link(_ title: String) -> XCUIElement {
            messages.buttons.matching(NSPredicate(format: "label == %@", "Rules and tips for " + title)).firstMatch
        }

        func checkScoreTip(_ scoreValue: String) {
            let title = "Your score"
            let button = link(title)
            XCTAssertTrue(button.waitForExistence(timeout: 5))
            XCTAssertTrue(waitForHittable(button, timeout: 5))
            XCTAssertGreaterThanOrEqual(button.frame.width, 43.99)
            XCTAssertGreaterThanOrEqual(button.frame.height, 43.99)
            button.tap()
            XCTAssertTrue(waitForHittable(done, timeout: 5))
            let art = turnElement(identifier: "uls.setupHelp.score", labels: [])
            XCTAssertEqual(art.value as? String, scoreValue)
            let caption = messages.staticTexts["uls.setupHelp.takeaway"].firstMatch
            XCTAssertTrue(art.exists && caption.exists)
            XCTAssertLessThan(art.frame.maxY, caption.frame.minY)
            XCTAssertLessThan(caption.frame.maxY, done.frame.minY)
            if capture { attachScreenshot(named: title) }
            done.tap()
            XCTAssertTrue(done.waitForNonExistence(timeout: 4))
            XCTAssertTrue(button.exists)
        }

        for id in ["alice", "host"] {
            let seat = turnElement(identifier: "uls.preview.cornerSeat." + id, labels: [])
            XCTAssertTrue(waitForHittable(seat, timeout: 5))
            seat.tap()
            XCTAssertTrue(waitForHittable(close, timeout: 5))
            XCTAssertFalse(done.exists)
            if id == "host" {
                let value = "5 VP, 3 shown, 2 hidden"
                XCTAssertEqual(score.value as? String, value)
                checkScoreTip(value)
                XCTAssertEqual(score.value as? String, value)
            } else {
                XCTAssertFalse(link("Your score").exists)
                XCTAssertEqual(score.value as? String, "2 VP, shown points")
            }
            close.tap()
            XCTAssertTrue(close.waitForNonExistence(timeout: 5))
        }
        assertFrame(of: board, matches: frame, message: "Reading scores must preserve the board.")
        XCTAssertEqual(gameplayActionEvidenceValue(), initial)
        checkBuildCostsAwards(capture: capture)
    }

    private func checkBuildCostsAwards(capture: Bool, captureCosts: Bool = false) {
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let frame = board.frame
        let initial = gameplayActionEvidenceValue()
        let done = messages.buttons["uls.setupHelp.close"].firstMatch
        let extras = messages.buttons["uls.buildCosts.extras"].firstMatch
        let scroll = messages.scrollViews["uls.buildCosts.scroll"].firstMatch
        let costs = messages.buttons["uls.buildCosts.open"].firstMatch

        XCTAssertTrue(waitForHittable(costs, timeout: 5))
        costs.tap()
        XCTAssertTrue(extras.waitForExistence(timeout: 4))
        XCTAssertEqual(extras.value as? String, "Collapsed")
        if captureCosts { attachScreenshot(named: "Build Costs") }
        if !extras.isHittable || extras.frame.maxY > scroll.frame.maxY {
            scroll.swipeUp(velocity: .slow)
            // A partially visible disclosure can be hittable while the scroll view is still settling.
            var previous = CGRect.null
            let settled = NSPredicate { _, _ in
                let frame = extras.frame
                defer { previous = frame }
                return frame == previous && scroll.frame.insetBy(dx: -1, dy: -1).contains(frame)
            }
            let visible = XCTNSPredicateExpectation(predicate: settled, object: extras)
            XCTAssertEqual(XCTWaiter.wait(for: [visible], timeout: 5), .completed)
        }
        XCTAssertTrue(waitForHittable(extras, timeout: 5))
        extras.tap()
        XCTAssertFalse(done.exists)
        XCTAssertEqual(extras.value as? String, "Expanded")
        let road = scroll.staticTexts["Longest Road"].firstMatch
        let army = scroll.staticTexts["Largest Army"].firstMatch
        XCTAssertTrue(waitForHittable(road, timeout: 5))
        XCTAssertLessThanOrEqual(extras.frame.minY, scroll.frame.minY + 22)
        XCTAssertGreaterThanOrEqual(extras.frame.minY, scroll.frame.minY - 1)
        XCTAssertFalse(scroll.buttons["Rules and tips for Longest Road"].firstMatch.exists)
        XCTAssertTrue(scroll.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Connect 5 roads'")).firstMatch.exists)
        XCTAssertEqual(scroll.staticTexts.matching(NSPredicate(format: "label == '2 VP'")).count, 2)
        XCTAssertLessThan(road.frame.maxY, army.frame.minY)
        let sharedTitle = scroll.staticTexts["Taking either award"].firstMatch
        let armyRule = scroll.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Play 3 Knights'")).firstMatch
        let tie = scroll.staticTexts.matching(NSPredicate(format: "label CONTAINS 'wins ties'")).firstMatch
        XCTAssertTrue(armyRule.exists && sharedTitle.exists && tie.exists)
        XCTAssertLessThan(armyRule.frame.maxY, sharedTitle.frame.minY)
        XCTAssertLessThan(sharedTitle.frame.maxY, tie.frame.minY)
        if capture {
            XCTAssertLessThanOrEqual(tie.frame.maxY + 9, scroll.frame.maxY + 1)
            attachScreenshot(named: "Inline awards")
        }
        extras.tap()
        XCTAssertEqual(extras.value as? String, "Collapsed")
        XCTAssertFalse(road.exists)
        XCTAssertTrue(waitForHittable(extras, timeout: 5))
        extras.tap()
        XCTAssertTrue(waitForHittable(road, timeout: 5))
        let last = messages.descendants(matching: .any)["uls.buildCosts.deck.monopoly"].firstMatch
        for _ in 0..<2 where !last.isHittable { scroll.swipeUp() }
        XCTAssertTrue(waitForHittable(last, timeout: 5))
        for (card, count) in [("knight", "14"), ("victoryPoint", "5"), ("roadBuilding", "2"),
                              ("yearOfPlenty", "2"), ("monopoly", "2")] {
            let row = messages.descendants(matching: .any)["uls.buildCosts.deck." + card].firstMatch
            XCTAssertEqual(row.value as? String, count)
        }
        XCTAssertTrue(scroll.staticTexts["Starting deck"].firstMatch.exists)
        XCTAssertTrue(scroll.staticTexts["25 cards"].firstMatch.exists)
        if capture { attachScreenshot(named: "Starting deck") }
        let rules = scroll.buttons["uls.setupHelp.info"].firstMatch
        if !rules.isHittable, rules.frame.minY < scroll.frame.minY {
            let start = scroll.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.4))
            let end = scroll.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
            start.press(forDuration: 0.15, thenDragTo: end)
        }
        XCTAssertTrue(waitForHittable(rules, timeout: 5))
        if !capture { attachScreenshot(named: "Starting deck help control") }
        rules.tap()
        XCTAssertTrue(waitForHittable(done, timeout: 4))
        if !capture { attachScreenshot(named: "Manual Development Cards") }
        for name in ["Knight", "Monopoly", "Year of Plenty", "Road Building", "Victory Point"] {
            XCTAssertTrue(messages.staticTexts[name].firstMatch.exists, name)
        }
        done.tap()
        XCTAssertTrue(done.waitForNonExistence(timeout: 4))
        XCTAssertEqual(extras.value as? String, "Expanded")
        messages.buttons["uls.purchase.close"].firstMatch.tap()
        XCTAssertTrue(waitForHittable(costs, timeout: 5))
        assertFrame(of: board, matches: frame, message: "Reading tips must preserve the board.")
        XCTAssertEqual(gameplayActionEvidenceValue(), initial)
    }

    func testTradeHelpPreview() throws {
        openCanonicalPostRollActionFixture()
        try verifyTradeHelp()
    }

    private func verifyTradeHelp() throws {
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let frame = board.frame
        let initial = gameplayActionEvidenceValue()
        let trade = turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"])
        let info = messages.buttons["uls.setupHelp.info"].firstMatch
        let done = messages.buttons["uls.setupHelp.close"].firstMatch
        let ports = messages.buttons["uls.setupHelp.ports"].firstMatch

        func openHelp(_ title: String, example: String) {
            XCTAssertTrue(waitForHittable(info, timeout: 5))
            XCTAssertTrue(info.label.contains(title), info.label)
            XCTAssertGreaterThanOrEqual(info.frame.height, 44 - 0.001)
            XCTAssertGreaterThanOrEqual(info.frame.width, 44 - 0.001)
            info.tap()
            XCTAssertTrue(waitForHittable(done, timeout: 5))
            let illustration = turnElement(identifier: "uls.setupHelp." + example, labels: [])
            let caption = messages.staticTexts["uls.setupHelp.takeaway"].firstMatch
            XCTAssertTrue(illustration.exists && caption.exists)
            XCTAssertLessThan(illustration.frame.maxY, caption.frame.minY)
            XCTAssertLessThan(caption.frame.maxY, done.frame.minY)
            attachScreenshot(named: title)
        }

        func closeTrade(_ id: String) {
            messages.buttons["uls.physicalTrade." + id].firstMatch.tap()
            XCTAssertTrue(waitForHittable(trade, timeout: 5))
            assertFrame(of: board, matches: frame, message: "Trade help must preserve the board.")
            XCTAssertEqual(gameplayActionEvidenceValue(), initial)
        }

        trade.tap()
        messages.buttons["Player Trade"].firstMatch.tap()
        let give = messages.buttons["Add Wood to Give"].firstMatch
        let get = messages.buttons["Add Brick to Get"].firstMatch
        give.tap()
        get.tap()
        let giveValue = give.value as? String
        let getValue = get.value as? String
        XCTAssertTrue(giveValue?.contains("1 selected") == true && getValue?.contains("1 selected") == true)
        openHelp("Trading with players", example: "tradePlayers")
        XCTAssertFalse(ports.exists)
        XCTAssertTrue(messages.staticTexts["uls.setupHelp.offerRule"].firstMatch.exists)
        done.tap()
        XCTAssertTrue(done.waitForNonExistence(timeout: 4))
        XCTAssertEqual(give.value as? String, giveValue)
        XCTAssertEqual(get.value as? String, getValue)
        XCTAssertTrue(messages.buttons["Choose Players"].firstMatch.isEnabled)
        closeTrade("close")

        trade.tap()
        messages.buttons["Bank or Port"].firstMatch.tap()
        let confirm = turnElement(identifier: "uls.physicalTrade.confirmMaritime", labels: [])
        let position = turnElement(identifier: "uls.physicalTrade.maritimePosition", labels: [])
        XCTAssertTrue(waitForHittable(confirm, timeout: 5))
        let first = position.label
        messages.buttons["uls.physicalTrade.nextMaritime"].firstMatch.tap()
        let page = position.label
        let quote = confirm.value as? String
        XCTAssertNotEqual(first, page)
        XCTAssertNotNil(quote)
        openHelp("Trading with the Bank", example: "tradeBank")
        let generic = messages.descendants(matching: .any)["uls.setupHelp.portAny"].firstMatch
        let specific = messages.descendants(matching: .any)["uls.setupHelp.portSpecific"].firstMatch
        XCTAssertFalse(generic.exists || specific.exists)
        ports.tap()
        XCTAssertTrue(generic.waitForExistence(timeout: 4) && specific.exists)
        XCTAssertLessThan(generic.frame.maxY, specific.frame.minY)
        XCTAssertLessThan(specific.frame.maxY, done.frame.minY)
        attachScreenshot(named: "Port rates")
        done.tap()
        XCTAssertTrue(done.waitForNonExistence(timeout: 4))
        XCTAssertEqual(position.label, page)
        XCTAssertEqual(confirm.value as? String, quote)
        XCTAssertTrue(confirm.isHittable)
        closeTrade("maritimeClose")
    }

    func testBuildHelpPreview() throws {
        openCanonicalPostRollActionFixture()
        try verifyBuildHelp()
    }

    private func verifyBuildHelp() throws {
        let initial = gameplayActionEvidenceValue()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let info = messages.buttons["uls.setupHelp.info"].firstMatch
        let close = messages.buttons["uls.setupHelp.close"].firstMatch
        let cancel = messages.buttons["uls.preview.build.cancel"].firstMatch
        for (choice, title, target, illustration) in [
            ("buildRoad", "Building roads", "edge", "buildRoad"),
            ("buildSettlement", "Building settlements", "node", "buildSettlement"),
            ("buildCity", "Building cities", "node", "production")
        ] {
            chooseBuildAction(identifier: "uls.physicalProps.build." + choice)
            XCTAssertNotNil(try boardTargetCoordinate(kind: target, timeout: 5))
            XCTAssertTrue(waitForHittable(info, timeout: 5))
            XCTAssertTrue(info.label.contains(title), info.label)
            XCTAssertGreaterThanOrEqual(info.frame.width, 44 - 0.001)
            XCTAssertGreaterThanOrEqual(info.frame.height, 44 - 0.001)
            if choice == "buildRoad" {
                let edge = try XCTUnwrap(boardTargetCoordinate(kind: target, timeout: 5))
                tapBoardTarget(edge)
                let prompt = turnElement(identifier: "uls.turn.status", labels: [])
                XCTAssertEqual(prompt.label, "Tap Again to Build")
                XCTAssertFalse(prompt.frame.intersects(info.frame))
                XCTAssertEqual(prompt.frame.midX, board.frame.midX, accuracy: 12, "Keep the placement heading near the board center.")
                attachScreenshot(named: "Selected road with placement prompt and help")
            }
            let placement = gameplayActionEvidenceValue()
            let frame = board.frame
            info.tap()
            XCTAssertTrue(waitForHittable(close, timeout: 5))
            let diagram = messages.descendants(matching: .any)["uls.setupHelp." + illustration].firstMatch
            let text = messages.staticTexts["uls.setupHelp.takeaway"].firstMatch
            let rule = messages.staticTexts["uls.setupHelp.buildRule"].firstMatch
            XCTAssertTrue(diagram.exists && text.exists)
            XCTAssertLessThan(diagram.frame.maxY, text.frame.minY)
            if choice == "buildRoad" {
                XCTAssertTrue(rule.exists)
                XCTAssertLessThan(text.frame.maxY, rule.frame.minY)
                XCTAssertLessThan(rule.frame.maxY, close.frame.minY)
            } else {
                XCTAssertFalse(rule.exists)
                XCTAssertLessThan(text.frame.maxY, close.frame.minY)
                if choice == "buildSettlement" {
                    XCTAssertEqual(text.label.replacingOccurrences(of: "\n", with: " "),
                                   "You can build a settlement anywhere along your roads as long as all neighboring corners are empty.")
                } else {
                    XCTAssertTrue(diagram.label.contains("two VP"))
                    XCTAssertTrue(text.label.contains("1 VP"))
                }
            }
            attachScreenshot(named: title)
            close.tap()
            XCTAssertTrue(close.waitForNonExistence(timeout: 4))
            XCTAssertTrue(waitForHittable(cancel, timeout: 4))
            XCTAssertNotNil(try boardTargetCoordinate(kind: target, timeout: 5))
            assertFrame(of: board, matches: frame, message: "Help must keep the placement board in place.")
            XCTAssertEqual(gameplayActionEvidenceValue(), placement)
            cancel.tap()
            XCTAssertTrue(waitForHittable(turnElement(identifier: "uls.turnObject.build", labels: ["Build"]), timeout: 5))
            XCTAssertEqual(gameplayActionEvidenceValue(), initial)
        }
    }

    private func acknowledgeFirstTip(_ title: String, disable: Bool = false) {
        let close = messages.buttons["uls.setupHelp.close"].firstMatch
        XCTAssertTrue(waitForHittable(close, timeout: 6), title)
        XCTAssertEqual(close.label, "Got it")
        XCTAssertTrue(messages.staticTexts[title].firstMatch.exists)
        let turnOff = messages.buttons["uls.setupHelp.disable"].firstMatch
        XCTAssertTrue(turnOff.isHittable)
        attachScreenshot(named: "First time " + title)
        (disable ? turnOff : close).tap()
        XCTAssertTrue(close.waitForNonExistence(timeout: 4))
    }

    func testCompactSetupHelp() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Setup placement")
        hideUXLabChromeWithoutChangingFixture()
        acknowledgeFirstTip("Your first settlement", disable: true)
        verifySetupHelpPreview(isRoad: false)
        let first = messages.staticTexts["uls.setup.orderLabel"].firstMatch
        let count = messages.staticTexts["uls.setup.orderCount"].firstMatch
        XCTAssertTrue(first.exists && count.exists)
        XCTAssertEqual(count.label, "1 / 6")
        XCTAssertGreaterThanOrEqual(first.frame.minX, messages.frame.minX + 4)
        XCTAssertLessThanOrEqual(count.frame.maxX, messages.frame.maxX - 4)
        attachScreenshot(named: "Compact setup order")
    }

    func testManualTableHelp() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "End turn action")
        hideUXLabChromeWithoutChangingFixture()
        verifyResourceHelp(isSetup: false)
        try verifyBuildHelp()
        try verifyTradeHelp()
        verifyPersonalScoreAndAwards(capture: true)
    }

    func testManualSetupHelp() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Setup placement")
        hideUXLabChromeWithoutChangingFixture()
        verifySetupHelpPreview(isRoad: false)
        restoreUXLabChrome()
        activateUXLabQuickState(title: "Setup Road", identifier: "uls.uxLab.cleanShot.setupRoadPlacement")
        verifySetupHelpPreview(isRoad: true)
        restoreUXLabChrome()
        activateUXLabQuickState(title: "Second Settlement", identifier: "uls.uxLab.cleanShot.secondSettlement")
        verifyResourceHelp(isSetup: true)
    }

    func testBeginnerChoice() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Lobby ready")
        hideUXLabChromeWithoutChangingFixture()
        let accept = messages.buttons["uls.tipsOptIn.accept"].firstMatch
        let decline = messages.buttons["uls.tipsOptIn.decline"].firstMatch
        XCTAssertTrue(waitForHittable(accept, timeout: 8))
        XCTAssertEqual(accept.label, "Teach me as I play")
        XCTAssertTrue(decline.isHittable)
        XCTAssertEqual(decline.label, "I know how to play")
        let before = gameplayActionEvidenceValue()
        attachScreenshot(named: "Beginner choice")
        accept.tap()
        XCTAssertTrue(accept.waitForNonExistence(timeout: 4))
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testBeginnerOpening() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Setup placement")
        hideUXLabChromeWithoutChangingFixture()
        let costs = messages.buttons["uls.beginner.costs"].firstMatch
        let scoring = messages.buttons["uls.beginner.scoring"].firstMatch
        XCTAssertTrue(waitForHittable(scoring, timeout: 6))
        XCTAssertTrue(messages.staticTexts["Reach 10 Victory Points"].firstMatch.exists)
        XCTAssertTrue(messages.staticTexts["Your first settlement"].firstMatch.exists)
        XCTAssertTrue(messages.buttons["uls.setupHelp.disable"].firstMatch.isHittable)
        XCTAssertTrue(costs.isHittable)
        let before = gameplayActionEvidenceValue()
        attachScreenshot(named: "Goal and first settlement")
        scoring.tap()
        XCTAssertTrue(messages.staticTexts.containing(
            NSPredicate(format: "label CONTAINS %@", "Longest Road and Largest Army")
        ).firstMatch.waitForExistence(timeout: 3))
        scoring.tap()
        XCTAssertTrue(waitForHittable(costs, timeout: 4))
        costs.tap()
        let close = messages.buttons["uls.purchase.close"].firstMatch
        XCTAssertTrue(waitForHittable(close, timeout: 5))
        XCTAssertFalse(messages.buttons["uls.setupHelp.close"].firstMatch.exists)
        attachScreenshot(named: "Build Costs during setup")
        close.tap()
        XCTAssertTrue(close.waitForNonExistence(timeout: 4))
        let info = messages.buttons["uls.setupHelp.info"].firstMatch
        XCTAssertTrue(waitForHittable(info, timeout: 4))
        XCTAssertFalse(costs.waitForExistence(timeout: 2))
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        info.tap()
        XCTAssertTrue(waitForHittable(costs, timeout: 4))
        messages.buttons["uls.setupHelp.close"].firstMatch.tap()
        XCTAssertTrue(costs.waitForNonExistence(timeout: 4))
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testAutomaticSetupTeaching() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Setup placement")
        hideUXLabChromeWithoutChangingFixture()
        acknowledgeFirstTip("Your first settlement")
        restoreUXLabChrome()
        activateUXLabQuickState(title: "Setup Road", identifier: "uls.uxLab.cleanShot.setupRoadPlacement")
        verifySetupHelpPreview(isRoad: true)
        restoreUXLabChrome()
        loadCleanSetupGameplaySlice()
        XCTAssertFalse(messages.buttons["uls.setupHelp.close"].waitForExistence(timeout: 2))
        XCTAssertTrue(messages.buttons["uls.setupHelp.info"].firstMatch.isHittable)
        XCTAssertEqual(messages.buttons["uls.setupHelp.info"].firstMatch.value as? String ?? "", "")
        restoreUXLabChrome()
        activateUXLabQuickState(title: "Second Settlement", identifier: "uls.uxLab.cleanShot.secondSettlement")
        verifyAutomaticBankDiscovery()
    }

    func testAutomaticSevenTeaching() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Nine-card discard")
        hideUXLabChromeWithoutChangingFixture()
        acknowledgeFirstTip("Discarding on a seven")
        restoreUXLabChrome()
        activateUXLabQuickState(title: "Robber Move", identifier: "uls.uxLab.cleanShot.robberMove")
        acknowledgeFirstTip("Moving the robber", disable: true)
        verifySevenHelp("robber", title: "Moving the robber")
    }

    func testSevenHelpPreview() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Nine-card discard")
        hideUXLabChromeWithoutChangingFixture()
        let progress = turnElement(identifier: "uls.discard.progress", labels: [])
        let status = turnElement(identifier: "uls.turn.status", labels: [])
        XCTAssertEqual(status.label, "Discard Cards, Choose exactly 4 cards")
        XCTAssertEqual(progress.value as? String, "0 of 4 selected")
        attachScreenshot(named: "Discard target before selection")
        messages.buttons["uls.discard.hand.wood"].firstMatch.tap()
        XCTAssertEqual(progress.value as? String, "1 of 4 selected")
        verifySevenHelp("discard", title: "Discarding on a seven")
        XCTAssertEqual(progress.value as? String, "1 of 4 selected")
        XCTAssertEqual(status.label, "Discard Cards, Choose exactly 4 cards")

        restoreUXLabChrome()
        activateUXLabQuickState(title: "Robber Move", identifier: "uls.uxLab.cleanShot.robberMove")
        verifySevenHelp("robber", title: "Moving the robber")
        restoreUXLabChrome()
        activateUXLabQuickState(title: "Robber Victim", identifier: "uls.uxLab.cleanShot.robberVictim")
        verifySevenHelp("steal", title: "Stealing a resource")
    }

    private func verifySevenHelp(_ name: String, title: String) {
        let info = messages.buttons["uls.setupHelp.info"].firstMatch
        XCTAssertTrue(info.waitForExistence(timeout: 6))
        XCTAssertTrue(info.label.contains(title))
        XCTAssertTrue(info.isHittable)
        XCTAssertGreaterThanOrEqual(info.frame.width, 44 - 0.001)
        XCTAssertGreaterThanOrEqual(info.frame.height, 44 - 0.001)
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let frame = board.frame
        let before = gameplayActionEvidenceValue()
        if name == "steal" { attachScreenshot(named: "Choose a player") }
        info.tap()
        let close = messages.buttons["uls.setupHelp.close"].firstMatch
        XCTAssertTrue(close.waitForExistence(timeout: 5))
        let example = messages.descendants(matching: .any)["uls.setupHelp.\(name)"].firstMatch
        let caption = messages.staticTexts["uls.setupHelp.takeaway"].firstMatch
        XCTAssertTrue(example.exists)
        XCTAssertLessThan(example.frame.maxY, caption.frame.minY)
        XCTAssertLessThan(caption.frame.maxY, close.frame.minY)
        let advice = messages.staticTexts["uls.setupHelp.resourceNote"].firstMatch
        if name == "discard" {
            XCTAssertEqual(example.label, "9 resource cards in hand. Discard 4.")
            XCTAssertTrue(advice.label.contains("Build Costs"))
            XCTAssertLessThan(caption.frame.maxY, advice.frame.minY)
            XCTAssertLessThan(advice.frame.maxY, close.frame.minY)
        } else {
            XCTAssertFalse(advice.exists)
        }
        XCTAssertTrue(close.isHittable)
        if name == "steal" {
            XCTAssertTrue(caption.label.contains("highlighted settlement or city"))
            XCTAssertTrue(caption.label.contains("random resource card"))
        }
        if name != "robber" { attachScreenshot(named: title) }
        close.tap()
        XCTAssertTrue(close.waitForNonExistence(timeout: 4))
        XCTAssertTrue(info.isHittable)
        assertFrame(of: board, matches: frame, message: "Seven help should preserve board geometry.")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testBankHelpPreview() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        activateUXLabQuickState(title: "Second Settlement", identifier: "uls.uxLab.cleanShot.secondSettlement")
        verifyAutomaticBankDiscovery()
    }

    private func verifyAutomaticBankDiscovery() {
        acknowledgeFirstTip("Your second settlement")
        restoreUXLabChrome()
        loadDirectGameplayActionFixture(identifier: "uls.uxLab.cleanShot.endTurnAction.direct",
                                        label: "Clean end turn action")
        let close = messages.buttons["uls.setupHelp.close"].firstMatch
        let buy = messages.buttons["uls.purchase.confirm"].firstMatch
        XCTAssertTrue(close.waitForExistence(timeout: 8))
        XCTAssertFalse(buy.exists)
        let items = ["piles", "takeaway", "supplyKey", "devPrice", "devInfo"].map {
            messages.descendants(matching: .any)["uls.setupHelp.\($0)"].firstMatch
        }
        for item in items { XCTAssertTrue(item.exists) }
        XCTAssertTrue(items[1].label.contains("resource and Dev cards"))
        XCTAssertTrue(items[4].label.contains("Build Costs"))
        for (upper, lower) in zip(items, items.dropFirst() + [close]) {
            XCTAssertLessThan(upper.frame.maxY, lower.frame.minY)
        }
        XCTAssertTrue(close.isHittable)
        attachScreenshot(named: "02 Bank and Development Cards")
        close.tap()
        XCTAssertTrue(close.waitForNonExistence(timeout: 4))

        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let frame = board.frame
        let before = gameplayActionEvidenceValue()
        let bank = messages.buttons["uls.tabletop.bankRack"].firstMatch
        let dev = messages.buttons["uls.tabletop.devDeck"].firstMatch
        XCTAssertEqual(bank.value as? String, "Supply levels hidden")
        bank.tap()
        XCTAssertTrue((bank.value as? String ?? "").contains("Bank supply"))
        XCTAssertTrue((dev.value as? String ?? "").contains("Dev Card supply"))
        let info = messages.buttons["uls.setupHelp.info"].firstMatch
        XCTAssertTrue(info.label.contains("Bank and Development Cards"))
        attachScreenshot(named: "03 Both supplies after tapping Bank")
        info.tap()
        XCTAssertTrue(close.waitForExistence(timeout: 4))
        close.tap()
        XCTAssertTrue(close.waitForNonExistence(timeout: 4))
        XCTAssertTrue((dev.value as? String ?? "").contains("Dev Card supply"))
        bank.tap()
        XCTAssertEqual(bank.value as? String, "Supply levels hidden")
        XCTAssertTrue(info.label.contains("Collecting resources"))
        dev.tap()
        checkDeckHint("Tap again to buy")
        XCTAssertFalse(buy.exists)
        XCTAssertFalse(close.exists)
        assertFrame(of: board, matches: frame, message: "Checking public piles should preserve the board.")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testResourceHelpPreview() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        activateUXLabQuickState(title: "Second Settlement", identifier: "uls.uxLab.cleanShot.secondSettlement")
        verifyResourceHelp(isSetup: true)
        restoreUXLabChrome()
        loadTurnGameplaySlice()
        let purchase = messages.buttons["uls.purchase.close"].firstMatch
        if purchase.waitForExistence(timeout: 5) {
            XCTAssertFalse(messages.buttons["uls.setupHelp.info"].firstMatch.exists)
            purchase.tap()
            XCTAssertTrue(purchase.waitForNonExistence(timeout: 4))
        }
        verifyResourceHelp(isSetup: false)
    }

    private func verifyResourceHelp(isSetup: Bool) {
        let info = messages.buttons["uls.setupHelp.info"].firstMatch
        XCTAssertTrue(info.waitForExistence(timeout: 8))
        XCTAssertTrue(info.isHittable)
        XCTAssertGreaterThanOrEqual(info.frame.width, 44)
        XCTAssertTrue(info.label.contains(isSetup ? "Your second settlement" : "Collecting resources"))
        if isSetup {
            for (id, points) in [("host", 1), ("alice", 2), ("ben", 2)] {
                let seat = turnElement(identifier: "uls.preview.cornerSeat.\(id)", labels: [])
                XCTAssertTrue((seat.value as? String ?? "").hasPrefix("\(points) VP"))
            }
        }
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let frame = board.frame
        XCTAssertGreaterThan(frame.width, 0)
        let before = gameplayActionEvidenceValue()
        if !isSetup { attachScreenshot(named: "02 Dice info entry") }
        info.tap()
        let close = messages.buttons["uls.setupHelp.close"].firstMatch
        XCTAssertTrue(close.waitForExistence(timeout: 5))
        let identifier = isSetup ? "uls.setupHelp.startingCards" : "uls.setupHelp.production"
        let diagram = messages.descendants(matching: .any)[identifier].firstMatch
        let caption = messages.staticTexts["uls.setupHelp.takeaway"].firstMatch
        XCTAssertTrue(diagram.waitForExistence(timeout: 4))
        XCTAssertTrue(diagram.label.contains(isSetup ? "one wood" : "two cards"))
        XCTAssertTrue(caption.label.contains(isSetup ? "one card" : "anyone rolls"))
        XCTAssertLessThan(diagram.frame.maxY, caption.frame.minY)
        let note = messages.staticTexts["uls.setupHelp.resourceNote"].firstMatch
        XCTAssertTrue(note.label.contains(isSetup ? "you’d lack" : "robber’s tile"))
        XCTAssertLessThan(caption.frame.maxY, note.frame.minY)
        XCTAssertLessThan(note.frame.maxY, close.frame.minY)
        XCTAssertEqual(messages.buttons["uls.setupHelp.details"].firstMatch.exists, isSetup)
        XCTAssertGreaterThanOrEqual(close.frame.height, 44)
        XCTAssertTrue(close.isHittable)
        attachScreenshot(named: isSetup ? "01 Starting cards" : "03 Collecting resources")
        close.tap()
        XCTAssertTrue(close.waitForNonExistence(timeout: 4))
        XCTAssertTrue(info.isHittable)
        assertFrame(of: board, matches: frame, message: "Dismissing resource help should preserve the board.")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testSetupHelpPreview() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadCleanSetupGameplaySlice()
        verifySetupHelpPreview(isRoad: false)
        restoreUXLabChrome()
        activateUXLabQuickState(title: "Setup Road", identifier: "uls.uxLab.cleanShot.setupRoadPlacement")
        verifySetupHelpPreview(isRoad: true)
    }

    private func verifySetupHelpPreview(isRoad: Bool) {
        let info = messages.buttons["uls.setupHelp.info"].firstMatch
        XCTAssertTrue(info.waitForExistence(timeout: 8))
        XCTAssertTrue(info.isHittable)
        XCTAssertGreaterThanOrEqual(info.frame.width, 44)
        XCTAssertGreaterThanOrEqual(info.frame.height, 44)
        XCTAssertTrue(info.label.contains(isRoad ? "Your first road" : "Your first settlement"))
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let frame = board.frame
        XCTAssertGreaterThan(frame.width, 0)
        let before = gameplayActionEvidenceValue()
        info.tap()
        let close = messages.buttons["uls.setupHelp.close"].firstMatch
        XCTAssertTrue(close.waitForExistence(timeout: 5))
        let odds = messages.descendants(matching: .any)["uls.setupHelp.odds"].firstMatch
        let road = messages.descendants(matching: .any)["uls.setupHelp.roadExample"].firstMatch
        let caption = messages.staticTexts["uls.setupHelp.takeaway"].firstMatch
        let illustration = isRoad ? road : odds
        XCTAssertTrue(illustration.waitForExistence(timeout: 4))
        XCTAssertTrue(caption.exists)
        XCTAssertLessThan(illustration.frame.maxY, caption.frame.minY)
        XCTAssertLessThan(caption.frame.maxY, close.frame.minY)
        if isRoad {
            XCTAssertFalse(odds.exists)
            XCTAssertTrue(road.label.contains("dashed line"))
        } else {
            XCTAssertFalse(road.exists)
            XCTAssertTrue(odds.label.contains("5 of 36") && odds.label.contains("2 of 36"))
            XCTAssertFalse(messages.staticTexts["uls.setupHelp.order"].firstMatch.exists)
            attachScreenshot(named: "01 Settlement with number tokens")
            let details = messages.buttons["uls.setupHelp.details"].firstMatch
            XCTAssertTrue(details.label.contains("Snake order setup"))
            details.tap()
            let order = messages.staticTexts["uls.setupHelp.order"].firstMatch
            XCTAssertTrue(order.waitForExistence(timeout: 4))
            XCTAssertTrue(order.label.contains("We shuffle the order for round 1,"))
            XCTAssertTrue(order.label.contains("then reverse it for round 2."))
            let sequence = messages.descendants(matching: .any)["uls.setupHelp.sequence"].firstMatch
            XCTAssertTrue(sequence.exists)
            XCTAssertLessThan(order.frame.maxY, sequence.frame.minY)
            XCTAssertLessThan(sequence.frame.maxY, close.frame.minY)
        }
        XCTAssertGreaterThanOrEqual(close.frame.height, 44)
        XCTAssertTrue(close.isHittable)
        attachScreenshot(named: isRoad ? "03 Your first road" : "02 Settlement and setup order")
        close.tap()
        XCTAssertTrue(close.waitForNonExistence(timeout: 4))
        XCTAssertTrue(info.isHittable)
        XCTAssertEqual(info.value as? String ?? "", "")
        assertFrame(of: board, matches: frame, message: "Help should preserve the playable board.")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testCaptureCurrentSetupForTipsReview() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadCleanSetupGameplaySlice()
        XCTAssertTrue(turnElement(identifier: "uls.setup.status", labels: ["Place Your First Settlement"]).waitForExistence(timeout: 8))
        XCTAssertFalse(messages.buttons["uls.uxLab.toggle"].firstMatch.exists)
        XCTAssertFalse(messages.descendants(matching: .any)["uls.tipsOptIn.surface"].firstMatch.exists)
        attachScreenshot(named: "Current setup - Before contextual info pass")
    }

    func testTutorialOptInProductionAccept() throws {
        verifyTutorialOptInProduction(enabled: true)
    }

    func testTutorialOptInProductionDecline() throws {
        verifyTutorialOptInProduction(enabled: false)
    }

    private func verifyTutorialOptInProduction(enabled: Bool) {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Lobby ready")
        prepareExpandedScreenshot()
        hideUXLabChromeWithoutChangingFixture()
        let surface = messages.descendants(matching: .any)["uls.tipsOptIn.surface"].firstMatch
        XCTAssertTrue(surface.waitForExistence(timeout: 8))
        let before = gameplayActionEvidenceValue()
        XCTAssertFalse(messages.buttons["uls.lobby.action.Start Game"].firstMatch.isEnabled)
        let choice = messages.buttons[enabled ? "uls.tipsOptIn.accept" : "uls.tipsOptIn.decline"].firstMatch
        XCTAssertTrue(choice.isHittable)
        XCTAssertGreaterThanOrEqual(choice.frame.height, 44)
        XCTAssertGreaterThanOrEqual(choice.frame.width, 44)
        if enabled { attachScreenshot(named: "First lobby - Production tips choice") }
        choice.tap()
        XCTAssertTrue(surface.waitForNonExistence(timeout: 4))
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        XCTAssertTrue(messages.buttons["uls.lobby.action.Start Game"].firstMatch.isHittable)

        messages.terminate()
        reopenUnluckySevensAfterMessagesTermination()
        prepareExpandedScreenshot()
        XCTAssertTrue(surface.waitForNonExistence(timeout: 4), "Answered opt-in must not reappear after extension recreation")
        XCTAssertEqual(canonicalRecoveryFingerprint(from: gameplayActionEvidenceValue()),
                       canonicalRecoveryFingerprint(from: before))
        let reopened = gameplayActionEvidenceValue()
        let settings = messages.buttons["uls.lobby.gameSettings"].firstMatch
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        settings.tap()
        let popups = messages.switches["uls.settings.tutorialPopups"].firstMatch
        XCTAssertTrue(popups.waitForExistence(timeout: 4))
        XCTAssertEqual(popups.value as? String, enabled ? "1" : "0")
        if enabled {
            popups.tap()
            XCTAssertEqual(popups.value as? String, "0")
            messages.buttons["Done"].firstMatch.tap()
            XCTAssertFalse(surface.exists)
            settings.tap()
            XCTAssertEqual(popups.value as? String, "0", "Settings remains authoritative after opt-in")
            popups.tap()
            XCTAssertEqual(popups.value as? String, "1")
        } else {
            messages.buttons["uls.settings.showRules"].firstMatch.tap()
            let setup = messages.buttons["uls.rules.topic.Setup"].firstMatch
            XCTAssertTrue(setup.waitForExistence(timeout: 4))
            setup.tap()
            XCTAssertTrue(messages.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "We shuffle the order for round 1, then reverse it for round 2.")).firstMatch.exists)
            attachScreenshot(named: "Tips off - Rules remain available")
            messages.buttons["Back to Settings"].firstMatch.tap()
            messages.buttons["uls.settings.help"].firstMatch.tap()
            XCTAssertTrue(messages.buttons["uls.settings.help.gameUpdate"].firstMatch.waitForExistence(timeout: 4))
        }
        XCTAssertFalse(surface.exists)
        XCTAssertEqual(gameplayActionEvidenceValue(), reopened)
    }

    func testTutorialOptInPreviewAccept() throws {
        verifyTutorialOptInPreview(choice: "accept")
    }

    func testTutorialOptInPreviewDecline() throws {
        verifyTutorialOptInPreview(choice: "decline")
    }

    private func verifyTutorialOptInPreview(choice: String) {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Lobby ready")
        prepareExpandedScreenshot()
        hideUXLabChromeWithoutChangingFixture()
        let surface = messages.descendants(matching: .any)["uls.tipsOptIn.surface"].firstMatch
        XCTAssertTrue(surface.waitForExistence(timeout: 8))
        let before = gameplayActionEvidenceValue()
        let accept = messages.buttons["uls.tipsOptIn.accept"].firstMatch
        let decline = messages.buttons["uls.tipsOptIn.decline"].firstMatch
        for button in [accept, decline] {
            for _ in 0..<4 where !button.isHittable { surface.swipeUp() }
            XCTAssertTrue(button.isHittable)
            XCTAssertGreaterThanOrEqual(button.frame.height, 44)
            XCTAssertGreaterThanOrEqual(button.frame.width, 44)
            XCTAssertTrue(surface.frame.insetBy(dx: -1, dy: -1).contains(button.frame))
        }
        XCTAssertFalse(accept.frame.intersects(decline.frame))
        XCTAssertFalse(messages.buttons["uls.lobby.action.Start Game"].firstMatch.isEnabled)
        let toggle = messages.buttons["uls.tipsOptIn.exampleToggle"].firstMatch
        let example = messages.staticTexts["uls.tipsOptIn.example"].firstMatch
        let mascot = messages.descendants(matching: .any)["uls.tipsOptIn.mascot"].firstMatch
        if choice == "accept" { attachScreenshot(named: "Tutorial opt-in - Before example") }
        for _ in 0..<4 where !toggle.isHittable { surface.swipeDown() }
        XCTAssertTrue(toggle.isHittable)
        XCTAssertGreaterThanOrEqual(toggle.frame.width, 44)
        XCTAssertGreaterThanOrEqual(toggle.frame.height, 44)
        toggle.tap()
        XCTAssertTrue(example.waitForExistence(timeout: 3))
        XCTAssertEqual(example.label, "This is an example tip, but why did you click this?")
        XCTAssertEqual(mascot.value as? String, "Wearing nerd glasses")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        attachScreenshot(named: "Tutorial opt-in - Example \(choice)")
        toggle.tap()
        XCTAssertTrue(example.waitForNonExistence(timeout: 3))
        XCTAssertEqual(mascot.value as? String, "Wearing nerd glasses")
        for _ in 0..<4 where !messages.buttons["uls.tipsOptIn.\(choice)"].firstMatch.isHittable { surface.swipeUp() }
        messages.buttons["uls.tipsOptIn.\(choice)"].firstMatch.tap()
        XCTAssertTrue(surface.waitForNonExistence(timeout: 4))
        XCTAssertTrue(messages.buttons["uls.lobby.action.Start Game"].firstMatch.isHittable)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testSettingsGameInformationFromTurn() throws {
        try verifySettingsGameInformation(fixtureTitle: "Turn after roll", capture: true)
    }

    func testSettingsGameInformationFromSetup() throws {
        try verifySettingsGameInformation(fixtureTitle: "Setup placement", capture: false)
    }

    private func verifySettingsGameInformation(fixtureTitle: String, capture: Bool) throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: fixtureTitle)
        prepareExpandedScreenshot()
        let teaching = messages.buttons["uls.purchase.close"].firstMatch
        if teaching.waitForExistence(timeout: 2) { teaching.tap() }
        XCTAssertFalse(messages.buttons["Players and game information"].firstMatch.exists)
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        XCTAssertTrue(board.waitForExistence(timeout: 4))
        let frame = board.frame
        let before = gameplayActionEvidenceValue()
        if capture { attachScreenshot(named: "Game Information 01 - Clean header") }
        let entry = currentGameInformationEntry()
        XCTAssertTrue(waitForHittable(entry, timeout: 4))
        XCTAssertGreaterThanOrEqual(entry.frame.height, 44)
        if capture { attachScreenshot(named: "Game Information 02 - Settings entry") }
        entry.tap()
        let info = turnElement(identifier: "uls.turn.gameInfo", labels: [])
        XCTAssertTrue(info.waitForExistence(timeout: 4))
        XCTAssertFalse(messages.descendants(matching: .any)["uls.settings.surface"].firstMatch.exists)
        XCTAssertEqual(board.frame, frame)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        let actions = messages.buttons["uls.gameInfo.lifecycleActions"].firstMatch
        XCTAssertTrue(waitForHittable(actions, timeout: 4))
        actions.tap()
        for identifier in ["proposeDraw", "resign", "endGame"] {
            XCTAssertTrue(messages.buttons["uls.games.\(identifier)"].firstMatch.waitForExistence(timeout: 4))
        }
        if capture { attachScreenshot(named: "Game Information 03 - Existing game actions") }
        messages.buttons["uls.games.close"].firstMatch.tap()
        XCTAssertTrue(info.waitForNonExistence(timeout: 4))
        XCTAssertEqual(board.frame, frame)
        let player = turnElement(identifier: "uls.preview.cornerSeat.alice", labels: [])
        XCTAssertTrue(waitForHittable(player, timeout: 4))
        player.tap()
        XCTAssertTrue(messages.descendants(matching: .any)["uls.playerDetails"].firstMatch.waitForExistence(timeout: 4))
        messages.buttons["uls.playerDetails.close"].firstMatch.tap()
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        XCTAssertEqual(board.frame, frame)
    }

    func testLobbySettingsAndRules() throws {
        openCurrentUtilitySettings(captureLobby: true)
        let settings = messages.descendants(matching: .any)["uls.settings.surface"].firstMatch
        let rules = messages.buttons["uls.settings.showRules"].firstMatch
        for _ in 0..<5 where !rules.isHittable { settings.scrollViews.firstMatch.swipeUp() }
        XCTAssertTrue(rules.isHittable)
        rules.tap()

        let order = "We shuffle the order for round 1, then reverse it for round 2."
        let surface = messages.descendants(matching: .any)["uls.rules.surface"].firstMatch
        XCTAssertTrue(surface.waitForExistence(timeout: 4))
        for (topic, expected) in [
            ("Setup", order + " Each round, place a settlement and a connected road. The tiles next to your second settlement give you your starting resources."),
            ("Development cards", "You can play one action card per turn, before or after you roll. If you just bought it, wait until your next turn. VP cards count right away and stay hidden until you win.")
        ] {
            let heading = messages.buttons["uls.rules.topic.\(topic)"].firstMatch
            for _ in 0..<4 where !heading.isHittable { surface.swipeUp() }
            // At larger text sizes the row can be hittable while the list still scrolls.
            let deadline = Date().addingTimeInterval(5)
            var previousFrame: CGRect?
            while Date() < deadline {
                let frame = heading.frame
                if frame == previousFrame && heading.isHittable && surface.frame.contains(frame) { break }
                previousFrame = frame
                RunLoop.current.run(until: Date().addingTimeInterval(0.25))
            }
            XCTAssertTrue(heading.isHittable)
            heading.tap()
            let paragraph = messages.staticTexts.matching(NSPredicate(format: "label == %@", expected)).firstMatch
            XCTAssertTrue(paragraph.waitForExistence(timeout: 4))
            if !paragraph.isHittable || paragraph.frame.maxY > surface.frame.maxY {
                surface.swipeUp()
            }
            XCTAssertTrue(paragraph.isHittable)
            attachScreenshot(named: "Rules - " + topic)
            if topic == "Setup" {
                heading.tap()
                XCTAssertTrue(paragraph.waitForNonExistence(timeout: 4))
            }
        }
        messages.buttons["Back to Settings"].firstMatch.tap()
        XCTAssertTrue(settings.waitForExistence(timeout: 4))
        messages.buttons["Done"].firstMatch.tap()
        XCTAssertTrue(settings.waitForNonExistence(timeout: 4))

        XCTAssertTrue(messages.buttons["uls.lobby.gameSettings"].firstMatch.waitForExistence(timeout: 4))
    }

    func testHelpArtworkCredits() throws {
        openCurrentUtilitySettings()
        let help = messages.buttons["uls.settings.help"].firstMatch
        XCTAssertTrue(help.waitForExistence(timeout: 4))
        help.tap()
        let recovery = messages.buttons["uls.settings.help.gameUpdate"].firstMatch
        XCTAssertTrue(recovery.waitForExistence(timeout: 4))
        XCTAssertTrue(recovery.isHittable)
        XCTAssertTrue(messages.buttons["uls.settings.reliability"].firstMatch.isHittable)
        for credit in ["Factory by Ardhian Rama, Noun Project", "Ship by Rémy Médard, Noun Project", "CC BY 3.0 license"] {
            let link = messages.descendants(matching: .any).matching(NSPredicate(format: "label == %@", credit)).firstMatch
            XCTAssertTrue(link.waitForExistence(timeout: 3), credit)
            XCTAssertTrue(link.isHittable, credit)
        }
        attachScreenshot(named: "Help - Artwork credits")
        messages.buttons["Back to Settings"].firstMatch.tap()
        XCTAssertTrue(help.waitForExistence(timeout: 4))
    }

    func testUtilitySettingsIntegration() throws {
        openCurrentUtilitySettings()
        XCTAssertFalse(messages.buttons["uls.settings.gameInformation"].firstMatch.exists)
        let popups = messages.switches["uls.settings.tutorialPopups"].firstMatch
        XCTAssertTrue(popups.isHittable)
        let original = popups.value as? String
        popups.tap()
        XCTAssertNotEqual(popups.value as? String, original)
        popups.tap()
        XCTAssertEqual(popups.value as? String, original)
        let tips = messages.buttons["uls.settings.chooseTutorialTips"].firstMatch
        XCTAssertTrue(tips.isHittable)
        XCTAssertGreaterThanOrEqual(tips.frame.height, 44)
        XCTAssertTrue(messages.descendants(matching: .any)["uls.settings.privacyPolicy"].firstMatch.isHittable)
        XCTAssertFalse(messages.buttons["uls.settings.resendUpdate"].firstMatch.exists)
        XCTAssertFalse(messages.buttons["uls.settings.reliability"].firstMatch.exists)
        attachScreenshot(named: "Settings - Integrated")
        tips.tap()
        XCTAssertTrue(messages.switches["uls.settings.tip.devPurchase"].firstMatch.waitForExistence(timeout: 4))
        messages.navigationBars["Tutorial Tips"].buttons.firstMatch.tap()

        let rules = messages.buttons["uls.settings.showRules"].firstMatch
        XCTAssertTrue(rules.isHittable)
        rules.tap()
        let setup = messages.buttons["uls.rules.topic.Setup"].firstMatch
        XCTAssertTrue(setup.waitForExistence(timeout: 4))
        setup.tap()
        XCTAssertTrue(messages.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "We shuffle the order for round 1, then reverse it for round 2.")).firstMatch.exists)
        setup.tap()
        XCTAssertFalse(messages.buttons["uls.rules.showStrategy"].firstMatch.exists)
        attachScreenshot(named: "Rules - Integrated")
        messages.buttons["Back to Settings"].firstMatch.tap()

        let help = messages.buttons["uls.settings.help"].firstMatch
        XCTAssertTrue(help.isHittable)
        help.tap()
        let gameUpdate = messages.buttons["uls.settings.help.gameUpdate"].firstMatch
        XCTAssertTrue(gameUpdate.waitForExistence(timeout: 4))
        let report = messages.buttons["uls.settings.reliability"].firstMatch
        XCTAssertTrue(gameUpdate.isHittable && report.isHittable)

        report.tap()
        XCTAssertTrue(messages.descendants(matching: .any)["uls.reliability.surface"].firstMatch.waitForExistence(timeout: 4))
        messages.navigationBars["Reliability Report"].buttons.firstMatch.tap()
        XCTAssertTrue(gameUpdate.waitForExistence(timeout: 4))
        gameUpdate.tap()
        let explanation = messages.staticTexts["uls.settings.gameUpdateHelp.explanation"].firstMatch
        XCTAssertTrue(explanation.waitForExistence(timeout: 4))
        XCTAssertEqual(explanation.label, "Resend the previous game update to continue.")
        XCTAssertFalse(messages.staticTexts["This won’t repeat a move."].firstMatch.exists)
        let resend = messages.buttons["uls.settings.resendUpdate"].firstMatch
        XCTAssertTrue(resend.isHittable && resend.isEnabled)
        XCTAssertEqual(resend.label, "Send update again")
        XCTAssertGreaterThanOrEqual(resend.frame.height, 44)
        attachScreenshot(named: "Recovery - Integrated")
        // Navigation proof only: never send, export or clear during this visual route.
        let backToHelp = messages.buttons["Back to Help"].firstMatch
        XCTAssertGreaterThanOrEqual(backToHelp.frame.width, 44)
        XCTAssertGreaterThanOrEqual(backToHelp.frame.height, 44)
        backToHelp.tap()
        XCTAssertTrue(gameUpdate.waitForExistence(timeout: 4))
        let backToSettings = messages.buttons["Back to Settings"].firstMatch
        XCTAssertGreaterThanOrEqual(backToSettings.frame.width, 44)
        XCTAssertGreaterThanOrEqual(backToSettings.frame.height, 44)
        backToSettings.tap()
        XCTAssertTrue(help.waitForExistence(timeout: 4))
    }

    func testUtilitySettingsAccessibility() throws {
        openCurrentUtilitySettings()
        attachScreenshot(named: "Accessibility - Settings")
        let surface = messages.descendants(matching: .any)["uls.settings.surface"].firstMatch
        let rules = messages.buttons["uls.settings.showRules"].firstMatch
        for _ in 0..<5 where !rules.isHittable { surface.scrollViews.firstMatch.swipeUp() }
        XCTAssertTrue(rules.isHittable)
        rules.tap()
        let setup = messages.buttons["uls.rules.topic.Setup"].firstMatch
        let rulesSurface = messages.descendants(matching: .any)["uls.rules.surface"].firstMatch
        for _ in 0..<5 where !setup.isHittable { rulesSurface.scrollViews.firstMatch.swipeUp() }
        XCTAssertTrue(setup.isHittable)
        setup.tap()
        attachScreenshot(named: "Accessibility - Rules")
        messages.buttons["Back to Settings"].firstMatch.tap()
        let help = messages.buttons["uls.settings.help"].firstMatch
        for _ in 0..<5 where !help.isHittable { surface.scrollViews.firstMatch.swipeUp() }
        XCTAssertTrue(help.isHittable)
        help.tap()
        messages.buttons["uls.settings.help.gameUpdate"].firstMatch.tap()
        let resend = messages.buttons["uls.settings.resendUpdate"].firstMatch
        let recovery = messages.descendants(matching: .any)["uls.settings.gameUpdateHelp.surface"].firstMatch
        for _ in 0..<5 where !resend.isHittable { recovery.scrollViews.firstMatch.swipeUp() }
        XCTAssertTrue(resend.isHittable && resend.isEnabled)
        XCTAssertGreaterThanOrEqual(resend.frame.height, 44)
        attachScreenshot(named: "Accessibility - Recovery")
        messages.buttons["Back to Help"].firstMatch.tap()
        messages.buttons["Back to Settings"].firstMatch.tap()
        messages.buttons["Done"].firstMatch.tap()
    }

    private func openCurrentUtilitySettings(captureLobby: Bool = false) {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Lobby ready")
        prepareExpandedScreenshot()
        hideUXLabChromeWithoutChangingFixture()
        let settings = messages.buttons.matching(NSPredicate(
            format: "identifier == %@ OR label == %@", "uls.lobby.gameSettings",
            "Game Settings, Standard rules, Balanced board, 10 points"
        )).firstMatch
        XCTAssertTrue(settings.waitForExistence(timeout: 8))
        if captureLobby {
            let start = messages.buttons["uls.lobby.action.Start Game"].firstMatch
            XCTAssertTrue(start.isHittable && settings.isHittable)
            XCTAssertGreaterThan(settings.frame.minY, start.frame.maxY)
            XCTAssertEqual(settings.frame.midX, start.frame.midX, accuracy: 1)
            assertMinimumTarget(settings, message: "Lobby Settings needs a full touch target.")
            XCTAssertFalse(messages.buttons["Tutorial"].exists)
            attachScreenshot(named: "Ready lobby - Settings below Start Game")
        }
        settings.tap()
        XCTAssertTrue(messages.descendants(matching: .any)["uls.settings.surface"].firstMatch.waitForExistence(timeout: 4))
    }

    func testLobbyIntegratedReadyAndActions() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Lobby ready")
        prepareExpandedScreenshot()
        hideUXLabChromeWithoutChangingFixture()
        let title = messages.staticTexts["uls.lobby.inviteTitle"].firstMatch
        let start = messages.buttons["uls.lobby.action.Start Game"].firstMatch
        let settings = messages.buttons["uls.lobby.gameSettings"].firstMatch
        XCTAssertTrue(start.waitForExistence(timeout: 8))
        XCTAssertEqual(title.frame.midX, start.frame.midX, accuracy: 3)
        XCTAssertTrue(start.isHittable && settings.isHittable)
        XCTAssertGreaterThan(settings.frame.minY, start.frame.maxY)
        XCTAssertEqual(settings.frame.midX, start.frame.midX, accuracy: 1)
        XCTAssertGreaterThanOrEqual(settings.frame.height, 44)
        attachScreenshot(named: "Integrated Lobby - Ready")
        settings.tap()
        let skip = messages.switches["uls.settings.skipAnimations"].firstMatch
        XCTAssertTrue(skip.waitForExistence(timeout: 4))
        let original = skip.value as? String
        skip.tap()
        XCTAssertNotEqual(skip.value as? String, original)
        skip.tap()
        XCTAssertEqual(skip.value as? String, original)
        messages.buttons["Done"].firstMatch.tap()
        let name = messages.buttons["uls.lobby.editName"].firstMatch
        XCTAssertTrue(name.isHittable)
        name.tap()
        let field = messages.alerts.textFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 4))
        field.tap()
        field.typeText(" Q")
        messages.alerts.buttons["Save Name"].firstMatch.tap()
        _ = waitForGameplayActionEvidence(containing: "status=Saved name in lobby", timeout: 8)
        XCTAssertTrue(messages.buttons["uls.lobby.editName"].firstMatch.label.contains("Q"))
        start.tap()
        _ = waitForGameplayActionEvidence(containing: "phase=setup", timeout: 8)
        XCTAssertTrue(turnElement(identifier: "uls.setup.pieceRail", labels: []).waitForExistence(timeout: 8))
    }

    func testLobbyRimMotion() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Sparkle lobby")
        prepareExpandedScreenshot()
        hideUXLabChromeWithoutChangingFixture()
        func recordTopHops(_ name: String) {
            let editor = messages.buttons["uls.lobby.editName"].firstMatch
            XCTAssertTrue(editor.waitForExistence(timeout: 5))
            XCTAssertTrue(editor.isHittable)
            Thread.sleep(forTimeInterval: name == "Full" ? 38 : 15)
            attachScreenshot(named: "Rim - \(name)")
            XCTAssertTrue(editor.isHittable)
            editor.tap()
            XCTAssertTrue(messages.alerts.textFields.firstMatch.waitForExistence(timeout: 5))
            messages.alerts.buttons["Cancel"].firstMatch.tap()
            XCTAssertTrue(messages.alerts.firstMatch.waitForNonExistence(timeout: 5))
        }
        recordTopHops("Full")
        restoreUXLabChrome()
        activateUXLabNestedQuickState(title: "Solo 5896", identifier: "uls.uxLab.cleanShot.solo5896")
        XCTAssertTrue(messages.staticTexts["uls.lobby.waitingStatus"].firstMatch.waitForExistence(timeout: 6))
        recordTopHops("Solo")
    }

    func testLobbySparklePreview() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Sparkle lobby")
        prepareExpandedScreenshot()
        hideUXLabChromeWithoutChangingFixture()
        let star = messages.buttons["uls.lobby.sparkle"].firstMatch
        XCTAssertTrue(star.waitForExistence(timeout: 6))
        let name = messages.buttons["uls.lobby.editName"].firstMatch
        XCTAssertTrue(name.isHittable && star.isHittable)
        XCTAssertGreaterThanOrEqual(star.frame.height, 44)
        XCTAssertGreaterThanOrEqual(name.frame.height, 44)
        XCTAssertFalse(star.frame.intersects(name.frame))
        let seats = (0...2).map { messages.descendants(matching: .any)["uls.lobby.seat.\($0)"].firstMatch }
        for (index, seat) in seats.enumerated() {
            XCTAssertTrue(seat.exists)
            XCTAssertGreaterThan(seat.frame.width, seat.frame.height)
            XCTAssertFalse(seat.frame.intersects(name.frame))
            XCTAssertFalse(seat.frame.intersects(star.frame))
            for other in seats.prefix(index) { XCTAssertFalse(seat.frame.intersects(other.frame)) }
        }
        let filled = seats.map(\.frame)
        let stats = messages.buttons["uls.lobby.games"].firstMatch
        let title = messages.staticTexts["uls.lobby.inviteTitle"].firstMatch
        let rules = messages.buttons["uls.lobby.rules"].firstMatch
        func checkRules(selected: Bool) {
            rules.tap()
            let back = messages.buttons["Back to Lobby"].firstMatch
            XCTAssertTrue(back.waitForExistence(timeout: 5))
            XCTAssertTrue(messages.buttons["uls.rules.topic.Setup"].firstMatch.exists)
            let bonus = messages.staticTexts["uls.rules.desertBonus"].firstMatch
            XCTAssertEqual(bonus.exists, selected)
            if selected {
                XCTAssertTrue(bonus.isHittable)
                XCTAssertEqual(bonus.label, "Settle on the desert to earn 1 matching resource whenever the robber moves to a resource tile. Cities and additional settlements don't increase the bonus.")
            }
            Thread.sleep(forTimeInterval: selected ? 3 : 1)
            attachScreenshot(named: selected ? "Rules - Desert" : "Rules - Base")
            back.tap()
            XCTAssertTrue(rules.waitForExistence(timeout: 5))
            XCTAssertEqual(star.label, selected ? "5896 Edition" : "Base Edition")
        }
        func assertEditionPosition(above action: XCUIElement) {
            XCTAssertTrue(rules.isHittable)
            XCTAssertEqual(stats.frame.size, rules.frame.size)
            XCTAssertEqual(stats.frame.midY, rules.frame.midY, accuracy: 1)
            XCTAssertEqual((stats.frame.midX + rules.frame.midX) / 2, title.frame.midX, accuracy: 1)
            XCTAssertTrue(stats.isHittable && title.exists)
            XCTAssertGreaterThanOrEqual(stats.frame.height, 44)
            XCTAssertEqual(stats.frame.midY, title.frame.midY, accuracy: 1)
            XCTAssertTrue(action.isHittable)
            XCTAssertLessThan(star.frame.maxY, name.frame.minY)
            XCTAssertLessThan(star.frame.maxY, action.frame.minY)
            XCTAssertEqual(star.frame.midX, name.frame.midX, accuracy: 1)
            XCTAssertFalse(star.frame.intersects(stats.frame))
        }
        XCTAssertEqual(star.label, "5896 Edition")
        assertEditionPosition(above: messages.buttons["uls.lobby.action.Start Game"].firstMatch)
        Thread.sleep(forTimeInterval: 2)
        attachScreenshot(named: "Sparkle - Four names")
        restoreUXLabChrome()
        activateUXLabNestedQuickState(title: "Invitation", identifier: "uls.uxLab.cleanShot.lobbyInvite")
        let invite = messages.buttons["uls.lobby.action.Send Invite"].firstMatch
        XCTAssertTrue(invite.waitForExistence(timeout: 8))
        XCTAssertTrue(invite.isHittable)
        let inviteFrame = invite.frame
        let nameFrame = name.frame
        XCTAssertEqual(star.label, "Base Edition")
        assertEditionPosition(above: invite)
        let editionFrame = star.frame
        attachScreenshot(named: "Lobby - Base")
        checkRules(selected: false)
        Thread.sleep(forTimeInterval: 1)
        star.tap()
        XCTAssertEqual(star.label, "5896 Edition")
        XCTAssertEqual(inviteFrame, invite.frame)
        XCTAssertEqual(nameFrame, name.frame)
        XCTAssertEqual(editionFrame, star.frame)
        assertEditionPosition(above: invite)
        attachScreenshot(named: "Lobby - 5896")
        checkRules(selected: true)
        Thread.sleep(forTimeInterval: 2)
        XCTAssertTrue(star.isHittable)
        star.tap()
        XCTAssertEqual(star.label, "Base Edition")
        restoreUXLabChrome()
        activateUXLabNestedQuickState(title: "Solo 5896", identifier: "uls.uxLab.cleanShot.solo5896")
        XCTAssertTrue(messages.staticTexts["Waiting for Players"].firstMatch.waitForExistence(timeout: 8))
        XCTAssertTrue(name.label.contains("Kunal"))
        XCTAssertEqual(star.label, "5896 Edition")
        for (index, frame) in filled.enumerated() {
            let open = messages.descendants(matching: .any)["uls.lobby.open.\(index)"].firstMatch
            XCTAssertTrue(open.exists)
            XCTAssertEqual(open.frame.midX, frame.midX, accuracy: 1)
            XCTAssertEqual(open.frame.midY, frame.midY, accuracy: 1)
            XCTAssertFalse(seats[index].exists)
        }
        XCTAssertFalse(messages.staticTexts["A newer update is available for this game."].firstMatch.exists)
        let waiting = messages.staticTexts["uls.lobby.waitingStatus"].firstMatch
        XCTAssertEqual(waiting.label, "Waiting for Players")
        assertEditionPosition(above: waiting)
    }

    func testEdition5896Invite() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "5896 invite")
        prepareExpandedScreenshot()
        hideUXLabChromeWithoutChangingFixture()
        let edition = messages.buttons["uls.lobby.sparkle"].firstMatch
        func checkLockedEdition() {
            XCTAssertTrue(edition.waitForExistence(timeout: 5))
            XCTAssertEqual(edition.label, "5896 Edition")
            edition.tap()
            XCTAssertTrue(messages.staticTexts["uls.rules.desertBonus"].firstMatch.waitForExistence(timeout: 5))
            messages.buttons["Back to Lobby"].firstMatch.tap()
            XCTAssertTrue(edition.waitForExistence(timeout: 5))
            XCTAssertEqual(edition.label, "5896 Edition")
        }
        checkLockedEdition()
        let join = messages.buttons["uls.lobby.action.Join Game"].firstMatch
        XCTAssertTrue(join.isHittable)
        attachScreenshot(named: "5896 Edition - Guest")
        join.tap()
        _ = waitForGameplayActionEvidence(containing: "status=Joined lobby", timeout: 8)
        checkLockedEdition()
        restoreUXLabChrome()
        activateUXLabNestedQuickState(title: "Invitation", identifier: "uls.uxLab.cleanShot.lobbyInvite")
        XCTAssertTrue(edition.waitForExistence(timeout: 8))
        XCTAssertEqual(edition.label, "Base Edition")
        edition.tap()
        XCTAssertEqual(edition.label, "5896 Edition")
        let invite = messages.buttons["uls.lobby.action.Send Invite"].firstMatch
        XCTAssertTrue(invite.isHittable)
        attachScreenshot(named: "5896 Edition - New game")
        // DEBUG fixture publication only.
        invite.tap()
        XCTAssertTrue(invite.waitForNonExistence(timeout: 8))
        // Successful host publication dismisses the extension.
        XCTAssertFalse(edition.exists)
    }

    func testLobbyIntegratedJoinAndInvite() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Lobby invite")
        prepareExpandedScreenshot()
        hideUXLabChromeWithoutChangingFixture()
        let join = messages.buttons["uls.lobby.action.Join Game"].firstMatch
        XCTAssertTrue(join.waitForExistence(timeout: 8))
        XCTAssertTrue(messages.buttons["uls.lobby.editName"].firstMatch.isHittable)
        attachScreenshot(named: "Integrated Lobby - Join")
        join.tap()
        _ = waitForGameplayActionEvidence(containing: "status=Joined lobby", timeout: 8)
        XCTAssertFalse(join.exists)
        restoreUXLabChrome()
        activateUXLabNestedQuickState(title: "Invitation", identifier: "uls.uxLab.cleanShot.lobbyInvite")
        let invite = messages.buttons["uls.lobby.action.Send Invite"].firstMatch
        XCTAssertTrue(invite.waitForExistence(timeout: 8))
        XCTAssertTrue(invite.isHittable)
        attachScreenshot(named: "Integrated Lobby - Invite")
        // The fixture keeps publication inside the DEBUG transport seam.
        invite.tap()
        XCTAssertTrue(invite.waitForNonExistence(timeout: 8))
    }

    func testOpenMessagesExtensionAndCaptureDesignSlices() throws {
        openUnluckySevensExtension()

        XCTAssertTrue(waitForInviteSlice(timeout: 12), "Expected the Unlucky Sevens invite slice to render.")
        attachScreenshot(named: "Unlucky Sevens - invite slice")

        openUXLabPanel()
        attachScreenshot(named: "Unlucky Sevens - UX Lab panel")
    }

    func testCaptureInstalledMessagesDrawerIcon() throws {
        messages.launch()
        handleFirstRunPrompts()
        openExistingConversation()

        let drawerButton = firstExistingElement(
            [
                messages.buttons["add"].firstMatch,
                messages.buttons["Apps"].firstMatch,
                messages.buttons["More"].firstMatch,
                messages.buttons["App Store"].firstMatch,
            ],
            timeout: 4
        )
        XCTAssertTrue(drawerButton.exists, "Expected the Messages app drawer control.")
        drawerButton.tap()

        let appRow = messages.staticTexts["Unlucky Sevens"].firstMatch
        for _ in 0..<8 where !appRow.exists {
            messages.swipeUp()
        }
        XCTAssertTrue(appRow.waitForExistence(timeout: 4), "Expected the installed Unlucky Sevens drawer row.")
        attachScreenshot(named: "Approved Unlucky Sevens Messages drawer icon")
    }

    func testReliabilityReportPreviewAndCancel() throws {
        openUnluckySevensExtension()
        openUXLabPanel()
        activateUXLabNestedQuickState(title: "Ready", identifier: "uls.uxLab.cleanShot.lobbyReady")
        XCTAssertTrue(messages.staticTexts.matching(NSPredicate(format: "value == %@", "Ready to Start")).firstMatch.waitForExistence(timeout: 8))
        let gameSettings = messages.buttons.matching(NSPredicate(
            format: "identifier == %@ AND label == %@",
            "uls.lobby.gameSettings", "Game Settings, Standard rules, Balanced board, 10 points"
        ))
        XCTAssertEqual(gameSettings.count, 1)
        XCTAssertTrue(gameSettings.firstMatch.isHittable)
        gameSettings.firstMatch.tap()
        let settings = messages.descendants(matching: .any)["uls.settings.surface"].firstMatch
        XCTAssertTrue(settings.waitForExistence(timeout: 4))
        let help = messages.buttons["uls.settings.help"].firstMatch
        for _ in 0..<3 where !help.isHittable { settings.scrollViews.firstMatch.swipeUp() }
        XCTAssertTrue(help.isHittable)
        help.tap()
        let entry = messages.buttons["uls.settings.reliability"].firstMatch
        for _ in 0..<3 where !entry.isHittable {
            settings.scrollViews.firstMatch.swipeUp()
        }
        XCTAssertTrue(entry.isHittable)
        entry.tap()
        let report = messages.descendants(matching: .any)["uls.reliability.surface"].firstMatch
        XCTAssertTrue(report.waitForExistence(timeout: 5))
        let hierarchy = XCTAttachment(string: messages.debugDescription)
        hierarchy.name = "Reliability report hierarchy"
        hierarchy.lifetime = .keepAlways
        add(hierarchy)
        let export = messages.buttons["uls.reliability.export"].firstMatch
        for _ in 0..<3 where !export.isHittable {
            report.swipeUp()
        }
        XCTAssertTrue(export.isHittable)
        XCTAssertTrue(messages.staticTexts["uls.reliability.preview"].firstMatch.exists)
        attachScreenshot(named: "Reliability Report - Preview")
        export.tap()
        let pickerBar = messages.navigationBars["FullDocumentManagerViewControllerNavigationBar"].firstMatch
        XCTAssertTrue(pickerBar.waitForExistence(timeout: 5), "Expected the system file export picker.")
        // The host's stale Cancel AX element overlaps the remote picker's More
        // button. Dismiss the visible picker sheet by its navigation-bar frame.
        pickerBar.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.05))
            .press(forDuration: 0.1, thenDragTo: messages.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.9)))
        XCTAssertTrue(pickerBar.waitForNonExistence(timeout: 5), "Cancel must dismiss the file picker without saving.")
        XCTAssertTrue(report.waitForExistence(timeout: 5))
        let clear = messages.buttons["uls.reliability.clear"].firstMatch
        for _ in 0..<5 where !clear.isHittable {
            report.swipeUp()
        }
        XCTAssertTrue(clear.isHittable)
        attachScreenshot(named: "Reliability Report - Contents")
        clear.tap()
        let confirmation = messages.sheets.buttons["Clear Local Reports"].firstMatch
        XCTAssertTrue(confirmation.waitForExistence(timeout: 5))
        XCTAssertTrue(confirmation.isHittable)
        confirmation.tap()
        XCTAssertTrue(confirmation.waitForNonExistence(timeout: 5))
        XCTAssertTrue(messages.staticTexts["uls.reliability.empty"].firstMatch.waitForExistence(timeout: 4))
        attachScreenshot(named: "Reliability Report - Cleared")
    }

    func testCaptureProductionLobbyEntryAndUtilities() throws {
        openUnluckySevensExtension()

        openUXLabPanel()
        activateUXLabNestedQuickState(
            title: "Invitation",
            identifier: "uls.uxLab.cleanShot.lobbyInvite"
        )
        XCTAssertTrue(waitForInviteSlice(timeout: 12))
        let games = messages.buttons["uls.lobby.games"].firstMatch
        XCTAssertTrue(games.exists)
        XCTAssertEqual(games.label, "Games")
        XCTAssertTrue(messages.buttons["uls.lobby.gameSettings"].firstMatch.exists)
        XCTAssertFalse(messages.staticTexts["Async turns"].firstMatch.exists)
        attachScreenshot(named: "Production Lobby - Invitation")

        messages.buttons["uls.lobby.gameSettings"].firstMatch.tap()
        XCTAssertTrue(messages.descendants(matching: .any)["uls.settings.surface"].firstMatch.waitForExistence(timeout: 4))
        XCTAssertTrue(messages.switches["uls.settings.skipAnimations"].firstMatch.exists)
        XCTAssertTrue(messages.staticTexts["Board"].firstMatch.exists)
        XCTAssertTrue(messages.staticTexts["Victory"].firstMatch.exists)
        let privacyPolicy = messages.descendants(matching: .any)["uls.settings.privacyPolicy"].firstMatch
        XCTAssertTrue(privacyPolicy.exists)
        XCTAssertTrue(privacyPolicy.label.contains("Privacy Policy"))
        messages.buttons["Done"].firstMatch.tap()
    }

    func testCaptureProductionLobbyLifecycle() throws {
        func assertWarningPrecedesAction(_ action: XCUIElement) {
            let warning = messages.staticTexts["uls.lobby.warning"].firstMatch
            if warning.exists {
                let settings = messages.buttons["uls.lobby.gameSettings"].firstMatch
                XCTAssertTrue(settings.isHittable)
                assertElement(settings, isContainedIn: messages.frame, message: "Settings should fit below the lobby action.")
                XCTAssertLessThan(warning.frame.maxY, action.frame.minY)
                assertElement(warning, isContainedIn: messages.frame, message: "Show the entire update warning above the action.")
            }
        }
        openUnluckySevensExtension()
        waitForUXLabChrome()
        activateUXLabNestedQuickState(
            title: "Invitation",
            identifier: "uls.uxLab.cleanShot.lobbyInvite"
        )

        XCTAssertTrue(waitForInviteSlice(timeout: 12))
        let inviteRoster = messages.descendants(matching: .any)["uls.lobby.roster"].firstMatch
        XCTAssertTrue(inviteRoster.exists)
        XCTAssertFalse(inviteRoster.staticTexts["1 player at the table"].firstMatch.exists)
        // XCUI reports the glyph bounds for plain SwiftUI text buttons rather than
        // their larger interaction frames. The utility test taps both controls
        // end-to-end; keep this lifecycle check focused on current hittability.
        XCTAssertTrue(messages.buttons["uls.lobby.games"].firstMatch.isHittable)
        XCTAssertTrue(messages.buttons["uls.lobby.gameSettings"].firstMatch.isHittable)
        let productionSendInvite = messages.buttons["uls.lobby.action.Send Invite"].firstMatch
        revealLobbyActionIfNeeded(productionSendInvite)
        assertVisibleLobbyAction(productionSendInvite, title: "Send Invite")
        attachScreenshot(named: "Lobby Lifecycle 01 - Send Invite")

        activateUXLabNestedQuickState(
            title: "Join",
            identifier: "uls.uxLab.cleanShot.lobbyJoin"
        )
        XCTAssertTrue(messages.buttons["uls.lobby.games"].firstMatch.waitForExistence(timeout: 4))
        XCTAssertTrue(messages.staticTexts.matching(NSPredicate(format: "value == %@", "Join the Table")).firstMatch.waitForExistence(timeout: 8))
        let joinRoster = messages.descendants(matching: .any)["uls.lobby.roster"].firstMatch
        XCTAssertTrue(joinRoster.exists)
        XCTAssertFalse(joinRoster.staticTexts["1 player at the table"].firstMatch.exists)
        let joinGame = messages.buttons["uls.lobby.action.Join Game"].firstMatch
        revealLobbyActionIfNeeded(joinGame)
        assertVisibleLobbyAction(joinGame, title: "Join Game")
        assertWarningPrecedesAction(joinGame)
        attachScreenshot(named: "Lobby Lifecycle 02 - Join")

        restoreUXLabChrome()
        activateUXLabNestedQuickState(
            title: "Ready",
            identifier: "uls.uxLab.cleanShot.lobbyReady"
        )
        XCTAssertTrue(messages.buttons["uls.lobby.games"].firstMatch.waitForExistence(timeout: 4))
        XCTAssertTrue(messages.staticTexts.matching(NSPredicate(format: "value == %@", "Ready to Start")).firstMatch.waitForExistence(timeout: 8))
        let readyRoster = messages.descendants(matching: .any)["uls.lobby.roster"].firstMatch
        XCTAssertTrue(readyRoster.exists)
        XCTAssertFalse(readyRoster.staticTexts["3 players at the table"].firstMatch.exists)
        let startGame = messages.buttons["uls.lobby.action.Start Game"].firstMatch
        revealLobbyActionIfNeeded(startGame)
        assertVisibleLobbyAction(startGame, title: "Start Game")
        assertWarningPrecedesAction(startGame)
        attachScreenshot(named: "Lobby Lifecycle 03 - Ready")
    }

    func testCaptureLobbyJoinSettingsRulesPolish() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        activateUXLabNestedQuickState(
            title: "Invitation",
            identifier: "uls.uxLab.cleanShot.lobbyInvite"
        )

        XCTAssertTrue(waitForInviteSlice(timeout: 12))
        let games = messages.buttons["uls.lobby.games"].firstMatch
        assertMinimumTarget(games, message: "The direct lobby Games control must remain tappable.")
        assertMinimumTarget(messages.buttons["uls.lobby.gameSettings"].firstMatch, message: "Keep Settings tappable.")
        XCTAssertTrue(messages.buttons["uls.lobby.gameSettings"].firstMatch.exists)
        XCTAssertTrue(messages.buttons["uls.lobby.editName"].firstMatch.exists)
        let lobbySurface = messages.descendants(matching: .any)["uls.lobby.tableSurface"].firstMatch
        let sendInvite = messages.buttons["uls.lobby.action.Send Invite"].firstMatch
        assertVisibleLobbyAction(sendInvite, title: "Send Invite")
        XCTAssertLessThanOrEqual(
            lobbySurface.frame.maxY - messages.buttons["uls.lobby.gameSettings"].firstMatch.frame.maxY,
            72,
            "Invite identity and action controls should finish at the bottom of the lobby canvas."
        )
        attachScreenshot(named: "Polish 01 - Lobby")

        games.tap()
        XCTAssertTrue(
            messages.descendants(matching: .any)["uls.games.library"]
                .firstMatch.waitForExistence(timeout: 4)
        )
        messages.buttons["Back"].firstMatch.tap()

        XCTAssertTrue(messages.buttons["uls.lobby.games"].firstMatch.waitForExistence(timeout: 4))

        activateUXLabNestedQuickState(
            title: "Join",
            identifier: "uls.uxLab.cleanShot.lobbyJoin"
        )
        XCTAssertTrue(messages.buttons["uls.lobby.editName"].firstMatch.waitForExistence(timeout: 8))
        let nameField = messages.buttons["uls.lobby.editName"].firstMatch
        XCTAssertTrue(nameField.exists)
        let joinGame = messages.buttons["uls.lobby.action.Join Game"].firstMatch
        assertVisibleLobbyAction(joinGame, title: "Join Game")
        XCTAssertLessThanOrEqual(
            lobbySurface.frame.maxY - messages.buttons["uls.lobby.gameSettings"].firstMatch.frame.maxY,
            72,
            "Join identity and action controls should finish at the bottom of the lobby canvas."
        )
        attachScreenshot(named: "Polish 02 - Join")

        messages.buttons["uls.lobby.gameSettings"].firstMatch.tap()
        XCTAssertTrue(
            messages.descendants(matching: .any)["uls.settings.surface"]
                .firstMatch.waitForExistence(timeout: 4)
        )
        XCTAssertTrue(messages.buttons["uls.settings.showRules"].firstMatch.exists)
        XCTAssertTrue(messages.staticTexts["Skip animations"].firstMatch.exists)
        XCTAssertFalse(messages.staticTexts["Experience"].firstMatch.exists)
        XCTAssertTrue(messages.buttons["uls.settings.help"].firstMatch.exists)
        XCTAssertFalse(
            messages.staticTexts["Show game changes immediately. Rules and dice results stay the same."]
                .firstMatch.exists
        )
        attachScreenshot(named: "Polish 03 - Settings")

        messages.buttons["uls.settings.showRules"].firstMatch.tap()
        XCTAssertTrue(
            messages.descendants(matching: .any)["uls.rules.surface"]
                .firstMatch.waitForExistence(timeout: 4)
        )
        XCTAssertFalse(messages.buttons["uls.rules.showStrategy"].firstMatch.exists)
        attachScreenshot(named: "Polish 04 - Rules")
        let costs = messages.buttons["uls.rules.topic.Build costs"].firstMatch
        for _ in 0..<4 where !costs.isHittable {
            messages.descendants(matching: .any)["uls.rules.surface"].firstMatch.swipeUp()
        }
        XCTAssertTrue(costs.isHittable)
        costs.tap()
        XCTAssertTrue(messages.staticTexts["1 wood · 1 brick"].firstMatch.exists)
        attachScreenshot(named: "Polish 05 - Build Costs Expanded")
    }

    func testApprovedProductionJourneyUsesPhysicalPropsOnly() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()

        activateUXLabNestedQuickState(
            title: "Join",
            identifier: "uls.uxLab.cleanShot.lobbyJoin"
        )
        XCTAssertTrue(
            messages.buttons["uls.lobby.action.Join Game"].firstMatch
                .waitForExistence(timeout: 8)
        )

        restoreUXLabChrome()
        activateUXLabNestedQuickState(
            title: "Ready",
            identifier: "uls.uxLab.cleanShot.lobbyReady"
        )
        XCTAssertTrue(
            messages.buttons["uls.lobby.action.Start Game"].firstMatch
                .waitForExistence(timeout: 8)
        )

        restoreUXLabChrome()
        loadCleanSetupGameplaySlice()
        XCTAssertTrue(
            turnElement(identifier: "uls.setup.pieceRail", labels: [])
                .waitForExistence(timeout: 8)
        )
        assertNoRetiredGameplayShelf()

        restoreUXLabChrome()
        loadStartTurnGameplaySlice()
        XCTAssertTrue(
            turnElement(identifier: "uls.startTurn.surface", labels: ["Start of turn"])
                .waitForExistence(timeout: 8)
        )
        assertNoRetiredGameplayShelf()

        restoreUXLabChrome()
        loadTurnGameplaySlice()
        XCTAssertTrue(
            turnElement(identifier: "uls.physicalProps.hand", labels: ["Hand"])
                .waitForExistence(timeout: 8)
        )
        assertNoRetiredGameplayShelf()

        restoreUXLabChrome()
        loadActionableDiscardSlice()
        XCTAssertTrue(
            turnElement(identifier: "uls.discard.surface", labels: [])
                .waitForExistence(timeout: 8)
        )
        assertNoRetiredGameplayShelf()

        restoreUXLabChrome()
        loadTurnGameplaySlice()
        let settings = turnElement(identifier: "", labels: ["Settings"])
        XCTAssertTrue(settings.waitForExistence(timeout: 8))
        settings.tap()
        XCTAssertTrue(
            messages.descendants(matching: .any)["uls.settings.surface"]
                .firstMatch.waitForExistence(timeout: 4)
        )
        messages.buttons["Done"].firstMatch.tap()

        let gameInformation = currentGameInformationEntry()
        XCTAssertTrue(gameInformation.waitForExistence(timeout: 4))
        gameInformation.tap()
        let playerRecord = messages.buttons["uls.gameInfo.playerRecord"].firstMatch
        XCTAssertTrue(playerRecord.waitForExistence(timeout: 4))
        XCTAssertFalse(
            messages.buttons["uls.game.games"].firstMatch.exists,
            "Player Record must not consume a gameplay top-bar slot."
        )
        playerRecord.tap()
        XCTAssertFalse(
            messages.buttons["Open"].firstMatch.exists,
            "Player Record must not expose saved-game continuation."
        )
        XCTAssertTrue(messages.descendants(matching: .any)["uls.playerRecord"].firstMatch.exists)
        messages.buttons["Back"].firstMatch.tap()

        restoreUXLabChrome()
        loadRecoveryGamesSlice()
        XCTAssertTrue(waitForGamesEntryPoint(), "Expected Games to remain reachable from the current surface.")

        loadEndScreenSlice()
        XCTAssertTrue(
            turnElement(identifier: "uls.endScreen", labels: [])
                .waitForExistence(timeout: 8)
        )
        assertNoRetiredGameplayShelf()
    }

    func testCaptureProductionLobbyAccessibilityLayout() throws {
        openUnluckySevensExtension(automaticallyOpensCompactLaunch: false)
        let launch = messages.buttons["uls.compactLaunch.openLobby"].firstMatch
        if launch.waitForExistence(timeout: 2) {
            XCTAssertTrue(waitForCompactLaunchPhase("landed", timeout: 5))
            XCTAssertTrue(waitForHittable(launch, timeout: 5))
            launch.tap()
            XCTAssertTrue(launch.waitForNonExistence(timeout: 8))
        }
        hideUXLabChromeWithoutChangingFixture()

        XCTAssertTrue(waitForInviteSlice(timeout: 12))
        XCTAssertTrue(
            messages.descendants(matching: .any)["uls.lobby.roster"].firstMatch.exists
        )
        XCTAssertTrue(messages.buttons["uls.lobby.games"].firstMatch.isHittable)
        XCTAssertTrue(messages.buttons["uls.lobby.gameSettings"].firstMatch.isHittable)

        let sendInvite = messages.buttons["uls.lobby.action.Send Invite"].firstMatch
        revealLobbyActionIfNeeded(sendInvite)
        assertVisibleLobbyAction(sendInvite, title: "Send Invite")
        attachScreenshot(named: "Lobby Accessibility - Send Invite")

        assertMinimumTarget(messages.buttons["uls.lobby.gameSettings"].firstMatch, message: "Keep Settings accessible.")
        restoreUXLabChrome()
        loadEndScreenSlice()
        let endScreen = turnElement(identifier: "uls.endScreen", labels: [])
        let newGame = messages.buttons["uls.endScreen.newGame"].firstMatch
        XCTAssertTrue(endScreen.waitForExistence(timeout: 8))
        XCTAssertTrue(newGame.waitForExistence(timeout: 4))
        assertElement(
            endScreen,
            isContainedIn: messages.frame,
            message: "The accessibility-size terminal surface must stay inside the Messages host."
        )
        assertMinimumTarget(
            newGame,
            message: "New Game must remain a full-size target at accessibility sizes."
        )
        attachScreenshot(named: "End Screen Accessibility - Final Scores")
    }

    func testCaptureSettingsRulesCheckpoint() throws {
        openUnluckySevensExtension()
        openUXLabPanel()
        activateUXLabNestedQuickState(
            title: "Invitation",
            identifier: "uls.uxLab.cleanShot.lobbyInvite"
        )
        XCTAssertTrue(waitForInviteSlice(timeout: 12))

        messages.buttons["uls.lobby.gameSettings"].firstMatch.tap()
        XCTAssertTrue(messages.descendants(matching: .any)["uls.settings.surface"].firstMatch.waitForExistence(timeout: 4))
        XCTAssertTrue(messages.switches["uls.settings.skipAnimations"].firstMatch.exists)
        XCTAssertTrue(messages.buttons["uls.settings.showRules"].firstMatch.exists)
        attachScreenshot(named: "Settings Rules - Settings")

        messages.buttons["uls.settings.showRules"].firstMatch.tap()
        XCTAssertTrue(messages.descendants(matching: .any)["uls.rules.surface"].firstMatch.waitForExistence(timeout: 4))
        let costs = messages.buttons["uls.rules.topic.Build costs"].firstMatch
        for _ in 0..<4 where !costs.isHittable {
            messages.descendants(matching: .any)["uls.rules.surface"].firstMatch.swipeUp()
        }
        XCTAssertTrue(costs.isHittable)
        costs.tap()
        attachScreenshot(named: "Settings Rules - Rules")
        messages.buttons["Back to Settings"].firstMatch.tap()
        XCTAssertTrue(messages.descendants(matching: .any)["uls.settings.surface"].firstMatch.waitForExistence(timeout: 4))
        messages.buttons["Done"].firstMatch.tap()

        XCTAssertTrue(messages.buttons["uls.lobby.gameSettings"].firstMatch.waitForExistence(timeout: 4))
    }

    func testPhysicalTradeCorrectionProductionGeometry() throws {
        openUnluckySevensExtension()
        loadTurnGameplaySlice()

        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let trade = turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"])
        XCTAssertTrue(board.waitForExistence(timeout: 4))
        XCTAssertTrue(trade.waitForExistence(timeout: 4))
        let normalHandSpread = turnElement(
            identifier: "uls.physicalProps.actionSpread",
            labels: []
        )
        if !normalHandSpread.waitForExistence(timeout: 1) {
            let hand = turnElement(identifier: "uls.physicalProps.hand", labels: ["Hand"])
            if !hand.isSelected {
                hand.tap()
            }
        }
        XCTAssertTrue(normalHandSpread.waitForExistence(timeout: 4))
        let fixedBoardFrame = board.frame
        let normalHandSpreadFrame = normalHandSpread.frame
        let safeFrame = messages.windows.firstMatch.frame

        trade.tap()
        let playerTrade = messages.buttons["Player Trade"].firstMatch
        XCTAssertTrue(playerTrade.waitForExistence(timeout: 4))
        playerTrade.tap()

        let giveWood = messages.buttons["Add Wood to Give"].firstMatch
        let getBrick = messages.buttons["Add Brick to Get"].firstMatch
        let composerClose = messages.buttons["Close trade"].firstMatch
        let chooseRecipients = messages.buttons["Choose Players"].firstMatch

        assertMinimumTarget(giveWood, message: "Give resource cards must preserve 44-point targets.")
        assertMinimumTarget(getBrick, message: "Get resource cards must preserve 44-point targets.")
        assertMinimumTarget(composerClose, message: "Composer Close must preserve a 44-point target.")
        assertMinimumTarget(chooseRecipients, message: "Choose Players must preserve a 44-point target.")
        for control in [giveWood, getBrick, composerClose, chooseRecipients] {
            assertElement(control, isContainedIn: safeFrame, message: "Every Give/Get control must stay on screen without clipping.")
        }

        giveWood.tap()
        XCTAssertEqual(giveWood.value as? String, "1 selected, 5 available")
        giveWood.tap()
        XCTAssertEqual(giveWood.value as? String, "2 selected, 5 available")
        getBrick.tap()
        XCTAssertEqual(getBrick.value as? String, "1 selected, 19 available")
        let giveRemove = messages.buttons["uls.physicalTrade.give.wood.remove"].firstMatch
        let getRemove = messages.buttons["uls.physicalTrade.get.brick.remove"].firstMatch
        assertMinimumTarget(giveRemove, message: "Selected Give cards must expose a 44-point decrement target.")
        assertMinimumTarget(getRemove, message: "Selected Get cards must expose a 44-point decrement target.")
        assertElement(giveRemove, isContainedIn: safeFrame, message: "The Give decrement control must stay on screen without clipping.")
        assertElement(getRemove, isContainedIn: safeFrame, message: "The Get decrement control must stay on screen without clipping.")
        XCTAssertEqual(giveWood.value as? String, "2 selected, 5 available")
        XCTAssertEqual(getBrick.value as? String, "1 selected, 19 available")
        XCTAssertEqual(giveRemove.value as? String, "2 selected")
        XCTAssertEqual(getRemove.value as? String, "1 selected")
        giveRemove.tap()
        XCTAssertEqual(giveWood.value as? String, "1 selected, 5 available")
        XCTAssertEqual(giveRemove.value as? String, "1 selected")
        giveWood.tap()
        XCTAssertEqual(giveWood.value as? String, "2 selected, 5 available")
        XCTAssertEqual(giveRemove.value as? String, "2 selected")
        assertFrame(of: board, matches: fixedBoardFrame, message: "Give/Get composition must not move the board.")

        chooseRecipients.tap()
        let maya = messages.buttons["Maya"].firstMatch
        let theo = messages.buttons["Theo"].firstMatch
        let recipientClose = messages.buttons.matching(
            NSPredicate(format: "label == %@", "Close trade")
        ).element(boundBy: 1)
        let recipientCancel = messages.buttons["Cancel"].firstMatch
        let sendOffer = messages.buttons["Send Offer"].firstMatch
        assertMinimumTarget(maya, message: "Recipient rows must preserve 44-point targets.")
        assertMinimumTarget(theo, message: "Recipient rows must preserve 44-point targets.")
        assertMinimumTarget(recipientClose, message: "Recipient Close must preserve a 44-point target.")
        assertMinimumTarget(recipientCancel, message: "Recipient Cancel must preserve a 44-point target.")
        assertMinimumTarget(sendOffer, message: "Send Offer must preserve a 44-point target.")
        maya.tap()
        XCTAssertTrue(maya.isSelected)
        XCTAssertFalse(theo.isSelected)
        for control in [maya, theo, recipientClose, recipientCancel, sendOffer] {
            assertElement(control, isContainedIn: safeFrame, message: "Every recipient overlay control must stay on screen without clipping.")
        }
        assertFrame(of: board, matches: fixedBoardFrame, message: "Recipient selection must not move the board.")

        recipientCancel.tap()
        XCTAssertTrue(trade.waitForExistence(timeout: 4))
        trade.tap()
        let maritime = messages.buttons["Bank or Port"].firstMatch
        XCTAssertTrue(maritime.waitForExistence(timeout: 4))
        maritime.tap()

        let firstExchange = messages.descendants(matching: .any).matching(
            NSPredicate(format: "label BEGINSWITH %@", "Give ")
        ).firstMatch
        let confirmMaritime = messages.buttons["Confirm Trade"].firstMatch
        let maritimeClose = messages.buttons["Close trade"].firstMatch
        let maritimeHandSpread = turnElement(
            identifier: "uls.physicalTrade.maritimeHandSpread",
            labels: []
        )
        let maritimePosition = turnElement(
            identifier: "uls.physicalTrade.maritimePosition",
            labels: []
        )
        let previousMaritime = messages.buttons["Previous exchange"].firstMatch
        let nextMaritime = messages.buttons["Next exchange"].firstMatch
        XCTAssertTrue(firstExchange.waitForExistence(timeout: 4))
        XCTAssertTrue(confirmMaritime.waitForExistence(timeout: 4))
        XCTAssertTrue(maritimeHandSpread.waitForExistence(timeout: 4))
        XCTAssertTrue(maritimePosition.waitForExistence(timeout: 4))
        assertMinimumTarget(maritimeClose, message: "Maritime Close must preserve a 44-point target.")
        assertMinimumTarget(confirmMaritime, message: "Confirm Trade must preserve a 44-point target.")
        assertMinimumTarget(previousMaritime, message: "Previous exchange must preserve a 44-point target.")
        assertMinimumTarget(nextMaritime, message: "Next exchange must preserve a 44-point target.")
        assertElement(maritimeClose, isContainedIn: safeFrame, message: "Maritime Close must stay on screen without clipping.")
        assertElement(firstExchange, isContainedIn: safeFrame, message: "The visible maritime exchange must not clip horizontally or vertically.")
        assertElement(confirmMaritime, isContainedIn: safeFrame, message: "Confirm Trade must stay on screen without clipping.")
        assertElement(maritimeHandSpread, isContainedIn: safeFrame, message: "The normal-turn Hand must remain visible without clipping.")
        assertElement(maritimePosition, isContainedIn: safeFrame, message: "The maritime exchange position must remain visible without clipping.")
        assertElement(previousMaritime, isContainedIn: safeFrame, message: "Previous exchange must remain visible without clipping.")
        assertElement(nextMaritime, isContainedIn: safeFrame, message: "Next exchange must remain visible without clipping.")
        XCTAssertTrue(firstExchange.label.contains("Give"))
        XCTAssertTrue(firstExchange.label.contains("for"))
        XCTAssertEqual(confirmMaritime.value as? String, firstExchange.label)
        XCTAssertFalse(previousMaritime.isEnabled)
        XCTAssertTrue(nextMaritime.isEnabled)
        let firstConfirmedExchange = String(describing: confirmMaritime.value)
        nextMaritime.tap()
        XCTAssertTrue(
            waitForValueChange(
                of: confirmMaritime,
                from: firstConfirmedExchange,
                timeout: 4
            ),
            "Paging forward must update the exchange confirmed by the production action."
        )
        XCTAssertTrue(previousMaritime.isEnabled)
        XCTAssertEqual(maritimePosition.label, "Exchange 2 of 20")
        assertFrame(
            of: maritimeHandSpread,
            matches: normalHandSpreadFrame,
            message: "Maritime trade must preserve the normal-turn Hand frame."
        )
        assertFrame(of: board, matches: fixedBoardFrame, message: "Maritime paging must not move the board.")
    }

    func testPhysicalTradeCorrectionLiveRoutes() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        activateUXLabQuickState(
            title: "Pending",
            identifier: "uls.uxLab.cleanShot.pendingTrade"
        )

        let pendingTrade = turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"])
        XCTAssertTrue(pendingTrade.waitForExistence(timeout: 8))
        pendingTrade.tap()

        let pendingSurface = turnElement(identifier: "uls.turn.tradeSurface", labels: [])
        let replaceOffer = messages.buttons["Replace Offer"].firstMatch
        XCTAssertTrue(pendingSurface.waitForExistence(timeout: 4))
        assertMinimumTarget(
            replaceOffer,
            message: "The production pending route must retain a 44-point Replace Offer target."
        )

        restoreUXLabChrome()
        loadNotPrimaryOfferSlice()
        let incomingTrade = turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"])
        XCTAssertTrue(incomingTrade.waitForExistence(timeout: 8))
        incomingTrade.tap()

        let incomingSurface = turnElement(identifier: "uls.turn.tradeSurface", labels: [])
        let counter = messages.buttons["Counter"].firstMatch
        XCTAssertTrue(incomingSurface.waitForExistence(timeout: 4))
        assertMinimumTarget(
            messages.buttons["Accept"].firstMatch,
            message: "The production incoming route must retain a 44-point Accept target."
        )
        assertMinimumTarget(
            messages.buttons["Decline"].firstMatch,
            message: "The production incoming route must retain a 44-point Decline target."
        )
        assertMinimumTarget(
            counter,
            message: "The production incoming route must retain a 44-point Counter target."
        )

        counter.tap()
        XCTAssertTrue(
            messages.staticTexts["Counter Trade"].firstMatch.waitForExistence(timeout: 4),
            "Counter must enter the same production Give/Get composer."
        )
        assertMinimumTarget(
            messages.buttons["Add Wood to Give"].firstMatch,
            message: "Counter must reuse the production Give card controls."
        )

        messages.buttons["Close trade"].firstMatch.tap()
        restoreUXLabChrome()
    }

    func testApprovedTableSeven() throws { try testWoodCornerTabsSevenReview() }
    func testApprovedTablePhaseContinuity() throws { try testWoodCornerTabsSharedTablePhaseContinuity() }
    func testApprovedTableBuildReference() throws { try testPersistentHandAvailableBuildPreview() }
    func testApprovedTableRecipients() throws { try testWoodCornerTabsTradeRecipientsReview() }
    func testApprovedTableIncomingCounter() throws { try testWoodCornerTabsIncomingCounterReview() }

    func testWoodCornerTabsSevenReview() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Pending discard")
        hideUXLabChromeWithoutChangingFixture()
        XCTAssertTrue(turnElement(identifier: "uls.preview.cornerSeats", labels: []).exists)
        XCTAssertTrue(messages.buttons["uls.tabletop.bankRack"].exists)
        XCTAssertFalse(messages.buttons["uls.turnObject.endTurn"].exists)
        XCTAssertFalse(messages.buttons["uls.turnObject.build"].exists)
        let before = gameplayActionEvidenceValue()
        let progress = turnElement(identifier: "uls.discard.progress", labels: [])
        let submit = messages.buttons["uls.discard.submit"].firstMatch
        XCTAssertEqual(turnElement(identifier: "uls.turn.status", labels: []).label, "Discard Cards, Choose exactly 5 cards")
        XCTAssertEqual(progress.value as? String, "0 of 5 selected")
        XCTAssertFalse(submit.isEnabled)
        let wood = messages.buttons["uls.discard.hand.wood"].firstMatch
        let brick = messages.buttons["uls.discard.hand.brick"].firstMatch
        for _ in 0..<3 { wood.tap() }
        for _ in 0..<2 { brick.tap() }
        XCTAssertEqual(progress.value as? String, "5 of 5 selected")
        XCTAssertTrue(submit.isEnabled)
        XCTAssertTrue(submit.isHittable)
        XCTAssertGreaterThanOrEqual(submit.frame.minY,
            messages.buttons["uls.discard.selection.wood"].firstMatch.frame.maxY)
        let shell = turnElement(identifier: "uls.tabletop.shell", labels: [])
        let localSeat = turnElement(identifier: "uls.preview.cornerSeat.host", labels: [])
        XCTAssertGreaterThanOrEqual(wood.frame.minY, localSeat.frame.maxY + 4)
        XCTAssertGreaterThanOrEqual(wood.frame.width, 44)
        XCTAssertGreaterThanOrEqual(wood.frame.height, 44)
        XCTAssertLessThanOrEqual(submit.frame.maxY, shell.frame.maxY - 12)
        let costs = messages.buttons["uls.buildCosts.open"].firstMatch
        XCTAssertTrue(costs.isHittable)
        XCTAssertGreaterThanOrEqual(costs.frame.height, 44)
        let discardBoard = turnElement(identifier: "uls.tabletop.board", labels: [])
        let discardFrame = discardBoard.frame
        let discardHost = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let discardMount = boardMountIdentity(of: discardHost)
        costs.tap()
        let reference = turnElement(identifier: "uls.buildCosts.reference", labels: [])
        XCTAssertTrue(reference.waitForExistence(timeout: 5))
        for title in ["Road", "Settlement", "City"] {
            XCTAssertTrue(reference.staticTexts[title].exists)
        }
        messages.buttons["uls.purchase.close"].firstMatch.tap()
        XCTAssertTrue(reference.waitForNonExistence(timeout: 5))
        XCTAssertEqual(progress.value as? String, "5 of 5 selected")
        assertFrame(of: discardBoard, matches: discardFrame, message: "Build Costs preserves discard table")
        XCTAssertEqual(boardMountIdentity(of: discardHost), discardMount)
        XCTAssertTrue(submit.isHittable)
        attachScreenshot(named: "Seven 01 - Discard five cards")
        messages.buttons["uls.discard.selection.wood"].firstMatch.tap()
        XCTAssertEqual(progress.value as? String, "4 of 5 selected")
        XCTAssertFalse(submit.isEnabled)
        XCTAssertEqual(gameplayActionEvidenceValue(), before, "Selecting discards must not publish")

        restoreUXLabChrome()
        activateUXLabQuickState(title: "Robber Move", identifier: "uls.uxLab.cleanShot.robberMove")
        let status = turnElement(identifier: "uls.turn.status", labels: ["Move the Robber"])
        XCTAssertEqual(status.label, "Move the Robber")
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        XCTAssertTrue(board.exists)
        let boardFrame = board.frame
        XCTAssertTrue(turnElement(identifier: "uls.preview.cornerSeats", labels: []).exists)
        XCTAssertTrue(messages.buttons["uls.tabletop.bankRack"].exists)
        let hand = turnElement(identifier: "uls.preview.tableHand", labels: [])
        XCTAssertTrue(hand.exists)
        XCTAssertGreaterThanOrEqual(hand.frame.minY, board.frame.maxY - 1)
        XCTAssertFalse(messages.buttons["uls.turnObject.endTurn"].exists)
        XCTAssertFalse(messages.buttons["uls.turnObject.build"].exists)
        let moveBefore = gameplayActionEvidenceValue()
        XCTAssertTrue(costs.isHittable)
        XCTAssertEqual(costs.frame.midX, shell.frame.midX, accuracy: 1)
        XCTAssertGreaterThanOrEqual(costs.frame.width, 128)
        XCTAssertGreaterThanOrEqual(costs.frame.height, 52)
        XCTAssertGreaterThanOrEqual(costs.frame.minY, hand.frame.maxY + 16)
        XCTAssertLessThanOrEqual(costs.frame.maxY, shell.frame.maxY - 12)
        attachScreenshot(named: "Seven 02 - Move the robber")
        costs.tap()
        XCTAssertTrue(reference.waitForExistence(timeout: 5))
        for title in ["Road", "Settlement", "City"] {
            XCTAssertTrue(reference.staticTexts[title].exists)
        }
        attachScreenshot(named: "Seven 03 - Build Costs reference")
        messages.buttons["uls.purchase.close"].firstMatch.tap()
        XCTAssertTrue(reference.waitForNonExistence(timeout: 5))
        assertFrame(of: board, matches: boardFrame, message: "Build Costs preserves robber table")
        XCTAssertEqual(status.label, "Move the Robber")
        XCTAssertEqual(gameplayActionEvidenceValue(), moveBefore)

        restoreUXLabChrome()
        activateUXLabQuickState(title: "Robber Victim", identifier: "uls.uxLab.cleanShot.robberVictim")
        let victim = turnElement(identifier: "uls.turn.status", labels: ["Select a Settlement Beside the Robber"])
        XCTAssertEqual(victim.label, "Select a Settlement Beside the Robber")
        assertFrame(of: board, matches: boardFrame, message: "Robber stages preserve board geometry")
        XCTAssertTrue(turnElement(identifier: "uls.preview.cornerSeats", labels: []).exists)
        XCTAssertTrue(hand.exists)
        XCTAssertFalse(messages.buttons["uls.turnObject.endTurn"].exists)
        let victimBefore = gameplayActionEvidenceValue()
        XCTAssertTrue(costs.isHittable)
        costs.tap()
        XCTAssertTrue(reference.waitForExistence(timeout: 5))
        messages.buttons["uls.purchase.close"].firstMatch.tap()
        XCTAssertTrue(reference.waitForNonExistence(timeout: 5))
        XCTAssertEqual(victim.label, "Select a Settlement Beside the Robber")
        assertFrame(of: board, matches: boardFrame, message: "Build Costs preserves victim table")
        XCTAssertEqual(gameplayActionEvidenceValue(), victimBefore)
    }

    func testWoodCornerTabsSharedTablePhaseContinuity() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Turn after roll")
        hideUXLabChromeWithoutChangingFixture()
        XCTAssertTrue(turnElement(identifier: "uls.preview.cornerSeats", labels: []).exists)
        XCTAssertTrue(messages.buttons["uls.tabletop.bankRack"].exists)
        XCTAssertTrue(messages.buttons["uls.turnObject.endTurn"].exists)

        for (title, fixture) in [("Wait", "notPrimary.waiting"), ("Offer", "notPrimary.offer"), ("Discard Wait", "notPrimary.discard")] {
            restoreUXLabChrome()
            activateUXLabQuickState(title: title, identifier: "uls.uxLab.cleanShot.\(fixture)")
            XCTAssertTrue(turnElement(identifier: "uls.preview.cornerSeats", labels: []).exists)
            XCTAssertTrue(messages.buttons["uls.tabletop.bankRack"].exists)
            XCTAssertTrue(turnElement(identifier: "uls.preview.tableHand", labels: []).exists)
            XCTAssertFalse(messages.buttons["uls.turnObject.endTurn"].exists)
            let build = messages.buttons["uls.turnObject.build"].firstMatch
            XCTAssertFalse(build.exists && build.isEnabled)
            let before = gameplayActionEvidenceValue()
            if fixture == "notPrimary.offer" {
                let trade = messages.buttons["uls.turnObject.trade"].firstMatch
                XCTAssertTrue(trade.isEnabled)
                trade.tap()
                XCTAssertTrue(turnElement(identifier: "uls.preview.incoming.panel", labels: []).exists)
                XCTAssertTrue(turnElement(identifier: "uls.physicalTrade.persistentHandSpread", labels: []).exists)
                messages.buttons["uls.preview.incoming.close"].firstMatch.tap()
            } else {
                messages.buttons["uls.tabletop.bankRack"].firstMatch.tap()
            }
            XCTAssertEqual(gameplayActionEvidenceValue(), before)
        }

        restoreUXLabChrome()
        activateUXLabQuickState(title: "Start", identifier: "uls.uxLab.cleanShot.turnNeedsRoll")
        let beforeRoll = gameplayActionEvidenceValue()
        XCTAssertTrue(messages.buttons["uls.startTurn.roll"].exists)
        messages.buttons["uls.preRoll.map.inspect"].firstMatch.tap()
        XCTAssertTrue(turnElement(identifier: "uls.preview.cornerSeats", labels: []).exists)
        XCTAssertTrue(messages.buttons["uls.preRoll.map.return"].exists)
        XCTAssertFalse(messages.buttons["uls.turnObject.endTurn"].exists)
        XCTAssertEqual(gameplayActionEvidenceValue(), beforeRoll)
        messages.buttons["uls.preRoll.map.return"].firstMatch.tap()

        for (title, fixture) in [("Setup", "setupPlacement"), ("End", "gameOver")] {
            restoreUXLabChrome()
            activateUXLabQuickState(title: title, identifier: "uls.uxLab.cleanShot.\(fixture)")
            XCTAssertTrue(turnElement(identifier: "uls.preview.cornerSeats", labels: []).exists)
            XCTAssertTrue(turnElement(identifier: "uls.tabletop.board", labels: []).exists)
            XCTAssertFalse(messages.buttons["uls.turnObject.endTurn"].exists)
        }
    }

    func testCaptureRobberPhysicalFlow() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        activateUXLabQuickState(
            title: "Robber Move",
            identifier: "uls.uxLab.cleanShot.robberMove"
        )

        let topBar = turnElement(identifier: "uls.turn.topBar", labels: [])
        let status = turnElement(identifier: "uls.turn.status", labels: ["Move the Robber"])
        let publicRail = turnElement(identifier: "uls.turn.publicRail", labels: [])
        let boardHost = turnElement(identifier: "uls.tabletop.boardHost", labels: ["Live game board host"])
        let turnObjects = turnElement(identifier: "uls.turn.objectRail", labels: [])
        XCTAssertTrue(topBar.waitForExistence(timeout: 8))
        XCTAssertTrue(status.waitForExistence(timeout: 4))
        XCTAssertTrue(publicRail.exists)
        XCTAssertTrue(boardHost.exists)
        XCTAssertTrue(turnObjects.exists)
        XCTAssertFalse(messages.staticTexts["Tap tile"].exists)
        XCTAssertFalse(messages.descendants(matching: .any)["uls.physicalProps.componentSurface"].firstMatch.exists)
        XCTAssertFalse(messages.descendants(matching: .any)["uls.overlayShelf"].firstMatch.exists)

        let fixedTopBarFrame = topBar.frame
        let fixedPublicRailFrame = publicRail.frame
        let fixedBoardHostFrame = boardHost.frame
        let fixedTurnObjectsFrame = turnObjects.frame
        attachScreenshot(named: "Robber Physical 01 - Move Robber")

        restoreUXLabChrome()
        activateUXLabQuickState(
            title: "Robber Victim",
            identifier: "uls.uxLab.cleanShot.robberVictim"
        )

        let victimStatus = turnElement(
            identifier: "uls.turn.status",
            labels: ["Select a Settlement Beside the Robber"]
        )
        XCTAssertTrue(victimStatus.waitForExistence(timeout: 8))
        XCTAssertEqual(victimStatus.label, "Select a Settlement Beside the Robber")
        XCTAssertFalse(messages.staticTexts["Steal a Card"].exists)
        XCTAssertFalse(messages.staticTexts["Choose a marked player beside the robber."].exists)
        XCTAssertFalse(messages.descendants(matching: .any)["uls.physicalProps.componentSurface"].firstMatch.exists)
        XCTAssertFalse(messages.descendants(matching: .any)["uls.overlayShelf"].firstMatch.exists)
        assertFrame(of: topBar, matches: fixedTopBarFrame, message: "Robber prompts must share one fixed top bar.")
        assertFrame(of: publicRail, matches: fixedPublicRailFrame, message: "Robber prompts must preserve the public rail.")
        assertFrame(of: boardHost, matches: fixedBoardHostFrame, message: "Robber prompts must preserve the mounted board frame.")
        assertFrame(of: turnObjects, matches: fixedTurnObjectsFrame, message: "Robber prompts must preserve the turn-object rail.")
        attachScreenshot(named: "Robber Physical 02 - Select Adjacent Settlement")
    }

    func testPlaceSettingsOverlayCheckpoint() throws {
        openUnluckySevensExtension()

        let settings = messages.buttons["uls.lobby.gameSettings"].firstMatch
        XCTAssertTrue(settings.waitForExistence(timeout: 4))
        settings.tap()
        XCTAssertTrue(
            messages.descendants(matching: .any)["uls.settings.surface"]
                .firstMatch.waitForExistence(timeout: 4)
        )
    }

    func testSkipAnimationsPersistsWhenSettingsReopens() throws {
        openUnluckySevensExtension()

        let settings = messages.buttons["uls.lobby.gameSettings"].firstMatch
        XCTAssertTrue(settings.waitForExistence(timeout: 4))
        settings.tap()

        let toggle = messages.switches["uls.settings.skipAnimations"].firstMatch
        XCTAssertTrue(toggle.waitForExistence(timeout: 4))
        if (toggle.value as? String) != "0" {
            toggle.tap()
        }
        toggle.tap()
        XCTAssertEqual(toggle.value as? String, "1")

        messages.buttons["Done"].firstMatch.tap()
        XCTAssertTrue(settings.waitForExistence(timeout: 4))
        settings.tap()

        let reopenedToggle = messages.switches["uls.settings.skipAnimations"].firstMatch
        XCTAssertTrue(reopenedToggle.waitForExistence(timeout: 4))
        XCTAssertEqual(reopenedToggle.value as? String, "1")

        reopenedToggle.tap()
        messages.buttons["Done"].firstMatch.tap()
    }

    func testGameplaySettingsOpensOverTheLiveTable() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadTurnGameplaySlice()
        collapseUXLabPanelIfExpanded()

        let settings = turnElement(identifier: "", labels: ["Settings"])
        XCTAssertTrue(settings.waitForExistence(timeout: 4))
        settings.tap()

        XCTAssertTrue(
            messages.descendants(matching: .any)["uls.settings.surface"]
                .firstMatch.waitForExistence(timeout: 4)
        )
        XCTAssertTrue(messages.descendants(matching: .any)["uls.tabletop.board"].firstMatch.exists)

        messages.buttons["Done"].firstMatch.tap()
        XCTAssertTrue(turnElement(identifier: "uls.tabletop.board", labels: []).waitForExistence(timeout: 4))
    }

    func testAdvancePreparedMessagesToSettingsOverlay() throws {
        let appRow = messages.staticTexts["Unlucky Sevens"].firstMatch
        XCTAssertTrue(appRow.waitForExistence(timeout: 4))
        appRow.tap()

        let settings = messages.buttons["uls.lobby.gameSettings"].firstMatch
        XCTAssertTrue(settings.waitForExistence(timeout: 4))
        settings.tap()
        XCTAssertTrue(
            messages.descendants(matching: .any)["uls.settings.surface"]
                .firstMatch.waitForExistence(timeout: 4)
        )
    }

    func testAdvanceSettingsOverlayToCleanIntroOverlay() throws {
        let done = messages.buttons["Done"].firstMatch
        XCTAssertTrue(done.waitForExistence(timeout: 4))
        done.tap()

        openUXLabPanel()
        activateUXLabNestedQuickState(
            title: "Invitation",
            identifier: "uls.uxLab.cleanShot.lobbyInvite"
        )
        XCTAssertTrue(waitForInviteSlice(timeout: 8))

        messages.buttons["uls.lobby.gameSettings"].firstMatch.tap()
        XCTAssertTrue(
            messages.descendants(matching: .any)["uls.settings.surface"]
                .firstMatch.waitForExistence(timeout: 4)
        )
    }

    private func restoreUXLabChrome() {
        let restore = messages.buttons["uls.uxLab.restoreChrome"].firstMatch
        XCTAssertTrue(restore.waitForExistence(timeout: 4))
        restore.tap()
    }

    private func currentGameInformationEntry() -> XCUIElement {
        let entry = messages.buttons["uls.settings.gameInformation"].firstMatch
        if !entry.exists {
            let settings = messages.buttons["Settings"].firstMatch
            if waitForHittable(settings, timeout: 4) { settings.tap() }
        }
        _ = entry.waitForExistence(timeout: 4)
        return entry
    }

    private func openCurrentGameLifecycleMenu() -> XCUIElement {
        let gameInfo = currentGameInformationEntry()
        XCTAssertTrue(gameInfo.waitForExistence(timeout: 8))
        XCTAssertTrue(waitForHittable(gameInfo, timeout: 4))
        tapCurrentFrame(of: gameInfo)

        let gameInfoSurface = messages.descendants(matching: .any)["uls.turn.gameInfo"].firstMatch
        XCTAssertTrue(gameInfoSurface.waitForExistence(timeout: 4))
        let lifecycleMenu = messages.buttons["uls.gameInfo.lifecycleActions"].firstMatch
        XCTAssertTrue(
            lifecycleMenu.waitForExistence(timeout: 4),
            "Current Game Information must keep lifecycle actions discoverable."
        )
        return lifecycleMenu
    }

    private func activateDirectCleanState(identifier: String, label: String) {
        let button = firstExistingElement(
            [
                messages.buttons[identifier].firstMatch,
                messages.buttons[label].firstMatch,
                messages.descendants(matching: .any)[identifier].firstMatch,
                messages.descendants(matching: .any)[label].firstMatch,
            ],
            timeout: 4
        )
        XCTAssertTrue(button.waitForExistence(timeout: 4))
        tapCurrentFrame(of: button)
        if !button.waitForNonExistence(timeout: 2) {
            let currentButton = firstExistingElement(
                [
                    messages.buttons[identifier].firstMatch,
                    messages.buttons[label].firstMatch,
                    messages.descendants(matching: .any)[identifier].firstMatch,
                    messages.descendants(matching: .any)[label].firstMatch,
                ],
                timeout: 2
            )
            XCTAssertTrue(currentButton.waitForExistence(timeout: 2))
            tapCurrentFrame(of: currentButton)
            XCTAssertTrue(
                currentButton.waitForNonExistence(timeout: 4),
                "The direct UX Lab state control must disappear after activating \(label)."
            )
        }
    }

    private func tapCurrentFrame(of element: XCUIElement) {
        guard element.exists else {
            XCTFail("Cannot coordinate-tap an element that does not exist.")
            return
        }
        let frame = element.frame
        guard !frame.isNull,
              !frame.isInfinite,
              frame.width > 0,
              frame.height > 0,
              frame.intersects(messages.frame)
        else {
            XCTFail("Cannot coordinate-tap an invalid or offscreen frame: \(frame).")
            return
        }
        messages.coordinate(withNormalizedOffset: .zero)
            .withOffset(CGVector(dx: frame.midX, dy: frame.midY))
            .tap()
    }

    func testGatheredBuildSupplyPreview() throws {
        openCanonicalPostRollActionFixture()
        let hand = messages.buttons["uls.physicalProps.hand"].firstMatch
        if hand.isSelected { hand.tap() }
        let open = messages.buttons["uls.gatheredSupply.open"].firstMatch
        let close = messages.buttons["uls.gatheredSupply.close"].firstMatch
        let road = messages.buttons["uls.gatheredSupply.buildRoad"].firstMatch
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        XCTAssertTrue(open.waitForExistence(timeout: 8))
        XCTAssertTrue(open.isHittable)
        XCTAssertGreaterThanOrEqual(open.frame.width, 44)
        XCTAssertGreaterThanOrEqual(open.frame.height, 44)
        let boardFrame = board.frame
        let handFrame = hand.frame
        let before = gameplayActionEvidenceValue()
        open.tap()
        XCTAssertTrue(close.waitForExistence(timeout: 5))
        XCTAssertTrue(waitForHittable(road, timeout: 3), road.debugDescription)
        XCTAssertGreaterThanOrEqual(close.frame.width, 44)
        XCTAssertGreaterThanOrEqual(close.frame.height, 44)
        XCTAssertGreaterThan(close.frame.minY, boardFrame.maxY)
        XCTAssertLessThan(close.frame.maxY, hand.frame.minY)
        assertFrame(of: board, matches: boardFrame, message: "The spread must not move the board.")
        assertFrame(of: hand, matches: handFrame, message: "The utility rail must remain fixed.")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        close.tap()
        XCTAssertTrue(open.waitForExistence(timeout: 5))
        XCTAssertTrue(road.waitForNonExistence(timeout: 3))
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        hand.tap()
        XCTAssertTrue(open.waitForNonExistence(timeout: 3))
        XCTAssertTrue(hand.isSelected)
        hand.tap()
        XCTAssertTrue(open.waitForExistence(timeout: 5))

        // The final three attachments also bound the clean native motion clip.
        attachScreenshot(named: "Gathered Supply 1 - Together")
        Thread.sleep(forTimeInterval: 1)
        open.tap()
        XCTAssertTrue(close.waitForExistence(timeout: 5))
        attachScreenshot(named: "Gathered Supply 2 - Spread")
        Thread.sleep(forTimeInterval: 1)
        close.tap()
        XCTAssertTrue(open.waitForExistence(timeout: 5))
        attachScreenshot(named: "Gathered Supply 3 - Together Again")
        Thread.sleep(forTimeInterval: 1)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testBuildSupplyRackPreview() throws {
        openCanonicalPostRollActionFixture()
        let build = messages.buttons["uls.turnObject.build"].firstMatch
        let hand = messages.buttons["uls.physicalProps.hand"].firstMatch
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let road = messages.buttons["uls.physicalProps.build.buildRoad"].firstMatch
        let wood = messages.descendants(matching: .any)["uls.physicalProps.handCard.wood"].firstMatch
        XCTAssertTrue(build.waitForExistence(timeout: 8))
        XCTAssertTrue(wood.waitForExistence(timeout: 5), "The full rack must coexist with the visible hand.")
        XCTAssertTrue(hand.isSelected)
        XCTAssertTrue(build.isHittable)
        XCTAssertGreaterThanOrEqual(build.frame.width, 44)
        XCTAssertGreaterThanOrEqual(build.frame.height, 44)
        XCTAssertLessThanOrEqual(build.frame.width, 79.5)
        let boardFrame = board.frame
        let handFrame = hand.frame
        let before = gameplayActionEvidenceValue()
        attachScreenshot(named: "Supply Rack 1 - Hand and full rack")
        build.tap()
        XCTAssertTrue(road.waitForExistence(timeout: 5))
        XCTAssertEqual(build.label, "Put away pieces")
        assertFrame(of: board, matches: boardFrame, message: "The rack must preserve the playable board.")
        assertFrame(of: hand, matches: handFrame, message: "The rack must preserve Hand's original slot.")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        attachScreenshot(named: "Supply Rack 2 - Open and empty rack")
        build.tap()
        XCTAssertTrue(road.waitForNonExistence(timeout: 5))
        XCTAssertEqual(build.label, "Build")
        hand.tap()
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        XCTAssertTrue(hand.isSelected)
        assertFrame(of: board, matches: boardFrame, message: "Returning to Hand must preserve the board.")
        assertFrame(of: hand, matches: handFrame, message: "Returning to Hand must preserve its slot.")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testPlayerSeatsPreview() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Available builds")
        hideUXLabChromeWithoutChangingFixture()
        let roster = turnElement(identifier: "uls.preview.seat.host", labels: [])
        let maya = turnElement(identifier: "uls.preview.seat.alice", labels: [])
        let theo = turnElement(identifier: "uls.preview.seat.ben", labels: [])
        let wood = messages.descendants(matching: .any)["uls.physicalProps.handCard.wood"].firstMatch
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let build = messages.buttons["uls.turnObject.build"].firstMatch
        let trade = messages.buttons["uls.turnObject.trade"].firstMatch
        let costs = messages.buttons["uls.buildCosts.open"].firstMatch
        let end = messages.buttons["uls.turnObject.endTurn"].firstMatch
        XCTAssertTrue(roster.waitForExistence(timeout: 8))
        let boardFrame = board.frame
        let rosterFrame = roster.frame
        let panel = turnElement(identifier: "uls.preview.rosterPanel", labels: [])
        let panelFrame = panel.frame
        let handFrame = wood.frame
        let before = gameplayActionEvidenceValue()
        XCTAssertFalse(messages.buttons["uls.preview.players"].firstMatch.exists)
        XCTAssertTrue(wood.exists)
        for control in [build, trade, costs] {
            XCTAssertTrue(control.isHittable)
            XCTAssertGreaterThanOrEqual(control.frame.minY, wood.frame.maxY)
            XCTAssertGreaterThanOrEqual(control.frame.height, 44)
        }
        XCTAssertLessThan(end.frame.maxY, board.frame.minY)
        XCTAssertGreaterThanOrEqual(end.frame.height, 44)
        XCTAssertGreaterThanOrEqual(roster.frame.height, 44)
        XCTAssertEqual(board.frame.maxY - panel.frame.minY, 26, accuracy: 1)
        XCTAssertGreaterThan(roster.frame.maxY, board.frame.maxY)
        XCTAssertLessThanOrEqual(roster.frame.maxY, wood.frame.minY)
        let seatFrames = [roster.frame, maya.frame, theo.frame]
        let bank = turnElement(identifier: "uls.tabletop.bankRack", labels: [])
        let dev = turnElement(identifier: "uls.tabletop.devDeck", labels: [])
        XCTAssertEqual(board.frame.midX, messages.frame.midX, accuracy: 1)
        XCTAssertEqual(board.frame.midY, messages.frame.midY, accuracy: 1)
        XCTAssertEqual(board.frame.width, 362.7, accuracy: 1)
        XCTAssertEqual(board.frame.height, 438.7, accuracy: 1)
        let header = turnElement(identifier: "uls.turn.topBar", labels: [])
        for pile in [bank, dev] {
            XCTAssertTrue(pile.isHittable)
            XCTAssertGreaterThanOrEqual(pile.frame.height, 44)
            XCTAssertGreaterThanOrEqual(pile.frame.minY, header.frame.maxY)
        }
        bank.tap()
        XCTAssertTrue((bank.value as? String ?? "").contains("visible"))
        bank.tap()
        XCTAssertTrue((bank.value as? String ?? "").contains("hidden"))
        dev.tap()
        checkDeckHint("Tap again to buy")
        let geometryProof = XCTAttachment(string: "device=\(messages.frame); ocean=\(board.frame); hand=\(wood.frame); bank=\(bank.frame); dev=\(dev.frame)")
        geometryProof.name = "Device-centered ocean geometry"
        geometryProof.lifetime = .keepAlways
        add(geometryProof)
        for seat in [maya, theo] {
            XCTAssertTrue(seat.isHittable)
            XCTAssertGreaterThanOrEqual(seat.frame.height, 44)
            XCTAssertEqual(seat.frame.minY, roster.frame.minY, accuracy: 1)
            XCTAssertGreaterThan(seat.frame.minX, roster.frame.maxX)
            XCTAssertLessThanOrEqual(seat.frame.maxX, board.frame.maxX)
        }
        for (seat, summary) in [(roster, "3 VP, 11 hand, 6 dev"), (maya, "2 VP, 8 hand, 1 dev"), (theo, "2 VP, 7 hand, 0 dev")] {
            XCTAssertTrue((seat.value as? String ?? "").contains(summary))
        }
        XCTAssertTrue((roster.value as? String ?? "").contains("current turn"))
        maya.tap()
        XCTAssertTrue(messages.buttons["uls.gameInfo.close"].firstMatch.waitForExistence(timeout: 5))
        messages.buttons["uls.gameInfo.close"].firstMatch.tap()
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        end.tap()
        let endCancel = messages.buttons["uls.turn.endConfirmation.cancel"].firstMatch
        XCTAssertTrue(endCancel.waitForExistence(timeout: 5))
        endCancel.tap()
        build.tap()
        let chooser = turnElement(identifier: "uls.preview.build.chooser", labels: [])
        XCTAssertTrue(chooser.waitForExistence(timeout: 5))
        let cancel = messages.buttons["uls.preview.build.cancel"].firstMatch
        XCTAssertTrue(cancel.isHittable)
        assertFrame(of: roster, matches: rosterFrame, message: "Roster stays anchored to the lower ocean edge during choosing.")
        XCTAssertTrue(roster.isHittable)
        for (seat, frame) in zip([roster, maya, theo], seatFrames) {
            assertFrame(of: seat, matches: frame, message: "All seats stay anchored during building.")
            XCTAssertTrue(seat.isHittable)
        }
        attachScreenshot(named: "Player Panel - Build choices")
        messages.buttons["uls.preview.build.choice.buildRoad"].firstMatch.tap()
        XCTAssertTrue(chooser.waitForNonExistence(timeout: 5))
        XCTAssertNotNil(try boardTargetCoordinate(kind: "edge", timeout: 5))
        XCTAssertTrue(roster.isHittable)
        assertFrame(of: roster, matches: rosterFrame, message: "Roster remains anchored during placement.")
        cancel.tap()
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        build.tap()
        XCTAssertTrue(chooser.waitForExistence(timeout: 5))
        cancel.tap()
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        costs.tap()
        let reference = turnElement(identifier: "uls.buildCosts.reference", labels: [])
        XCTAssertTrue(reference.waitForExistence(timeout: 5))
        let referenceSettled = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
            reference.frame.maxY <= panelFrame.minY && reference.frame.minY >= bank.frame.maxY
        }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [referenceSettled], timeout: 5), .completed)
        XCTAssertGreaterThanOrEqual(reference.frame.minY, bank.frame.maxY)
        XCTAssertLessThanOrEqual(reference.frame.maxY, panelFrame.minY)
        XCTAssertLessThanOrEqual(reference.frame.maxY, wood.frame.minY)
        assertFrame(of: roster, matches: rosterFrame, message: "Reference keeps the public roster visible.")
        attachScreenshot(named: "Player Panel - Compact Build Costs")
        messages.buttons["uls.purchase.close"].firstMatch.tap()
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        assertFrame(of: board, matches: boardFrame, message: "No roster action or reference may move the board.")
        assertFrame(of: wood, matches: handFrame, message: "The gap roster must not move the hand.")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testPlayerDetailsPreview() throws {
        assertOpponentDetailsPreview(stress: false)
    }

    func testFiveOpponentDetailsPreview() throws {
        assertOpponentDetailsPreview(stress: true)
    }

    func testWoodCornerTabsPlayerDetails() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Four-player table")
        hideUXLabChromeWithoutChangingFixture()
        let local = turnElement(identifier: "uls.preview.cornerSeat.host", labels: [])
        let maya = turnElement(identifier: "uls.preview.cornerSeat.alice", labels: [])
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let hand = turnElement(identifier: "uls.physicalProps.handCard.wood", labels: [])
        XCTAssertTrue(local.waitForExistence(timeout: 8))
        let boardFrame = board.frame
        let handFrame = hand.frame
        let mount = boardMountIdentity(of: host)
        let before = gameplayActionEvidenceValue()
        for id in ["host", "alice", "ben", "jules", "preview-five", "preview-six"] {
            let seat = turnElement(identifier: "uls.preview.cornerSeat.\(id)", labels: [])
            XCTAssertTrue(seat.isHittable)
            XCTAssertEqual(seat.frame.width, 112, accuracy: 0.5)
            XCTAssertGreaterThanOrEqual(seat.frame.height, 44 - 0.001)
        }
        attachScreenshot(named: "Player details - Compact six-seat table")
        local.tap()
        assertPlayerDetailsContents(local: true)
        attachScreenshot(named: "Player details - Your score and cards")
        messages.buttons["uls.playerDetails.close"].firstMatch.tap()
        XCTAssertTrue(turnElement(identifier: "uls.playerDetails", labels: []).waitForNonExistence(timeout: 5))
        XCTAssertTrue(local.isHittable)
        maya.tap()
        assertPlayerDetailsContents(local: false)
        attachScreenshot(named: "Player details - Opponent public information")
        messages.buttons["uls.playerDetails.close"].firstMatch.tap()
        XCTAssertTrue(turnElement(identifier: "uls.playerDetails", labels: []).waitForNonExistence(timeout: 5))
        assertFrame(of: board, matches: boardFrame, message: "Detail taps preserve the ocean")
        assertFrame(of: hand, matches: handFrame, message: "Detail taps preserve the hand")
        XCTAssertEqual(boardMountIdentity(of: host), mount)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testPlayedCardsAccessibilityLayout() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Four-player table")
        hideUXLabChromeWithoutChangingFixture()
        let initial = gameplayActionEvidenceValue()
        turnElement(identifier: "uls.preview.cornerSeat.host", labels: []).tap()
        let close = messages.buttons["uls.playerDetails.close"].firstMatch
        XCTAssertTrue(waitForHittable(close, timeout: 5))
        let monopoly = turnElement(identifier: "uls.playerDetails.card.monopoly", labels: [])
        let knight = turnElement(identifier: "uls.playerDetails.card.knight", labels: [])
        XCTAssertTrue(monopoly.waitForExistence(timeout: 5))
        XCTAssertGreaterThan(monopoly.frame.minX, knight.frame.maxX)
        XCTAssertEqual(monopoly.frame.minY, knight.frame.minY, accuracy: 1)
        XCTAssertEqual(monopoly.frame.height, knight.frame.height, accuracy: 1)
        XCTAssertTrue(knight.label.contains("2 played"))
        let scroll = messages.scrollViews["uls.playerDetails.scroll"].firstMatch
        XCTAssertTrue(scroll.waitForExistence(timeout: 5))
        assertElement(monopoly, isContainedIn: scroll.frame, message: "Monopoly fits the first row")
        attachScreenshot(named: "Accessible played cards")
        let victory = messages.descendants(matching: .any)["uls.playerDetails.card.victoryPoint"].firstMatch
        scroll.swipeUp()
        XCTAssertTrue(victory.waitForExistence(timeout: 5))
        assertElement(victory, isContainedIn: scroll.frame, message: "The last card is reachable")
        attachScreenshot(named: "Accessible played cards after scroll")
        close.tap()
        XCTAssertTrue(close.waitForNonExistence(timeout: 5))
        XCTAssertEqual(gameplayActionEvidenceValue(), initial)
    }

    func testDifferentiateOwnershipTargets() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Target contrast")
        hideUXLabChromeWithoutChangingFixture()
        let before = gameplayActionEvidenceValue()
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        XCTAssertTrue(host.label.contains("2 · Alex"))
        XCTAssertTrue(host.label.contains("3 · Alex"))
        XCTAssertTrue(host.label.contains("road"))
        chooseBuildAction(identifier: "uls.physicalProps.build.buildRoad")
        let target = try XCTUnwrap(boardTargetCoordinate(kind: "edge", timeout: 5))
        attachScreenshot(named: "Legal roads without color")
        tapBoardTarget(target)
        attachScreenshot(named: "Selected road without color")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testOwnershipCuePreview() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Ownership cues")
        hideUXLabChromeWithoutChangingFixture()
        let initial = gameplayActionEvidenceValue()
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let mount = boardMountIdentity(of: host)
        func verifyMarks(_ enabled: Bool) {
            for (id, symbol) in zip(["host", "alice", "ben", "jules"], ["circle", "triangle", "square", "cross"]) {
                let seat = turnElement(identifier: "uls.preview.cornerSeat." + id, labels: [])
                XCTAssertTrue(waitForHittable(seat, timeout: 5))
                XCTAssertEqual((seat.value as? String)?.contains(symbol + " pieces"), enabled)
            }
            XCTAssertEqual(boardMountIdentity(of: host), mount)
            XCTAssertEqual(gameplayActionEvidenceValue(), initial)
        }
        verifyMarks(false)
        for enabled in [true, false] {
            messages.buttons["Settings"].firstMatch.tap()
            let mode = messages.switches["uls.settings.colorBlindMode"].firstMatch
            XCTAssertTrue(waitForHittable(mode, timeout: 5))
            XCTAssertEqual(mode.value as? String, enabled ? "0" : "1")
            mode.tap()
            XCTAssertEqual(mode.value as? String, enabled ? "1" : "0")
            if enabled { attachScreenshot(named: "Color Blind Mode in Settings") }
            messages.buttons["Done"].firstMatch.tap()
            XCTAssertTrue(mode.waitForNonExistence(timeout: 5))
            verifyMarks(enabled)
            attachScreenshot(named: enabled ? "Symbols enabled" : "Symbols disabled")
        }
    }

    func testPlayerDetailsProductionRoster() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Four-player table")
        hideUXLabChromeWithoutChangingFixture()
        XCTAssertTrue(turnElement(identifier: "uls.preview.cornerSeat.host", labels: []).exists)
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let boardFrame = board.frame
        let mount = boardMountIdentity(of: host)
        let before = gameplayActionEvidenceValue()
        currentGameInformationEntry().tap()
        for id in ["host", "alice"] {
            let row = turnElement(identifier: "uls.gameInfo.player.\(id)", labels: [])
            XCTAssertTrue(row.waitForExistence(timeout: 5))
            XCTAssertTrue(row.isHittable)
            XCTAssertGreaterThanOrEqual(row.frame.height, 44 - 0.001)
            row.tap()
            assertPlayerDetailsContents(local: id == "host")
            if id == "host" { attachScreenshot(named: "Player details - No unearned award titles") }
            messages.buttons["uls.playerDetails.close"].firstMatch.tap()
            XCTAssertTrue(row.waitForExistence(timeout: 5), "Closing returns to the Players list")
        }
        messages.buttons["uls.gameInfo.close"].firstMatch.tap()
        XCTAssertTrue(turnElement(identifier: "uls.turn.gameInfo", labels: []).waitForNonExistence(timeout: 5))
        assertFrame(of: board, matches: boardFrame, message: "Production player details preserve the ocean")
        XCTAssertEqual(boardMountIdentity(of: host), mount)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    private func assertPlayerDetailsContents(local: Bool) {
        let close = messages.buttons["uls.playerDetails.close"].firstMatch
        XCTAssertTrue(close.waitForExistence(timeout: 5))
        let sheet = turnElement(identifier: "uls.playerDetails", labels: [])
        let score = turnElement(identifier: "uls.playerDetails.score", labels: [])
        XCTAssertEqual(score.value as? String, local ? "5 VP, 3 shown, 2 hidden" : "2 VP, shown points")
        let held = turnElement(identifier: "uls.playerDetails.heldCards", labels: [])
        XCTAssertEqual(held.value as? String, local ? "11 resource cards, 6 development cards" : "8 resource cards, 1 development card")
        for kind in ["knight", "monopoly", "yearOfPlenty", "roadBuilding", "victoryPoint"] {
            let card = turnElement(identifier: "uls.playerDetails.card.\(kind)", labels: [])
            XCTAssertTrue(card.exists)
            assertElement(card, isContainedIn: sheet.frame, message: "All played-card categories fit in the sheet")
        }
        XCTAssertTrue(turnElement(identifier: "uls.playerDetails.card.knight", labels: []).label.contains(local ? "2 played" : "1 played"))
        for name in ["Longest Road", "Largest Army"] {
            XCTAssertFalse(turnElement(identifier: "uls.playerDetails.\(name)", labels: []).exists,
                           "Players without an award do not display its title")
        }
        let winRate = turnElement(identifier: "uls.playerDetails.winRate", labels: [])
        XCTAssertTrue(winRate.exists)
        assertElement(winRate, isContainedIn: sheet.frame, message: "Saved-record statistics fit in the sheet")
        XCTAssertGreaterThanOrEqual(close.frame.height, 44 - 0.001)
        XCTAssertGreaterThanOrEqual(sheet.frame.minY, 0)
        XCTAssertLessThanOrEqual(sheet.frame.maxY, messages.frame.maxY)
    }

    func testWoodCornerTabsTradeComposerReview() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Four-player table")
        hideUXLabChromeWithoutChangingFixture()
        let before = gameplayActionEvidenceValue()
        let trade = turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"])
        XCTAssertTrue(trade.waitForExistence(timeout: 8))
        trade.tap()
        let playerTrade = messages.buttons["Player Trade"].firstMatch
        XCTAssertTrue(playerTrade.waitForExistence(timeout: 5))
        attachScreenshot(named: "Trading 01 - Choose a trade")
        playerTrade.tap()
        let giveWood = messages.buttons["Add Wood to Give"].firstMatch
        XCTAssertTrue(giveWood.waitForExistence(timeout: 5))
        giveWood.tap()
        messages.buttons["Add Brick to Get"].firstMatch.tap()
        XCTAssertTrue(messages.buttons["Choose Players"].firstMatch.isEnabled)
        attachScreenshot(named: "Trading 02 - Give and get")
        XCTAssertEqual(gameplayActionEvidenceValue(), before, "Drafting must not publish an offer")
    }

    func testWoodCornerTabsTradeRecipientsReview() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Four-player table")
        hideUXLabChromeWithoutChangingFixture()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let boardHost = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let boardFrame = board.frame
        let mount = boardMountIdentity(of: boardHost)
        let before = gameplayActionEvidenceValue()
        turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"]).tap()
        messages.buttons["Player Trade"].firstMatch.tap()
        let wood = messages.buttons["Add Wood to Give"].firstMatch
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        wood.tap()
        messages.buttons["Add Brick to Get"].firstMatch.tap()
        let woodValue = wood.value as? String
        let brickValue = messages.buttons["Add Brick to Get"].firstMatch.value as? String
        let hand = turnElement(identifier: "uls.physicalTrade.persistentHandSpread", labels: [])
        XCTAssertTrue(hand.waitForExistence(timeout: 5))
        let handFrame = hand.frame
        let composer = turnElement(identifier: "uls.physicalTrade.composerPanel", labels: [])
        XCTAssertLessThanOrEqual(composer.frame.maxY, handFrame.minY)
        attachScreenshot(named: "Trading - Composer with hand and dimmed table")
        messages.buttons["Choose Players"].firstMatch.tap()
        let send = turnElement(identifier: "uls.physicalTrade.sendOffer", labels: [])
        XCTAssertTrue(send.waitForExistence(timeout: 5))
        XCTAssertFalse(send.isEnabled)
        let maya = messages.buttons["uls.physicalTrade.recipient.alice"].firstMatch
        let theo = messages.buttons["uls.physicalTrade.recipient.ben"].firstMatch
        maya.tap()
        theo.tap()
        XCTAssertTrue(send.isEnabled)
        for player in [maya, theo] {
            XCTAssertTrue((player.value as? String)?.hasSuffix(", selected") == true)
        }
        let recipients = turnElement(identifier: "uls.physicalTrade.recipientOverlay", labels: [])
        XCTAssertLessThanOrEqual(recipients.frame.maxY, handFrame.minY)
        assertFrame(of: hand, matches: handFrame, message: "Hand stays in place during recipient selection")
        attachScreenshot(named: "Trading - Choose Players with Maya and Theo selected")
        messages.buttons["uls.physicalTrade.editCards"].firstMatch.tap()
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        XCTAssertEqual(wood.value as? String, woodValue)
        XCTAssertEqual(messages.buttons["Add Brick to Get"].firstMatch.value as? String, brickValue)
        messages.buttons["uls.physicalTrade.chooseRecipients"].firstMatch.tap()
        XCTAssertTrue(send.waitForExistence(timeout: 5))
        for player in [maya, theo] {
            XCTAssertTrue((player.value as? String)?.hasSuffix(", selected") == true)
        }
        turnElement(identifier: "uls.physicalTrade.recipientCancel", labels: []).tap()
        XCTAssertTrue(send.waitForNonExistence(timeout: 5))
        assertFrame(of: board, matches: boardFrame, message: "Trade overlay preserves board geometry")
        XCTAssertEqual(boardMountIdentity(of: boardHost), mount)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testWoodCornerTabsBankTradeReview() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Turn after roll")
        hideUXLabChromeWithoutChangingFixture()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let boardHost = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let boardFrame = board.frame
        let mount = boardMountIdentity(of: boardHost)
        let before = gameplayActionEvidenceValue()
        turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"]).tap()
        let bankTrade = messages.buttons["Bank or Port"].firstMatch
        XCTAssertTrue(bankTrade.waitForExistence(timeout: 5))
        XCTAssertTrue(bankTrade.isEnabled)
        bankTrade.tap()
        let confirm = turnElement(identifier: "uls.physicalTrade.confirmMaritime", labels: [])
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        XCTAssertTrue(confirm.isEnabled)
        XCTAssertTrue(confirm.isHittable)
        let firstExchange = confirm.value as? String
        let position = turnElement(identifier: "uls.physicalTrade.maritimePosition", labels: [])
        let firstPosition = position.label
        let previous = messages.buttons["uls.physicalTrade.previousMaritime"].firstMatch
        let next = messages.buttons["uls.physicalTrade.nextMaritime"].firstMatch
        XCTAssertFalse(previous.isEnabled)
        XCTAssertTrue(next.isEnabled)
        let panel = turnElement(identifier: "uls.physicalTrade.maritimePanel", labels: [])
        let hand = turnElement(identifier: "uls.physicalTrade.persistentHandSpread", labels: [])
        XCTAssertTrue(hand.exists)
        XCTAssertLessThanOrEqual(panel.frame.maxY, hand.frame.minY)
        attachScreenshot(named: "Bank or Port - First exchange")
        next.tap()
        XCTAssertTrue(previous.isEnabled)
        XCTAssertNotEqual(position.label, firstPosition)
        XCTAssertNotEqual(confirm.value as? String, firstExchange)
        XCTAssertTrue(confirm.isHittable)
        attachScreenshot(named: "Bank or Port - Next exchange")
        previous.tap()
        XCTAssertEqual(confirm.value as? String, firstExchange)
        messages.buttons["uls.physicalTrade.maritimeClose"].firstMatch.tap()
        XCTAssertTrue(confirm.waitForNonExistence(timeout: 5))
        assertFrame(of: board, matches: boardFrame, message: "Bank trade preserves ocean geometry")
        XCTAssertEqual(boardMountIdentity(of: boardHost), mount)
        XCTAssertEqual(gameplayActionEvidenceValue(), before, "Inspecting exchanges must not publish")
    }

    func testWoodCornerTabsIncomingCounterReview() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Trade offer received")
        hideUXLabChromeWithoutChangingFixture()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let boardHost = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let boardFrame = board.frame
        let mount = boardMountIdentity(of: boardHost)
        let before = gameplayActionEvidenceValue()
        let trade = turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"])
        trade.tap()
        let incoming = turnElement(identifier: "uls.preview.incoming.panel", labels: [])
        XCTAssertTrue(incoming.waitForExistence(timeout: 5))
        XCTAssertEqual(turnElement(identifier: "uls.preview.incoming.give", labels: []).value as? String, "1 Ore")
        XCTAssertEqual(turnElement(identifier: "uls.preview.incoming.get", labels: []).value as? String, "2 Sheep")
        for title in ["Accept", "Decline", "Counter"] {
            let action = messages.buttons[title].firstMatch
            XCTAssertTrue(action.isHittable)
            XCTAssertTrue(action.isEnabled)
            XCTAssertGreaterThanOrEqual(action.frame.height, 44 - 0.001)
        }
        let hand = turnElement(identifier: "uls.physicalTrade.persistentHandSpread", labels: [])
        XCTAssertTrue(hand.exists)
        let handFrame = hand.frame
        XCTAssertEqual(hand.value as? String, "Wood 5, Brick 5, Sheep 5, Wheat 5, Ore 5")
        XCTAssertLessThanOrEqual(incoming.frame.maxY, handFrame.minY)
        attachScreenshot(named: "Incoming trade - You give and you get")
        messages.buttons["Counter"].firstMatch.tap()
        let addWood = messages.buttons["Add Wood to Give"].firstMatch
        XCTAssertTrue(addWood.waitForExistence(timeout: 5))
        addWood.tap()
        messages.buttons["Add Brick to Get"].firstMatch.tap()
        let giveValue = addWood.value as? String
        let getValue = messages.buttons["Add Brick to Get"].firstMatch.value as? String
        let composer = turnElement(identifier: "uls.physicalTrade.composerPanel", labels: [])
        XCTAssertLessThanOrEqual(composer.frame.maxY, hand.frame.minY)
        assertFrame(of: hand, matches: handFrame, message: "Counter keeps the dimmed hand in place")
        attachScreenshot(named: "Counter trade - Edit the exchange")
        messages.buttons["uls.physicalTrade.chooseRecipients"].firstMatch.tap()
        let send = turnElement(identifier: "uls.physicalTrade.sendOffer", labels: [])
        XCTAssertTrue(send.waitForExistence(timeout: 5))
        XCTAssertEqual(send.label, "Send Counter")
        XCTAssertTrue(send.isEnabled)
        let maya = messages.buttons["uls.physicalTrade.recipient.alice"].firstMatch
        XCTAssertTrue(maya.exists)
        XCTAssertTrue((maya.value as? String)?.hasSuffix(", selected") == true)
        XCTAssertFalse(messages.buttons["uls.physicalTrade.recipient.ben"].exists)
        let review = turnElement(identifier: "uls.physicalTrade.recipientOverlay", labels: [])
        XCTAssertLessThanOrEqual(review.frame.maxY, hand.frame.minY)
        XCTAssertEqual(turnElement(identifier: "uls.preview.counterReview.give", labels: []).value as? String, "1 Wood")
        XCTAssertEqual(turnElement(identifier: "uls.preview.counterReview.get", labels: []).value as? String, "1 Brick")
        XCTAssertTrue(send.isHittable)
        attachScreenshot(named: "Counter trade - Review for original sender")
        messages.buttons["uls.physicalTrade.editCards"].firstMatch.tap()
        XCTAssertTrue(addWood.waitForExistence(timeout: 5))
        XCTAssertEqual(addWood.value as? String, giveValue)
        XCTAssertEqual(messages.buttons["Add Brick to Get"].firstMatch.value as? String, getValue)
        addWood.tap()
        messages.buttons["uls.physicalTrade.chooseRecipients"].firstMatch.tap()
        XCTAssertEqual(turnElement(identifier: "uls.preview.counterReview.give", labels: []).value as? String, "2 Wood")
        XCTAssertEqual(turnElement(identifier: "uls.preview.counterReview.get", labels: []).value as? String, "1 Brick")
        messages.buttons["uls.physicalTrade.recipientClose"].firstMatch.tap()
        XCTAssertTrue(addWood.waitForNonExistence(timeout: 5))
        trade.tap()
        XCTAssertTrue(incoming.waitForExistence(timeout: 5))
        messages.buttons["uls.preview.incoming.close"].firstMatch.tap()
        XCTAssertTrue(incoming.waitForNonExistence(timeout: 5))
        assertFrame(of: board, matches: boardFrame, message: "Incoming/counter review preserves the ocean")
        XCTAssertEqual(boardMountIdentity(of: boardHost), mount)
        XCTAssertEqual(gameplayActionEvidenceValue(), before, "Review/counter/cancel must not publish a response")
    }

    func testWoodCornerTabsIncomingTradeReview() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Trade offer received")
        hideUXLabChromeWithoutChangingFixture()
        let before = gameplayActionEvidenceValue()
        let trade = turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"])
        XCTAssertTrue(trade.waitForExistence(timeout: 8))
        trade.tap()
        for title in ["Accept", "Decline", "Counter"] {
            XCTAssertTrue(messages.buttons[title].firstMatch.waitForExistence(timeout: 5))
        }
        attachScreenshot(named: "Trading 03 - Respond to an offer")
        XCTAssertEqual(gameplayActionEvidenceValue(), before, "Reviewing must not answer the offer")
    }

    func testWoodCornerTabsLongUsernamesFour() throws { assertLongUsernameTabs(count: 4) }
    func testWoodCornerTabsLongUsernamesSix() throws { assertLongUsernameTabs(count: 6) }

    func testWoodCornerTabsScoreBadgeFour() throws { assertLongUsernameTabs(count: 4, captureDetails: false) }
    func testWoodCornerTabsScoreBadgeSix() throws { assertLongUsernameTabs(count: 6, captureDetails: false) }

    private func assertLongUsernameTabs(count: Int, captureDetails: Bool = true) {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Long username table")
        hideUXLabChromeWithoutChangingFixture()
        let local = turnElement(identifier: "uls.preview.cornerSeat.host", labels: [])
        XCTAssertTrue(local.waitForExistence(timeout: 8))
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let boardHost = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let boardFrame = board.frame
        let mount = boardMountIdentity(of: boardHost)
        let before = gameplayActionEvidenceValue()
        for (id, name, points) in [("alice", "LongestRoadEnjoyer", "2 VP"),
                                   ("ben", "DefinitelyNotTheRobber", "2 VP"),
                                   ("jules", "brick_bandit", "0 VP")] {
            let seat = turnElement(identifier: "uls.preview.cornerSeat.\(id)", labels: [])
            XCTAssertTrue(seat.isHittable)
            XCTAssertEqual(seat.label, name, "Accessible username stays complete")
            XCTAssertEqual(seat.value as? String, points)
            XCTAssertEqual(seat.frame.width, count == 6 ? 112 : 140, accuracy: 0.5)
            XCTAssertGreaterThanOrEqual(seat.frame.height, 44 - 0.001)
            assertElement(seat, isContainedIn: boardFrame, message: "Username tab stays inside ocean")
        }
        attachScreenshot(named: "Wooden usernames and score circles - \(count) players")
        if count == 6 {
            turnElement(identifier: "uls.preview.cornerSeat.alice", labels: []).tap()
            let close = messages.buttons["uls.playerDetails.close"].firstMatch
            XCTAssertTrue(close.waitForExistence(timeout: 5))
            XCTAssertTrue(messages.staticTexts["LongestRoadEnjoyer"].firstMatch.exists)
            if captureDetails { attachScreenshot(named: "Long usernames - Tapped player") }
            close.tap()
            XCTAssertTrue(local.isHittable)
        }
        assertFrame(of: board, matches: boardFrame, message: "Username taps preserve ocean")
        XCTAssertEqual(boardMountIdentity(of: boardHost), mount)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testWoodCornerTabsThreePlayers() throws { assertWoodCornerTabs(count: 3) }
    func testWoodCornerTabsFourPlayers() throws { assertWoodCornerTabs(count: 4) }
    func testWoodCornerTabsFivePlayers() throws { assertWoodCornerTabs(count: 5) }
    func testWoodCornerTabsSixPlayers() throws { assertWoodCornerTabs(count: 6) }

    private func assertWoodCornerTabs(count: Int) {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: count == 3 ? "Available builds" : "Four-player table")
        hideUXLabChromeWithoutChangingFixture()
        let local = turnElement(identifier: "uls.preview.cornerSeat.host", labels: [])
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let bank = turnElement(identifier: "uls.tabletop.bankRack", labels: [])
        let wood = turnElement(identifier: "uls.physicalProps.handCard.wood", labels: [])
        XCTAssertTrue(local.waitForExistence(timeout: 8))
        let boardFrame = board.frame
        let handFrame = wood.frame
        let bankFrame = bank.frame
        let mount = boardMountIdentity(of: host)
        let before = gameplayActionEvidenceValue()
        XCTAssertEqual(board.frame.minY, 217.3, accuracy: 1)
        XCTAssertEqual(board.frame.width, 362.7, accuracy: 1)
        XCTAssertEqual(board.frame.height, 486.7, accuracy: 1)
        XCTAssertEqual(board.frame.midX, messages.frame.midX, accuracy: 1)
        XCTAssertEqual(wood.frame.minY, 735.5, accuracy: 1)
        XCTAssertLessThan(board.frame.maxY, wood.frame.minY)
        XCTAssertLessThanOrEqual(bank.frame.maxY, board.frame.minY)
        XCTAssertFalse(turnElement(identifier: "uls.preview.personalScore", labels: []).exists)
        XCTAssertFalse(turnElement(identifier: "uls.preview.opponents.toggle", labels: []).exists)
        let ids = ["host", "alice", "ben"] + (count >= 4 ? ["jules"] : [])
            + (count >= 5 ? ["preview-five"] : []) + (count >= 6 ? ["preview-six"] : [])
        var frames: [CGRect] = []
        for id in ids {
            let seat = turnElement(identifier: "uls.preview.cornerSeat.\(id)", labels: [])
            XCTAssertTrue(seat.isHittable)
            XCTAssertGreaterThanOrEqual(seat.frame.width, 44 - 0.001)
            XCTAssertLessThanOrEqual(seat.frame.width, count >= 5 ? 112.5 : 140.5)
            XCTAssertGreaterThanOrEqual(seat.frame.height, 44 - 0.001)
            assertElement(seat, isContainedIn: board.frame, message: "Seats attach inside the ocean edges")
            for frame in frames { XCTAssertFalse(frame.intersects(seat.frame), "Seat targets must not overlap") }
            frames.append(seat.frame)
            XCTAssertFalse((seat.value as? String ?? "").contains("hidden"))
        }
        XCTAssertEqual(local.value as? String, "5 VP, current turn")
        let maya = turnElement(identifier: "uls.preview.cornerSeat.alice", labels: [])
        let theo = turnElement(identifier: "uls.preview.cornerSeat.ben", labels: [])
        let jules = turnElement(identifier: "uls.preview.cornerSeat.jules", labels: [])
        XCTAssertEqual(maya.value as? String, "2 VP")
        XCTAssertEqual(maya.frame.minX, board.frame.minX, accuracy: 1)
        XCTAssertEqual(maya.frame.minY, board.frame.minY, accuracy: 1)
        XCTAssertEqual(theo.frame.maxX, board.frame.maxX, accuracy: 1)
        XCTAssertEqual(theo.frame.minY, board.frame.minY, accuracy: 1)
        if count >= 4 {
            XCTAssertEqual(jules.frame.minX, board.frame.minX, accuracy: 1)
            XCTAssertEqual(jules.frame.maxY, board.frame.maxY, accuracy: 1)
        } else { XCTAssertFalse(jules.exists) }
        XCTAssertEqual(local.frame.maxY, board.frame.maxY, accuracy: 1)
        if count == 4 {
            XCTAssertEqual(local.frame.maxX, board.frame.maxX, accuracy: 1)
        } else {
            XCTAssertEqual(local.frame.midX, board.frame.midX, accuracy: 1)
        }
        if count >= 5 {
            let mina = turnElement(identifier: "uls.preview.cornerSeat.preview-five", labels: [])
            XCTAssertEqual(mina.frame.maxX, board.frame.maxX, accuracy: 1)
            XCTAssertEqual(mina.frame.maxY, board.frame.maxY, accuracy: 1)
        }
        if count == 6 {
            let omar = turnElement(identifier: "uls.preview.cornerSeat.preview-six", labels: [])
            XCTAssertEqual(omar.frame.midX, board.frame.midX, accuracy: 1)
            XCTAssertEqual(omar.frame.minY, board.frame.minY, accuracy: 1)
        }
        attachScreenshot(named: "Wood corner tabs - \(count) players")
        if count == 4 {
            for seat in [local, maya] {
                seat.tap()
                let close = messages.buttons["uls.playerDetails.close"].firstMatch
                XCTAssertTrue(close.waitForExistence(timeout: 5))
                close.tap()
                XCTAssertTrue(close.waitForNonExistence(timeout: 5))
                XCTAssertTrue(local.isHittable)
            }
            // Gesture smoke in uncovered water, including the added lower viewport.
            let start = board.coordinate(withNormalizedOffset: CGVector(dx: 0.48, dy: 0.87))
            let end = board.coordinate(withNormalizedOffset: CGVector(dx: 0.57, dy: 0.77))
            start.press(forDuration: 0.05, thenDragTo: end)
            board.pinch(withScale: 1.2, velocity: 0.6)
            XCTAssertEqual(boardMountIdentity(of: host), mount)
            assertFrame(of: board, matches: boardFrame, message: "Details and gestures preserve the expanded viewport")
            assertFrame(of: wood, matches: handFrame, message: "Seats and details preserve the hand")
            assertFrame(of: bank, matches: bankFrame, message: "Seats and details preserve Bank placement")
        }
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testCollapsibleOpponentRosterPreview() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Four-player table")
        hideUXLabChromeWithoutChangingFixture()
        let panel = turnElement(identifier: "uls.preview.opponents", labels: [])
        let toggle = turnElement(identifier: "uls.preview.opponents.toggle", labels: [])
        let personal = turnElement(identifier: "uls.preview.personalScore", labels: [])
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let bank = turnElement(identifier: "uls.tabletop.bankRack", labels: [])
        let wood = turnElement(identifier: "uls.physicalProps.handCard.wood", labels: [])
        XCTAssertTrue(toggle.waitForExistence(timeout: 8))
        let boardFrame = board.frame
        let handFrame = wood.frame
        let bankFrame = bank.frame
        let personalFrame = personal.frame
        let toggleFrame = toggle.frame
        let before = gameplayActionEvidenceValue()
        XCTAssertFalse(panel.exists)
        XCTAssertEqual(toggle.value as? String, "Collapsed")
        XCTAssertEqual(personal.value as? String, "5 VP, current turn")
        for control in [toggle, personal, bank] {
            XCTAssertGreaterThanOrEqual(control.frame.width, 44)
            XCTAssertGreaterThanOrEqual(control.frame.height, 44)
            XCTAssertTrue(control.isHittable)
        }
        XCTAssertLessThanOrEqual(personal.frame.maxY, wood.frame.minY)
        XCTAssertEqual(board.frame.midX, messages.frame.midX, accuracy: 1)
        XCTAssertEqual(board.frame.midY, messages.frame.midY, accuracy: 1)
        XCTAssertEqual(board.frame.width, 362.7, accuracy: 1)
        XCTAssertEqual(board.frame.height, 438.7, accuracy: 1)
        bank.tap()
        XCTAssertEqual(bank.value as? String, "Approximate supply levels visible")
        bank.tap()
        XCTAssertEqual(bank.value as? String, "Supply levels hidden")
        attachScreenshot(named: "Table - Whole roster closed and larger Bank")
        toggle.tap()
        XCTAssertTrue(panel.waitForExistence(timeout: 5))
        XCTAssertEqual(toggle.value as? String, "Expanded")
        XCTAssertLessThanOrEqual(panel.frame.maxY, personal.frame.minY)
        let ids = ["host", "alice", "ben", "jules"]
        let values = ["5 VP, 3 shown, 2 hidden", "2 VP, 8 resource cards, 1 dev cards held, 1 Knights played",
                      "2 VP, 7 resource cards, 0 dev cards held, 0 Knights played",
                      "0 VP, 5 resource cards, 0 dev cards held, 0 Knights played"]
        for (index, id) in ids.enumerated() {
            let player = turnElement(identifier: "uls.preview.opponent.\(id)", labels: [])
            XCTAssertTrue(player.isHittable)
            XCTAssertGreaterThanOrEqual(player.frame.width, 44)
            XCTAssertGreaterThanOrEqual(player.frame.height, 44)
            XCTAssertTrue((player.value as? String ?? "").contains(values[index]))
            if id != "host" { XCTAssertFalse((player.value as? String ?? "").contains("hidden")) }
            assertElement(player, isContainedIn: panel.frame, message: "Players stay within the disclosed panel")
        }
        assertFrame(of: toggle, matches: toggleFrame, message: "Toggle stays under the finger")
        assertFrame(of: personal, matches: personalFrame, message: "Personal total stays by the hand")
        assertFrame(of: board, matches: boardFrame, message: "Disclosure preserves the ocean")
        assertFrame(of: wood, matches: handFrame, message: "Disclosure preserves hand placement")
        assertFrame(of: bank, matches: bankFrame, message: "Disclosure preserves Bank size")
        attachScreenshot(named: "Table - All players expanded")
        toggle.tap()
        XCTAssertTrue(panel.waitForNonExistence(timeout: 5))
        XCTAssertEqual(toggle.value as? String, "Collapsed")
        assertFrame(of: toggle, matches: toggleFrame, message: "Closing preserves control position")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"]).tap()
        XCTAssertTrue(exactLabelElement("Player Trade").waitForExistence(timeout: 5))
        XCTAssertTrue(exactLabelElement("Bank or Port").exists)
        attachScreenshot(named: "Trade - First route chooser for critique")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testCompactPersonalScorePreview() throws {
        assertOpponentDetailsPreview(stress: false, restingOnly: true)
    }

    private func assertOpponentDetailsPreview(stress: Bool, restingOnly: Bool = false) {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Four-player table")
        hideUXLabChromeWithoutChangingFixture()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let panel = turnElement(identifier: "uls.preview.opponents", labels: [])
        let personal = turnElement(identifier: "uls.preview.personalScore", labels: [])
        let wood = messages.descendants(matching: .any)["uls.physicalProps.handCard.wood"].firstMatch
        XCTAssertTrue(panel.waitForExistence(timeout: 8))
        let boardFrame = board.frame
        let handFrame = wood.frame
        let before = gameplayActionEvidenceValue()
        XCTAssertEqual(board.frame.midX, messages.frame.midX, accuracy: 1)
        XCTAssertEqual(board.frame.midY, messages.frame.midY, accuracy: 1)
        XCTAssertEqual(board.frame.width, 362.7, accuracy: 1)
        XCTAssertEqual(board.frame.height, 438.7, accuracy: 1)
        XCTAssertLessThan(panel.frame.minY, board.frame.maxY)
        XCTAssertLessThanOrEqual(panel.frame.maxY, personal.frame.minY)
        XCTAssertLessThanOrEqual(personal.frame.maxY, wood.frame.minY)
        XCTAssertGreaterThanOrEqual(personal.frame.height, 44)
        XCTAssertTrue(personal.isHittable)
        XCTAssertTrue((personal.value as? String ?? "").contains("5 VP, 3 shown, 2 hidden, 2 Knights played"))
        XCTAssertFalse(turnElement(identifier: "uls.preview.opponent.host", labels: []).exists)
        let ids = ["alice", "ben", "jules"] + (stress ? ["preview-five", "preview-six"] : [])
        var priorFrame: CGRect?
        for id in ids {
            let opponent = turnElement(identifier: "uls.preview.opponent.\(id)", labels: [])
            XCTAssertTrue(opponent.isHittable)
            XCTAssertGreaterThanOrEqual(opponent.frame.width, 44)
            XCTAssertGreaterThanOrEqual(opponent.frame.height, 44)
            XCTAssertGreaterThanOrEqual(opponent.frame.minX, panel.frame.minX)
            XCTAssertLessThanOrEqual(opponent.frame.maxX, panel.frame.maxX)
            XCTAssertFalse((opponent.value as? String ?? "").contains("hidden"))
            if let priorFrame {
                XCTAssertEqual(opponent.frame.minY, priorFrame.minY, accuracy: 1)
                XCTAssertGreaterThanOrEqual(opponent.frame.minX, priorFrame.maxX)
            }
            priorFrame = opponent.frame
        }
        if stress { XCTAssertEqual(panel.frame.width, 320, accuracy: 1) }
        attachScreenshot(named: stress ? "Player Details - Five opponents at 320pt" : "Player Details - Four player table")
        if stress || restingOnly {
            XCTAssertEqual(gameplayActionEvidenceValue(), before)
            return
        }

        personal.tap()
        let details = turnElement(identifier: "uls.playerDetails", labels: [])
        let close = messages.buttons["uls.playerDetails.close"].firstMatch
        XCTAssertTrue(close.waitForExistence(timeout: 5))
        XCTAssertTrue(turnElement(identifier: "uls.playerDetails.privateScore", labels: []).exists)
        XCTAssertTrue(turnElement(identifier: "uls.playerDetails.card.knight", labels: []).label.contains("2 played"))
        XCTAssertTrue(turnElement(identifier: "uls.playerDetails.Longest Road", labels: []).exists)
        XCTAssertTrue(turnElement(identifier: "uls.playerDetails.Largest Army", labels: []).exists)
        XCTAssertTrue(turnElement(identifier: "uls.playerDetails.winRate", labels: []).exists)
        XCTAssertGreaterThanOrEqual(details.frame.minY, 0)
        XCTAssertLessThanOrEqual(details.frame.maxY, messages.frame.maxY)
        attachScreenshot(named: "Player Details - Personal score and public history")
        close.tap()
        XCTAssertTrue(personal.waitForExistence(timeout: 5))
        turnElement(identifier: "uls.preview.opponent.alice", labels: []).tap()
        XCTAssertTrue(close.waitForExistence(timeout: 5))
        XCTAssertFalse(turnElement(identifier: "uls.playerDetails.privateScore", labels: []).exists)
        XCTAssertTrue(turnElement(identifier: "uls.playerDetails.card.knight", labels: []).label.contains("1 played"))
        close.tap()
        XCTAssertTrue(personal.waitForExistence(timeout: 5))
        messages.buttons["uls.turnObject.build"].firstMatch.tap()
        let cancel = messages.buttons["uls.preview.build.cancel"].firstMatch
        XCTAssertTrue(cancel.waitForExistence(timeout: 5))
        cancel.tap()
        messages.buttons["uls.buildCosts.open"].firstMatch.tap()
        let reference = turnElement(identifier: "uls.buildCosts.reference", labels: [])
        XCTAssertTrue(reference.waitForExistence(timeout: 5))
        let settled = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
            reference.frame.maxY <= panel.frame.minY
        }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [settled], timeout: 5), .completed)
        messages.buttons["uls.purchase.close"].firstMatch.tap()
        XCTAssertTrue(personal.waitForExistence(timeout: 5))
        assertFrame(of: board, matches: boardFrame, message: "Player details preserve ocean geometry")
        assertFrame(of: wood, matches: handFrame, message: "Player details preserve hand placement")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testBottomRosterFourPlayersPreview() throws {
        assertPlayerPanelPreview(ids: ["host", "alice", "ben", "jules"], compactStress: false)
    }

    func testSixPlayerRosterCompactPreview() throws {
        assertPlayerPanelPreview(ids: ["host", "alice", "ben", "jules", "preview-five", "preview-six"], compactStress: true)
    }

    private func assertPlayerPanelPreview(ids: [String], compactStress: Bool) {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Four-player table")
        hideUXLabChromeWithoutChangingFixture()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let panel = turnElement(identifier: "uls.preview.rosterPanel", labels: [])
        let wood = messages.descendants(matching: .any)["uls.physicalProps.handCard.wood"].firstMatch
        let seats = ids.map { turnElement(identifier: "uls.preview.seat.\($0)", labels: []) }
        XCTAssertTrue(panel.waitForExistence(timeout: 8))
        if compactStress { XCTAssertEqual(panel.frame.width, 320, accuracy: 1) }
        XCTAssertEqual(board.frame.maxY - panel.frame.minY, 56, accuracy: 1)
        XCTAssertLessThan(panel.frame.maxY, wood.frame.minY)
        for seat in seats {
            XCTAssertTrue(seat.isHittable)
            XCTAssertGreaterThanOrEqual(seat.frame.width, 44)
            XCTAssertGreaterThanOrEqual(seat.frame.height, 44)
            XCTAssertGreaterThanOrEqual(seat.frame.minX, panel.frame.minX)
            XCTAssertLessThanOrEqual(seat.frame.maxX, panel.frame.maxX)
            XCTAssertGreaterThanOrEqual(seat.frame.minY, panel.frame.minY)
            XCTAssertLessThanOrEqual(seat.frame.maxY, panel.frame.maxY)
        }
        for i in seats.indices {
            for j in seats.indices where j > i {
                XCTAssertFalse(seats[i].frame.intersects(seats[j].frame))
            }
        }
        XCTAssertTrue(seats[0].label.contains("you"))
        XCTAssertTrue((seats[0].value as? String ?? "").contains("current turn"))
        XCTAssertTrue((seats[0].value as? String ?? "").contains("2 Knights played"))
        XCTAssertTrue((seats[1].value as? String ?? "").contains("1 Knights played"))
        for seat in seats.dropFirst() {
            XCTAssertFalse((seat.value as? String ?? "").contains("current turn"))
        }
        XCTAssertTrue((seats[3].value as? String ?? "").contains("5 hand"))
        XCTAssertEqual(board.frame.midX, messages.frame.midX, accuracy: 1)
        XCTAssertEqual(board.frame.midY, messages.frame.midY, accuracy: 1)
        let status = turnElement(identifier: "uls.turn.status", labels: [])
        let end = messages.buttons["uls.turnObject.endTurn"].firstMatch
        XCTAssertEqual(status.frame.midX, messages.frame.midX, accuracy: 1)
        XCTAssertFalse(messages.staticTexts["= 8"].firstMatch.exists)
        XCTAssertTrue(end.isHittable)
        XCTAssertGreaterThanOrEqual(end.frame.height, 44)
        let before = gameplayActionEvidenceValue()
        attachScreenshot(named: compactStress ? "Player Panel - Six summaries at 320pt" : "Player Panel - Four players")
        end.tap()
        let cancel = messages.buttons["uls.turn.endConfirmation.cancel"].firstMatch
        XCTAssertTrue(cancel.waitForExistence(timeout: 5))
        cancel.tap()
        XCTAssertTrue(end.waitForExistence(timeout: 5))
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testFloatingRosterPreview() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Available builds")
        hideUXLabChromeWithoutChangingFixture()
        let roster = turnElement(identifier: "uls.preview.floatingRoster", labels: [])
        let wood = messages.descendants(matching: .any)["uls.physicalProps.handCard.wood"].firstMatch
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let build = messages.buttons["uls.turnObject.build"].firstMatch
        let trade = messages.buttons["uls.turnObject.trade"].firstMatch
        let costs = messages.buttons["uls.buildCosts.open"].firstMatch
        let end = messages.buttons["uls.turnObject.endTurn"].firstMatch
        XCTAssertTrue(roster.waitForExistence(timeout: 8))
        let boardFrame = board.frame
        let rosterFrame = roster.frame
        let handFrame = wood.frame
        let before = gameplayActionEvidenceValue()
        XCTAssertFalse(messages.buttons["uls.preview.players"].firstMatch.exists)
        XCTAssertTrue(wood.exists)
        for control in [build, trade, costs] {
            XCTAssertTrue(control.isHittable)
            XCTAssertGreaterThanOrEqual(control.frame.minY, wood.frame.maxY)
            XCTAssertGreaterThanOrEqual(control.frame.height, 44)
        }
        XCTAssertLessThan(end.frame.maxY, board.frame.minY)
        XCTAssertGreaterThanOrEqual(end.frame.height, 44)
        XCTAssertGreaterThanOrEqual(roster.frame.height, 44)
        XCTAssertGreaterThanOrEqual(roster.frame.minY, board.frame.maxY)
        XCTAssertLessThanOrEqual(roster.frame.maxY, wood.frame.minY)
        for summary in ["Kunal, 3 VP, 11 hand, 6 dev", "Maya, 2 VP, 8 hand, 1 dev", "Theo, 2 VP, 7 hand, 0 dev", "current turn"] {
            XCTAssertTrue((roster.value as? String ?? "").contains(summary))
        }
        attachScreenshot(named: "Floating Roster 1 - Resting table")
        roster.tap()
        XCTAssertTrue(messages.buttons["uls.gameInfo.close"].firstMatch.waitForExistence(timeout: 5))
        messages.buttons["uls.gameInfo.close"].firstMatch.tap()
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        end.tap()
        let endCancel = messages.buttons["uls.turn.endConfirmation.cancel"].firstMatch
        XCTAssertTrue(endCancel.waitForExistence(timeout: 5))
        endCancel.tap()
        build.tap()
        let chooser = turnElement(identifier: "uls.preview.build.chooser", labels: [])
        XCTAssertTrue(chooser.waitForExistence(timeout: 5))
        let cancel = messages.buttons["uls.preview.build.cancel"].firstMatch
        XCTAssertTrue(cancel.isHittable)
        assertFrame(of: roster, matches: rosterFrame, message: "Roster stays visible below the board during choosing.")
        XCTAssertTrue(roster.isHittable)
        attachScreenshot(named: "Floating Roster 2 - Build chooser")
        messages.buttons["uls.preview.build.choice.buildRoad"].firstMatch.tap()
        XCTAssertTrue(chooser.waitForNonExistence(timeout: 5))
        XCTAssertNotNil(try boardTargetCoordinate(kind: "edge", timeout: 5))
        XCTAssertTrue(roster.isHittable)
        assertFrame(of: roster, matches: rosterFrame, message: "Roster remains anchored during placement.")
        cancel.tap()
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        build.tap()
        XCTAssertTrue(chooser.waitForExistence(timeout: 5))
        cancel.tap()
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        costs.tap()
        let reference = turnElement(identifier: "uls.buildCosts.reference", labels: [])
        XCTAssertTrue(reference.waitForExistence(timeout: 5))
        let referenceSettled = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
            reference.frame.maxY <= rosterFrame.minY
        }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [referenceSettled], timeout: 5), .completed)
        XCTAssertLessThanOrEqual(reference.frame.maxY, roster.frame.minY)
        XCTAssertLessThanOrEqual(reference.frame.maxY, wood.frame.minY)
        assertFrame(of: roster, matches: rosterFrame, message: "Reference keeps the public roster visible.")
        attachScreenshot(named: "Floating Roster 3 - Reference and hand")
        messages.buttons["uls.purchase.close"].firstMatch.tap()
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        assertFrame(of: board, matches: boardFrame, message: "No roster action or reference may move the board.")
        assertFrame(of: wood, matches: handFrame, message: "The gap roster must not move the hand.")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testPlayerActionRowReferencePreview() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Available builds")
        hideUXLabChromeWithoutChangingFixture()
        let players = messages.buttons["uls.preview.players"].firstMatch
        let wood = messages.descendants(matching: .any)["uls.physicalProps.handCard.wood"].firstMatch
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let costs = messages.buttons["uls.buildCosts.open"].firstMatch
        let build = messages.buttons["uls.turnObject.build"].firstMatch
        let end = messages.buttons["uls.turnObject.endTurn"].firstMatch
        XCTAssertTrue(players.waitForExistence(timeout: 8))
        XCTAssertTrue(wood.exists)
        let boardFrame = board.frame
        let before = gameplayActionEvidenceValue()
        for control in [players, costs, build, messages.buttons["uls.turnObject.trade"].firstMatch] {
            XCTAssertTrue(control.isHittable)
            XCTAssertGreaterThanOrEqual(control.frame.minY, wood.frame.maxY)
            XCTAssertGreaterThanOrEqual(control.frame.height, 44)
        }
        XCTAssertLessThan(end.frame.maxY, board.frame.minY)
        attachScreenshot(named: "Action Row 1 - Below the hand")
        players.tap()
        let roster = turnElement(identifier: "uls.turn.gameInfo", labels: [])
        XCTAssertTrue(roster.waitForExistence(timeout: 5))
        for name in ["Kunal", "Maya", "Theo"] {
            XCTAssertTrue(roster.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", name)).firstMatch.exists)
        }
        assertFrame(of: board, matches: boardFrame, message: "Roster must preserve the board.")
        attachScreenshot(named: "Action Row 2 - Full roster")
        messages.buttons["uls.gameInfo.close"].firstMatch.tap()
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        end.tap()
        let endCancel = messages.buttons["uls.turn.endConfirmation.cancel"].firstMatch
        XCTAssertTrue(endCancel.waitForExistence(timeout: 5))
        endCancel.tap()
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        build.tap()
        let road = messages.buttons["uls.preview.build.choice.buildRoad"].firstMatch
        XCTAssertTrue(road.waitForExistence(timeout: 5))
        messages.buttons["uls.preview.build.cancel"].firstMatch.tap()
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        costs.tap()
        let reference = turnElement(identifier: "uls.buildCosts.reference", labels: [])
        XCTAssertTrue(reference.waitForExistence(timeout: 5))
        let extras = messages.buttons["uls.buildCosts.extras"].firstMatch
        let scroll = messages.scrollViews["uls.buildCosts.scroll"].firstMatch
        if !extras.isHittable { scroll.swipeUp() }
        XCTAssertTrue(extras.isHittable)
        extras.tap()
        XCTAssertEqual(extras.value as? String, "Expanded")
        scroll.swipeUp()
        let monopoly = messages.descendants(matching: .any)["uls.buildCosts.deck.monopoly"].firstMatch
        if !monopoly.isHittable { scroll.swipeUp() }
        for (card, count) in [("knight", "14"), ("victoryPoint", "5"), ("roadBuilding", "2"), ("yearOfPlenty", "2"), ("monopoly", "2")] {
            let category = messages.descendants(matching: .any)["uls.buildCosts.deck.\(card)"].firstMatch
            XCTAssertTrue(category.exists)
            XCTAssertEqual(category.value as? String, count)
        }
        XCTAssertTrue(messages.staticTexts["Longest Road"].firstMatch.exists)
        XCTAssertTrue(messages.staticTexts["Largest Army"].firstMatch.exists)
        XCTAssertTrue(messages.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Connect 5 roads'")).firstMatch.exists)
        XCTAssertTrue(messages.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Play 3 Knights'")).firstMatch.exists)
        XCTAssertEqual(reference.staticTexts.matching(NSPredicate(format: "label == '2 VP'")).count, 2)
        XCTAssertTrue(wood.exists)
        XCTAssertLessThanOrEqual(reference.frame.maxY, wood.frame.minY)
        assertFrame(of: board, matches: boardFrame, message: "Reference must preserve the board.")
        attachScreenshot(named: "Action Row 3 - Awards and original deck")
        if !extras.isHittable { scroll.swipeDown() }
        extras.tap()
        XCTAssertEqual(extras.value as? String, "Collapsed")
        messages.buttons["uls.purchase.close"].firstMatch.tap()
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        XCTAssertTrue(players.isHittable)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testPersistentHandAvailableBuildPreview() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Available builds")
        hideUXLabChromeWithoutChangingFixture()
        let costs = messages.buttons["uls.buildCosts.open"].firstMatch
        let build = messages.buttons["uls.turnObject.build"].firstMatch
        let cancel = messages.buttons["uls.preview.build.cancel"].firstMatch
        let chooser = turnElement(identifier: "uls.preview.build.chooser", labels: [])
        let road = messages.buttons["uls.preview.build.choice.buildRoad"].firstMatch
        let city = messages.buttons["uls.preview.build.choice.buildCity"].firstMatch
        let settlement = messages.buttons["uls.preview.build.choice.buildSettlement"].firstMatch
        let wood = messages.descendants(matching: .any)["uls.physicalProps.handCard.wood"].firstMatch
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        XCTAssertTrue(costs.waitForExistence(timeout: 8))
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        let boardFrame = board.frame
        let before = gameplayActionEvidenceValue()
        costs.tap()
        let reference = turnElement(identifier: "uls.buildCosts.reference", labels: [])
        XCTAssertTrue(reference.waitForExistence(timeout: 5))
        XCTAssertTrue(wood.exists)
        XCTAssertTrue(messages.staticTexts["0 VP"].firstMatch.exists)
        XCTAssertTrue(messages.staticTexts["1 VP"].firstMatch.exists)
        XCTAssertTrue(messages.staticTexts["2 VP total"].firstMatch.exists)
        for title in ["Road", "Settlement", "City"] {
            XCTAssertTrue(reference.staticTexts[title].exists)
        }
        XCTAssertLessThanOrEqual(reference.frame.maxY, wood.frame.minY)
        assertFrame(of: board, matches: boardFrame, message: "Reading costs must preserve the board.")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        attachScreenshot(named: "Persistent Hand 1 - Costs and VP reference")
        messages.buttons["uls.purchase.close"].firstMatch.tap()
        XCTAssertTrue(reference.waitForNonExistence(timeout: 5))
        build.tap()
        XCTAssertTrue(chooser.waitForExistence(timeout: 5))
        XCTAssertTrue(road.isHittable)
        XCTAssertTrue(city.isHittable)
        XCTAssertFalse(settlement.exists)
        XCTAssertTrue((road.value as? String ?? "").contains("1 Wood"))
        XCTAssertTrue((road.value as? String ?? "").contains("1 Brick"))
        XCTAssertTrue((city.value as? String ?? "").contains("3 Ore"))
        XCTAssertEqual(chooser.staticTexts.matching(NSPredicate(format: "label CONTAINS 'VP'")).count, 0)
        XCTAssertGreaterThanOrEqual(cancel.frame.height, 44)
        XCTAssertTrue(cancel.isHittable)
        let cancelFrame = cancel.frame
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        attachScreenshot(named: "Persistent Hand 2 - Available builds")
        cancel.tap()
        XCTAssertTrue(chooser.waitForNonExistence(timeout: 5))
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        XCTAssertTrue(costs.isHittable)
        build.tap()
        XCTAssertTrue(road.waitForExistence(timeout: 5))
        road.tap()
        XCTAssertTrue(chooser.waitForNonExistence(timeout: 5))
        XCTAssertNotNil(try boardTargetCoordinate(kind: "edge", timeout: 5))
        assertFrame(of: cancel, matches: cancelFrame, message: "Cancel Build must remain in the same bottom position.")
        assertFrame(of: board, matches: boardFrame, message: "Choosing a piece must preserve the board.")
        XCTAssertTrue(cancel.isHittable)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        attachScreenshot(named: "Persistent Hand 3 - Cancel placement")
        cancel.tap()
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        XCTAssertTrue(costs.isHittable && build.isHittable)
        XCTAssertFalse(cancel.exists)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testPlayerStripToolMatPreview() throws {
        openCanonicalPostRollActionFixture()
        let show = messages.buttons["uls.preview.tools.show"].firstMatch
        let putAway = messages.buttons["uls.preview.tools.putAway"].firstMatch
        let tuck = messages.buttons["uls.preview.tools.tuck"].firstMatch
        let hand = messages.buttons["uls.physicalProps.hand"].firstMatch
        let build = messages.buttons["uls.turnObject.build"].firstMatch
        let end = messages.buttons["uls.turnObject.endTurn"].firstMatch
        let players = messages.buttons["uls.preview.playerStrip"].firstMatch
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let wood = messages.descendants(matching: .any)["uls.physicalProps.handCard.wood"].firstMatch
        let road = messages.buttons["uls.physicalProps.build.buildRoad"].firstMatch
        let area = turnElement(identifier: "uls.turn.actionWell", labels: [])
        let shell = turnElement(identifier: "uls.tabletop.shell", labels: [])
        XCTAssertTrue(putAway.waitForExistence(timeout: 8))
        let boardFrame = board.frame
        let endFrame = end.frame
        let before = gameplayActionEvidenceValue()
        putAway.tap()
        XCTAssertTrue(hand.waitForExistence(timeout: 5))
        XCTAssertTrue(wood.waitForNonExistence(timeout: 5))
        for control in [hand, build, tuck, end, players] {
            XCTAssertTrue(control.isHittable)
            XCTAssertGreaterThanOrEqual(control.frame.width, 44)
            XCTAssertGreaterThanOrEqual(control.frame.height, 44)
        }
        XCTAssertLessThan(end.frame.maxY, board.frame.minY)
        XCTAssertGreaterThanOrEqual(players.frame.minY, shell.frame.minY)
        XCTAssertTrue((players.value as? String ?? "").contains("current turn"))
        let storedAreaHeight = area.frame.height
        attachScreenshot(named: "Player Mat 1 - Tools stored")
        tuck.tap()
        XCTAssertTrue(show.waitForExistence(timeout: 5))
        XCTAssertTrue(hand.waitForNonExistence(timeout: 5))
        show.tap()
        XCTAssertTrue(hand.waitForExistence(timeout: 5))
        hand.tap()
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        XCTAssertTrue(putAway.waitForExistence(timeout: 5))
        XCTAssertEqual(putAway.label, "Put away cards")
        XCTAssertGreaterThan(area.frame.height, storedAreaHeight + 30)
        for control in [show, putAway] {
            XCTAssertTrue(control.isHittable)
            XCTAssertGreaterThanOrEqual(control.frame.width, 44)
            XCTAssertGreaterThanOrEqual(control.frame.height, 44)
        }
        XCTAssertLessThanOrEqual(wood.frame.maxY, show.frame.minY)
        XCTAssertGreaterThanOrEqual(wood.frame.minY, board.frame.maxY)
        assertFrame(of: board, matches: boardFrame, message: "Tucking the mat must preserve the ocean.")
        assertFrame(of: end, matches: endFrame, message: "End must stay beside turn status.")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        attachScreenshot(named: "Player Mat 2 - Hand open")
        show.tap()
        XCTAssertTrue(build.waitForExistence(timeout: 5))
        build.tap()
        XCTAssertTrue(road.waitForExistence(timeout: 5))
        XCTAssertEqual(putAway.label, "Put away pieces")
        XCTAssertGreaterThan(area.frame.height, storedAreaHeight + 30)
        XCTAssertGreaterThanOrEqual(road.frame.minY, board.frame.maxY)
        assertFrame(of: board, matches: boardFrame, message: "Opening Build must preserve the ocean.")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        attachScreenshot(named: "Player Mat 3 - Build open")
        putAway.tap()
        XCTAssertTrue(road.waitForNonExistence(timeout: 5))
        XCTAssertTrue(build.waitForExistence(timeout: 5))
        end.tap()
        let cancel = messages.buttons["uls.turn.endConfirmation.cancel"].firstMatch
        XCTAssertTrue(cancel.waitForExistence(timeout: 5))
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        cancel.tap()
        XCTAssertTrue(cancel.waitForNonExistence(timeout: 5))
        players.tap()
        let closePlayers = messages.buttons["uls.gameInfo.close"].firstMatch
        XCTAssertTrue(closePlayers.waitForExistence(timeout: 5))
        closePlayers.tap()
        XCTAssertTrue(closePlayers.waitForNonExistence(timeout: 5))
        assertFrame(of: board, matches: boardFrame, message: "Returning from player information must preserve the board.")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testSharedPropTrayPreview() throws {
        openCanonicalPostRollActionFixture()
        let build = messages.buttons["uls.turnObject.build"].firstMatch
        let hand = messages.buttons["uls.physicalProps.hand"].firstMatch
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let road = messages.buttons["uls.physicalProps.build.buildRoad"].firstMatch
        let wood = messages.descendants(matching: .any)["uls.physicalProps.handCard.wood"].firstMatch
        XCTAssertTrue(build.waitForExistence(timeout: 8))
        XCTAssertTrue(wood.waitForExistence(timeout: 5), "The shared tray must coexist with the visible hand.")
        XCTAssertTrue(hand.isSelected)
        XCTAssertTrue(build.isHittable)
        XCTAssertGreaterThanOrEqual(build.frame.width, 44)
        XCTAssertGreaterThanOrEqual(build.frame.height, 44)
        XCTAssertLessThanOrEqual(build.frame.width, 79.5)
        let trade = messages.buttons["uls.turnObject.trade"].firstMatch
        let end = messages.buttons["uls.turnObject.endTurn"].firstMatch
        let controls = [hand, build, trade, end]
        for control in controls {
            XCTAssertTrue(control.isHittable)
            XCTAssertGreaterThanOrEqual(control.frame.width, 44)
            XCTAssertGreaterThanOrEqual(control.frame.height, 44)
            XCTAssertEqual(control.frame.width, 79, accuracy: 0.5)
        }
        for index in 1..<controls.count {
            XCTAssertEqual(controls[index].frame.midX - controls[index - 1].frame.midX, 79, accuracy: 0.5)
        }
        let endFrame = end.frame
        let boardFrame = board.frame
        let handFrame = hand.frame
        let before = gameplayActionEvidenceValue()
        XCTAssertEqual(hand.label, "Put away cards")
        attachScreenshot(named: "Shared Tray 1 - Hand visible")
        hand.tap()
        XCTAssertTrue(wood.waitForNonExistence(timeout: 5))
        XCTAssertFalse(hand.isSelected)
        XCTAssertEqual(hand.label, "Hand, 25 resource cards")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        attachScreenshot(named: "Shared Tray 2 - All stored")
        build.tap()
        XCTAssertTrue(road.waitForExistence(timeout: 5))
        XCTAssertEqual(build.label, "Put away pieces")
        assertFrame(of: board, matches: boardFrame, message: "The shared tray must preserve the playable board.")
        assertFrame(of: hand, matches: handFrame, message: "The shared tray must preserve Hand's original slot.")
        assertFrame(of: end, matches: endFrame, message: "End must remain outside the shared tray in its original slot.")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        attachScreenshot(named: "Shared Tray 3 - Build open")
        build.tap()
        XCTAssertTrue(road.waitForNonExistence(timeout: 5))
        XCTAssertEqual(build.label, "Build")
        trade.tap()
        let tradeSurface = turnElement(identifier: "uls.turn.tradeSurface", labels: [])
        XCTAssertTrue(tradeSurface.waitForExistence(timeout: 5))
        XCTAssertTrue(trade.isSelected)
        XCTAssertTrue(trade.isHittable)
        XCTAssertEqual(trade.label, "Close trade")
        assertFrame(of: board, matches: boardFrame, message: "Opening Trade must preserve the board.")
        assertFrame(of: end, matches: endFrame, message: "Opening Trade must preserve End.")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        trade.tap()
        XCTAssertTrue(tradeSurface.waitForNonExistence(timeout: 5))
        XCTAssertFalse(trade.isSelected)
        XCTAssertEqual(trade.label, "Trade")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        hand.tap()
        XCTAssertTrue(wood.waitForExistence(timeout: 5))
        XCTAssertEqual(hand.label, "Put away cards")
        XCTAssertTrue(hand.isSelected)
        assertFrame(of: board, matches: boardFrame, message: "Returning to Hand must preserve the board.")
        assertFrame(of: hand, matches: handFrame, message: "Returning to Hand must preserve its slot.")
        assertFrame(of: end, matches: endFrame, message: "End must remain outside the shared tray in its original slot.")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testGroupedBuildSupplyPreview() throws {
        openCanonicalPostRollActionFixture()
        let build = turnElement(identifier: "uls.turnObject.build", labels: ["Build"])
        let hand = turnElement(identifier: "uls.physicalProps.hand", labels: ["Hand"])
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let spread = messages.buttons["uls.physicalProps.build.buildRoad"].firstMatch
        XCTAssertTrue(build.waitForExistence(timeout: 8))
        XCTAssertTrue(build.isHittable)
        XCTAssertGreaterThanOrEqual(build.frame.width, 44)
        XCTAssertGreaterThanOrEqual(build.frame.height, 44)
        let boardFrame = board.frame
        let handFrame = hand.frame
        let before = gameplayActionEvidenceValue()
        attachScreenshot(named: "Build Supply 1 - Resting")
        build.tap()
        XCTAssertTrue(spread.waitForExistence(timeout: 5))
        assertFrame(of: board, matches: boardFrame, message: "Opening the supply must preserve the playable board.")
        assertFrame(of: hand, matches: handFrame, message: "Opening the supply must preserve Hand's home.")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        attachScreenshot(named: "Build Supply 2 - Open")
        build.tap()
        XCTAssertTrue(spread.waitForNonExistence(timeout: 5))
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testSetupBuildChooserPreview() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadCleanSetupGameplaySlice()
        let chooser = messages.descendants(matching: .any)["uls.preview.pieceChooser"].firstMatch
        let settlement = messages.buttons["uls.preview.chooser.buildSettlement"].firstMatch
        let road = messages.buttons["uls.preview.chooser.buildRoad"].firstMatch
        let dock = messages.buttons["uls.preview.setup.build"].firstMatch
        XCTAssertTrue(chooser.waitForExistence(timeout: 8))
        XCTAssertTrue(settlement.isEnabled && settlement.isHittable)
        XCTAssertFalse(road.isEnabled)
        XCTAssertEqual(settlement.value as? String, "Place now")
        XCTAssertEqual(road.value as? String, "Next")
        XCTAssertGreaterThanOrEqual(settlement.frame.height, 44)
        XCTAssertLessThan(chooser.frame.maxY, dock.frame.minY + 4)
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let boardFrame = board.frame
        let chooserFrame = chooser.frame
        let roadX = road.frame.midX
        let settlementX = settlement.frame.midX
        let before = gameplayActionEvidenceValue()
        settlement.tap()
        XCTAssertEqual(gameplayActionEvidenceValue(), before, "Choosing the current setup piece must not publish a move.")
        dock.tap()
        XCTAssertTrue(chooser.waitForNonExistence(timeout: 4))
        dock.tap()
        XCTAssertTrue(chooser.waitForExistence(timeout: 4))
        assertFrame(of: board, matches: boardFrame, message: "Opening Build must preserve the board.")
        attachScreenshot(named: "Chooser 1 - Setup Settlement")

        restoreUXLabChrome()
        activateUXLabQuickState(title: "Setup Road", identifier: "uls.uxLab.cleanShot.setupRoadPlacement")
        XCTAssertTrue(road.waitForExistence(timeout: 8))
        XCTAssertTrue(road.isEnabled && road.isHittable)
        XCTAssertFalse(settlement.isEnabled)
        XCTAssertEqual(road.value as? String, "Place now")
        XCTAssertEqual(settlement.value as? String, "Placed")
        assertFrame(of: board, matches: boardFrame, message: "Setup steps must preserve the playable ocean.")
        assertFrame(of: chooser, matches: chooserFrame, message: "Setup steps must keep the chooser in place.")
        attachScreenshot(named: "Chooser 2 - Setup Road")

        openCanonicalPostRollActionFixture()
        let build = turnElement(identifier: "uls.turnObject.build", labels: ["Build"])
        XCTAssertTrue(build.waitForExistence(timeout: 8))
        build.tap()
        XCTAssertTrue(chooser.waitForExistence(timeout: 8))
        XCTAssertTrue(messages.buttons["uls.preview.chooser.buildCity"].firstMatch.exists)
        XCTAssertEqual(road.frame.midX, roadX, accuracy: 2)
        XCTAssertEqual(settlement.frame.midX, settlementX, accuracy: 2)
        XCTAssertEqual(chooser.frame.midY, chooserFrame.midY, accuracy: 2)
        attachScreenshot(named: "Chooser 3 - Normal Build")
    }

    private func checkLocalPull(_ canvas: XCUIElement, name: String, start: CGFloat) {
        let height = canvas.frame.height
        XCTAssertGreaterThan(height, messages.frame.height * 0.65)
        let point = messages.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: start))
        point.press(forDuration: 0.08, thenDragTo: point.withOffset(CGVector(dx: 0, dy: 340)), withVelocity: 550, thenHoldForDuration: 1)
        attachScreenshot(named: name + " after pull")
        XCTAssertEqual(canvas.frame.height, height, accuracy: 2, name)
    }

    func testCaptureDefaultTableSpacing() throws {
        try testOpenMessagesExtensionAndCaptureCleanSetupGameplaySlice()
        var turnBoardFrame: CGRect?
        for (title, fixture) in [
            ("Turn", "turn-after-roll"), ("Wait", "waiting-on-alice"),
            ("Offer", "trade-offer"), ("Discard Wait", "waiting-on-discard"),
            ("Discard Now", "pending-discard"), ("Robber Move", "robber-move"),
            ("Robber Victim", "robber-victim"), ("End", "game-over")
        ] {
            restoreUXLabChrome()
            let next = messages.buttons["uls.uxLab.nextTable.\(fixture)"].firstMatch
            XCTAssertTrue(waitForHittable(next, timeout: 5), title)
            next.tap()
            XCTAssertTrue(messages.buttons["uls.uxLab.toggle"].firstMatch.waitForNonExistence(timeout: 4))
            attachScreenshot(named: "Table spacing - \(title)")
            let canvas = turnElement(identifier: "uls.host.usableCanvas", labels: [])
            let board = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
            XCTAssertTrue(board.waitForExistence(timeout: 4))
            let frame = board.frame
            assertElement(board, isContainedIn: canvas.frame, message: title)
            if fixture == "game-over" { continue }
            if let turnBoardFrame {
                assertFrame(of: board, matches: turnBoardFrame, message: "Keep the regular board fit in \(title)")
            } else {
                turnBoardFrame = frame
            }
            let bank = messages.buttons["uls.tabletop.bankRack"].firstMatch
            let settings = messages.buttons["uls.tabletop.settings"].firstMatch
            XCTAssertTrue(bank.exists && settings.exists)
            XCTAssertLessThanOrEqual(settings.frame.maxY, bank.frame.minY + 1, title)
            XCTAssertLessThanOrEqual(bank.frame.maxY, frame.minY + 1, title)
            if fixture == "pending-discard" {
                let discard = messages.buttons["uls.discard.hand.wood"].firstMatch
                XCTAssertTrue(discard.exists)
                XCTAssertGreaterThanOrEqual(discard.frame.minY - frame.maxY, 4, title)
                continue
            }
            let wood = turnElement(identifier: "uls.physicalProps.handCard.wood", labels: [])
            XCTAssertTrue(wood.exists)
            XCTAssertGreaterThanOrEqual(wood.frame.minY - frame.maxY, 2, title)
            if fixture == "waiting-on-alice" {
                checkLocalPull(canvas, name: "Board", start: 0.4)
                board.pinch(withScale: 1.2, velocity: 0.6)
                assertFrame(of: board, matches: frame, message: "Local gestures preserve board fit")
            } else if fixture == "trade-offer" {
                let banner = messages.buttons["uls.trade.pendingBanner"].firstMatch
                XCTAssertTrue(waitForHittable(banner, timeout: 5))
                assertMinimumTarget(banner, message: "Offer review is tappable")
                assertElement(banner, isContainedIn: canvas.frame, message: "Offer inside Messages")
                XCTAssertGreaterThanOrEqual(banner.frame.minY - wood.frame.maxY, 2)
                let trade = messages.buttons["uls.turnObject.trade"].firstMatch
                XCTAssertTrue(trade.isHittable && trade.isEnabled)
                XCTAssertLessThanOrEqual(banner.frame.maxX, trade.frame.minX + 1)
                let mount = boardMountIdentity(of: board)
                banner.tap()
                XCTAssertTrue(messages.buttons["Accept"].firstMatch.waitForExistence(timeout: 5))
                assertFrame(of: board, matches: frame, message: "Review preserves the board")
                messages.buttons["uls.preview.incoming.close"].firstMatch.tap()
                XCTAssertTrue(banner.waitForExistence(timeout: 5))
                XCTAssertEqual(boardMountIdentity(of: board), mount)
            }
        }
    }

    func testOpenMessagesExtensionAndCaptureCleanSetupGameplaySlice() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadCleanSetupGameplaySlice()

        XCTAssertTrue(
            turnElement(
                identifier: "uls.setup.status",
                labels: ["Place Your First Settlement"]
            ).waitForExistence(timeout: 8),
            "Expected the setup gameplay fixture to render."
        )
        let heading = turnElement(identifier: "uls.setup.status", labels: [])
        let info = messages.buttons["uls.setupHelp.info"].firstMatch
        XCTAssertTrue(info.isHittable)
        assertMinimumTarget(info, message: "Keep the setup help target")
        XCTAssertEqual(info.frame.midY, heading.frame.midY, accuracy: 2)
        XCTAssertGreaterThanOrEqual(info.frame.minX - heading.frame.maxX, 3)
        let orderRail = turnElement(identifier: "uls.setup.orderRail", labels: [])
        XCTAssertTrue(
            orderRail.waitForExistence(timeout: 4),
            "Expected setup snake order to render."
        )
        XCTAssertEqual(
            orderRail.value as? String,
            "3 placement slots shown",
            "Expected setup order to show the current player and the next two slots."
        )
        let pieceRail = turnElement(identifier: "uls.setup.pieceRail", labels: [])
        XCTAssertTrue(
            pieceRail.waitForExistence(timeout: 4),
            "Expected settlement and road setup steps to render."
        )
        XCTAssertEqual(pieceRail.value as? String, "1 settlement and 1 road")
        let instruction = turnElement(identifier: "uls.setup.instruction", labels: [])
        XCTAssertTrue(instruction.waitForExistence(timeout: 4))
        XCTAssertGreaterThanOrEqual(orderRail.frame.minY - instruction.frame.maxY, 6)
        let shell = turnElement(identifier: "uls.tabletop.shell", labels: [])
        XCTAssertGreaterThanOrEqual(shell.frame.maxY - pieceRail.frame.maxY, 20)
        let setupBoard = turnElement(identifier: "uls.tabletop.board", labels: [])
        XCTAssertGreaterThanOrEqual(setupBoard.frame.minY - orderRail.frame.maxY, 6)
        let settlement = turnElement(identifier: "uls.setup.piece.settlement", labels: [])
        let road = turnElement(identifier: "uls.setup.piece.road", labels: [])
        _ = assertTabletopLayoutContract(
            board: setupBoard,
            bottomRegion: pieceRail,
            cornerOceanExtension: 48,
            interactiveElements: [settlement, road]
        )
        XCTAssertFalse(
            messages.buttons["uls.uxLab.toggle"].firstMatch.exists,
            "Expected UX Lab chrome to be hidden for the clean gameplay screenshot."
        )
        attachScreenshot(named: "Setup Flow 1 - Place Settlement")

        restoreUXLabChrome()
        activateUXLabQuickState(
            title: "Setup Road",
            identifier: "uls.uxLab.cleanShot.setupRoadPlacement"
        )
        XCTAssertTrue(
            turnElement(
                identifier: "uls.setup.status",
                labels: ["Connect Your First Road"]
            ).waitForExistence(timeout: 8),
            "Expected the connected-road setup state to render."
        )
        XCTAssertEqual(
            turnElement(identifier: "uls.setup.piece.road", labels: []).value as? String,
            "Place now"
        )
        XCTAssertEqual(info.frame.midY, heading.frame.midY, accuracy: 2)
        XCTAssertGreaterThanOrEqual(info.frame.minX - heading.frame.maxX, 3)
        XCTAssertGreaterThanOrEqual(orderRail.frame.minY - instruction.frame.maxY, 6)
        attachScreenshot(named: "Setup Flow 2 - Connect Road")

        restoreUXLabChrome()
        activateUXLabQuickState(
            title: "Setup Handoff",
            identifier: "uls.uxLab.cleanShot.setupHandoff"
        )
        XCTAssertTrue(
            turnElement(
                identifier: "uls.startTurn.surface",
                labels: ["Start of turn"]
            ).waitForExistence(timeout: 8),
            "Expected authoritative setup completion to hand off to the first turn."
        )
        attachScreenshot(named: "Setup Flow 3 - First Turn")
    }

    func testOpenMessagesExtensionAndCaptureStartOfTurnComparison() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadStartTurnGameplaySlice()

        let startSurface = turnElement(
            identifier: "uls.startTurn.surface",
            labels: ["Start of turn"]
        )
        let devCards = turnElement(
            identifier: "uls.startTurn.devCards",
            labels: ["Dev Cards"]
        )
        let roll = turnElement(
            identifier: "uls.startTurn.roll",
            labels: ["Roll dice"]
        )
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let boardHost = turnElement(
            identifier: "uls.tabletop.boardHost",
            labels: ["Live game board host"]
        )

        XCTAssertTrue(startSurface.waitForExistence(timeout: 8))
        XCTAssertTrue(devCards.waitForExistence(timeout: 4))
        XCTAssertTrue(roll.waitForExistence(timeout: 4))
        XCTAssertTrue(board.waitForExistence(timeout: 4))
        XCTAssertTrue(boardHost.waitForExistence(timeout: 4))
        XCTAssertGreaterThanOrEqual(devCards.frame.width, 44)
        XCTAssertGreaterThanOrEqual(devCards.frame.height, 44)
        XCTAssertGreaterThanOrEqual(roll.frame.width, 44)
        XCTAssertGreaterThanOrEqual(roll.frame.height, 44)
        let boardFrame = board.frame
        let boardHostValue = String(describing: boardHost.value)
        attachScreenshot(named: "Start of Turn - Dev or Roll")

        devCards.tap()
        let chooser = turnElement(
            identifier: "uls.startTurn.devChooser",
            labels: ["Playable pre-roll Dev Cards"]
        )
        XCTAssertTrue(chooser.waitForExistence(timeout: 4))
        XCTAssertEqual(board.frame, boardFrame)
        XCTAssertEqual(String(describing: boardHost.value), boardHostValue)
        attachScreenshot(named: "Start of Turn - Dev Chooser")
    }

    func testCaptureNotPrimaryPlayerOrdinaryWaiting() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadNotPrimaryWaitingSlice()

        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let publicRail = turnElement(identifier: "uls.turn.publicRail", labels: [])
        let status = turnElement(identifier: "uls.turn.status", labels: ["Maya's Turn"])
        let hand = turnElement(identifier: "uls.physicalProps.hand", labels: ["Hand"])

        XCTAssertTrue(board.waitForExistence(timeout: 8))
        XCTAssertTrue(publicRail.waitForExistence(timeout: 4))
        XCTAssertTrue(status.waitForExistence(timeout: 4))
        XCTAssertTrue(hand.waitForExistence(timeout: 4))
        XCTAssertGreaterThanOrEqual(hand.frame.width, 44)
        XCTAssertGreaterThanOrEqual(hand.frame.height, 44)
        XCTAssertGreaterThanOrEqual(hand.frame.minX, board.frame.minX)
        XCTAssertLessThanOrEqual(hand.frame.maxX, board.frame.maxX)
        XCTAssertFalse(messages.buttons["uls.turnObject.build"].firstMatch.exists)
        XCTAssertFalse(messages.buttons["uls.turnObject.trade"].firstMatch.exists)
        XCTAssertFalse(messages.buttons["uls.turnObject.endTurn"].firstMatch.exists)
        let actionSpread = turnElement(
            identifier: "uls.physicalProps.actionSpread",
            labels: [],
            timeout: 1
        )
        if actionSpread.exists {
            hand.tap()
        }
        XCTAssertTrue(
            actionSpread.waitForNonExistence(timeout: 4),
            "Ordinary waiting should begin with an empty action well."
        )
        attachScreenshot(named: "Not Primary Player - Ordinary Waiting")
    }

    func testCaptureNotPrimaryPlayerIncomingTrade() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadNotPrimaryOfferSlice()

        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let boardHost = turnElement(
            identifier: "uls.tabletop.boardHost",
            labels: ["Live game board host"]
        )
        let trade = turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"])
        let hand = turnElement(identifier: "uls.physicalProps.hand", labels: ["Hand"])
        XCTAssertTrue(board.waitForExistence(timeout: 8))
        XCTAssertTrue(boardHost.waitForExistence(timeout: 4))
        XCTAssertTrue(trade.waitForExistence(timeout: 4))
        XCTAssertTrue(hand.waitForExistence(timeout: 4))
        XCTAssertEqual((hand.frame.midX + trade.frame.midX) / 2, board.frame.midX, accuracy: 2)
        let boardFrame = board.frame
        let boardHostValue = String(describing: boardHost.value)

        trade.tap()
        let offerPrompt = turnElement(
            identifier: "",
            labels: ["Review the Offer", "Answer the Trade Offer"]
        )
        let offer = turnElement(identifier: "uls.turn.tradeSurface", labels: [])
        let accept = messages.buttons["Accept"].firstMatch
        let decline = messages.buttons["Decline"].firstMatch
        let counter = messages.buttons["Counter"].firstMatch
        XCTAssertTrue(offerPrompt.waitForExistence(timeout: 4))
        XCTAssertTrue(offer.waitForExistence(timeout: 4))
        XCTAssertTrue(accept.waitForExistence(timeout: 4))
        XCTAssertTrue(decline.waitForExistence(timeout: 4))
        XCTAssertTrue(counter.waitForExistence(timeout: 4))
        for action in [accept, decline, counter] {
            XCTAssertGreaterThanOrEqual(action.frame.width, 44)
            XCTAssertGreaterThanOrEqual(action.frame.height, 44)
            XCTAssertLessThanOrEqual(
                action.frame.maxY,
                trade.frame.minY,
                "Trade response must remain above the physical prop rail."
            )
        }
        assertFrame(of: board, matches: boardFrame, message: "Board moved for incoming trade.")
        XCTAssertEqual(String(describing: boardHost.value), boardHostValue)
        attachScreenshot(named: "Not Primary Player - Incoming Trade")
    }

    func testCaptureNotPrimaryPlayerMultiTypeIncomingTrade() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadNotPrimaryMultiTypeOfferSlice()

        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let boardHost = turnElement(
            identifier: "uls.tabletop.boardHost",
            labels: ["Live game board host"]
        )
        let trade = turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"])
        let hand = turnElement(identifier: "uls.physicalProps.hand", labels: ["Hand"])
        XCTAssertTrue(board.waitForExistence(timeout: 8))
        XCTAssertTrue(boardHost.waitForExistence(timeout: 4))
        XCTAssertTrue(trade.waitForExistence(timeout: 4))
        XCTAssertTrue(hand.waitForExistence(timeout: 4))
        XCTAssertEqual((hand.frame.midX + trade.frame.midX) / 2, board.frame.midX, accuracy: 2)
        let boardFrame = board.frame
        let boardHostValue = String(describing: boardHost.value)

        trade.tap()
        let offerPrompt = turnElement(
            identifier: "",
            labels: ["Review the Offer", "Answer the Trade Offer"]
        )
        let offer = turnElement(identifier: "uls.turn.tradeSurface", labels: [])
        XCTAssertTrue(offerPrompt.waitForExistence(timeout: 4))
        XCTAssertTrue(offer.waitForExistence(timeout: 4))
        XCTAssertTrue(offer.label.contains("1 Wood"))
        XCTAssertTrue(offer.label.contains("2 Sheep"))
        XCTAssertTrue(offer.label.contains("1 Wheat"))
        XCTAssertTrue(offer.label.contains("2 Brick"))
        XCTAssertTrue(offer.label.contains("1 Ore"))

        for action in [
            messages.buttons["Accept"].firstMatch,
            messages.buttons["Decline"].firstMatch,
            messages.buttons["Counter"].firstMatch,
        ] {
            XCTAssertTrue(action.waitForExistence(timeout: 4))
            XCTAssertGreaterThanOrEqual(action.frame.width, 44)
            XCTAssertGreaterThanOrEqual(action.frame.height, 44)
            XCTAssertLessThanOrEqual(action.frame.maxY, trade.frame.minY)
        }
        assertFrame(of: board, matches: boardFrame, message: "Board moved for multi-type trade.")
        XCTAssertEqual(String(describing: boardHost.value), boardHostValue)
        attachScreenshot(named: "Not Primary Player - Multi-Type Incoming Trade")
    }

    func testCaptureNotPrimaryPlayerWaitingOnDiscard() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadNotPrimaryDiscardWaitingSlice()

        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let publicRail = turnElement(identifier: "uls.turn.publicRail", labels: [])
        let prompt = turnElement(identifier: "", labels: ["Waiting for Other Players"])
        let hand = turnElement(identifier: "uls.physicalProps.hand", labels: ["Hand"])
        XCTAssertTrue(board.waitForExistence(timeout: 8))
        XCTAssertTrue(publicRail.waitForExistence(timeout: 4))
        XCTAssertTrue(prompt.waitForExistence(timeout: 4))
        XCTAssertTrue(hand.waitForExistence(timeout: 4))
        XCTAssertGreaterThanOrEqual(hand.frame.minX, board.frame.minX)
        XCTAssertLessThanOrEqual(hand.frame.maxX, board.frame.maxX)
        XCTAssertFalse(messages.buttons["Publish Discard"].firstMatch.exists)
        XCTAssertFalse(
            turnElement(identifier: "uls.physicalProps.actionSpread", labels: [], timeout: 1).exists,
            "Discard waiting should begin with the inspection hand closed."
        )
        attachScreenshot(named: "Not Primary Player - Waiting on Discard")
    }

    func testCaptureActionableDiscardComposer() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()

        openUXLabPanel()
        let flatOcean = turnElement(
            identifier: "uls.uxLab.oceanStyle.flat",
            labels: ["Flat"]
        )
        XCTAssertTrue(flatOcean.waitForExistence(timeout: 4))
        flatOcean.tap()

        loadTurnGameplaySlice()
        let normalTurnBoard = turnElement(identifier: "uls.tabletop.board", labels: [])
        XCTAssertTrue(normalTurnBoard.waitForExistence(timeout: 8))
        let normalTurnBoardFrame = normalTurnBoard.frame
        attachScreenshot(named: "Normal Turn - Board Reference")

        restoreUXLabChrome()
        openUXLabPanel()
        activateUXLabQuickState(
            title: "Discard Now",
            identifier: "uls.uxLab.cleanShot.pendingDiscard"
        )

        let surface = turnElement(identifier: "uls.discard.surface", labels: [])
        let progress = turnElement(identifier: "uls.discard.progress", labels: [])
        let submit = messages.buttons["uls.discard.submit"].firstMatch
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let physicalTopBar = turnElement(identifier: "uls.turn.topBar", labels: [])
        let legacyShelf = messages.descendants(matching: .any)
            .matching(identifier: "uls.overlayShelf")
            .firstMatch
        let wood = messages.buttons["uls.discard.hand.wood"].firstMatch
        let brick = messages.buttons["uls.discard.hand.brick"].firstMatch
        let wheat = messages.buttons["uls.discard.hand.wheat"].firstMatch
        let selectedWood = messages.buttons["uls.discard.selection.wood"].firstMatch

        XCTAssertTrue(surface.waitForExistence(timeout: 8))
        XCTAssertTrue(progress.waitForExistence(timeout: 4))
        XCTAssertTrue(submit.waitForExistence(timeout: 4))
        XCTAssertEqual(submit.label, "Confirm")
        XCTAssertTrue(board.waitForExistence(timeout: 4))
        XCTAssertTrue(physicalTopBar.waitForExistence(timeout: 4))
        XCTAssertEqual(
            board.frame,
            normalTurnBoardFrame,
            "Forced discard must preserve the normal-turn board frame."
        )
        XCTAssertFalse(
            turnElement(identifier: "uls.turn.objectRail", labels: [], timeout: 1).exists,
            "The visible discard hand replaces the redundant standalone Hand prop."
        )
        XCTAssertFalse(legacyShelf.exists)
        XCTAssertTrue(wood.waitForExistence(timeout: 4))
        XCTAssertTrue(brick.waitForExistence(timeout: 4))
        XCTAssertTrue(wheat.waitForExistence(timeout: 4))
        XCTAssertEqual(progress.value as? String, "0 of 5 selected")
        XCTAssertFalse(submit.isEnabled)
        XCTAssertGreaterThanOrEqual(wood.frame.width, 44)
        XCTAssertGreaterThanOrEqual(wood.frame.height, 44)
        XCTAssertGreaterThanOrEqual(submit.frame.height, 44)
        XCTAssertEqual(submit.frame.midY, wood.frame.midY, accuracy: 2)

        let boardFrame = board.frame
        wood.tap()
        wood.tap()
        wood.tap()
        brick.tap()
        brick.tap()

        XCTAssertEqual(progress.value as? String, "5 of 5 selected")
        XCTAssertTrue(submit.isEnabled)
        XCTAssertTrue(selectedWood.waitForExistence(timeout: 2))
        XCTAssertGreaterThanOrEqual(selectedWood.frame.width, 44)
        XCTAssertGreaterThanOrEqual(selectedWood.frame.height, 44)
        XCTAssertEqual(selectedWood.value as? String, "3 selected")
        XCTAssertLessThanOrEqual(
            wood.frame.maxY,
            selectedWood.frame.minY,
            "Discard controls must reserve their own row instead of clipping across the hand cards."
        )
        XCTAssertLessThanOrEqual(selectedWood.frame.maxY, surface.frame.maxY)
        XCTAssertEqual(board.frame, boardFrame)

        selectedWood.tap()
        XCTAssertEqual(progress.value as? String, "4 of 5 selected")
        XCTAssertEqual(selectedWood.value as? String, "2 selected")
        XCTAssertFalse(submit.isEnabled)

        wheat.tap()
        XCTAssertEqual(progress.value as? String, "5 of 5 selected")
        XCTAssertTrue(submit.isEnabled)
        XCTAssertEqual(board.frame, boardFrame)
        _ = assertTabletopLayoutContract(
            board: board,
            bottomRegion: surface,
            interactiveElements: [wood, brick, wheat, submit]
        )
        attachScreenshot(named: "Discard - Ready to Submit")
    }

    func testSettleStartOfTurnChoiceForDirectStill() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadStartTurnGameplaySlice()
        XCTAssertTrue(
            turnElement(identifier: "uls.startTurn.surface", labels: ["Start of turn"])
                .waitForExistence(timeout: 8)
        )
    }

    func testSettleStartOfTurnDevChooserForDirectStill() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadStartTurnGameplaySlice()
        let devCards = turnElement(
            identifier: "uls.startTurn.devCards",
            labels: ["Dev Cards"]
        )
        XCTAssertTrue(devCards.waitForExistence(timeout: 8))
        restoreUXLabChrome()
        activateUXLabQuickState(
            title: "Start Dev",
            identifier: "uls.uxLab.cleanShot.turnNeedsRollDevChooser.menu"
        )
        XCTAssertTrue(
            turnElement(
                identifier: "uls.startTurn.devChooser",
                labels: ["Playable pre-roll Dev Cards"]
            )
            .waitForExistence(timeout: 4)
        )
    }

    func testExerciseStartOfTurnRollForDirectVideo() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadStartTurnGameplaySlice()
        let roll = turnElement(
            identifier: "uls.startTurn.roll",
            labels: ["Roll dice"]
        )
        XCTAssertTrue(roll.waitForExistence(timeout: 8))
        roll.tap()
        Thread.sleep(forTimeInterval: 1.2)
    }

    func testGameplayActionRollCommitsCanonicalState() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadStartTurnGameplaySlice()

        let before = gameplayActionEvidenceValue()
        XCTAssertTrue(before.contains("rev=8"))
        let roll = turnElement(identifier: "uls.startTurn.roll", labels: ["Roll dice"])
        XCTAssertTrue(roll.waitForExistence(timeout: 8))
        roll.tap()

        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 8)
        XCTAssertTrue(after.contains("rev=9"), after)
        XCTAssertTrue(after.contains("status=Published roll"), after)
        XCTAssertFalse(after.contains("step=needsRoll"), after)
        attachGameplayActionEvidence(name: "Roll", before: before, after: after)
    }

    func testGameplayActionDiscardCommitsCanonicalState() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadActionableDiscardSlice()

        let before = gameplayActionEvidenceValue()
        let wood = messages.buttons["uls.discard.hand.wood"].firstMatch
        let brick = messages.buttons["uls.discard.hand.brick"].firstMatch
        let submit = messages.buttons["uls.discard.submit"].firstMatch
        XCTAssertTrue(wood.waitForExistence(timeout: 8))
        XCTAssertTrue(brick.waitForExistence(timeout: 4))
        wood.tap()
        wood.tap()
        wood.tap()
        brick.tap()
        brick.tap()
        XCTAssertTrue(submit.isEnabled)
        submit.tap()

        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("rev=12"), after)
        XCTAssertTrue(after.contains("status=Published discard"), after)
        XCTAssertTrue(after.contains("submitted=1/1 [host]"), after)
        XCTAssertTrue(after.contains("step=needsRobberMove"), after)
        attachGameplayActionEvidence(name: "Discard", before: before, after: after)
    }

    func testGameplayActionEndTurnCommitsCanonicalState() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        openUXLabPanel()
        activateDirectCleanState(
            identifier: "uls.uxLab.cleanShot.endTurnAction.direct",
            label: "Clean end turn action"
        )

        let before = gameplayActionEvidenceValue()
        let end = turnElement(identifier: "uls.turnObject.endTurn", labels: ["End", "End Turn"])
        XCTAssertTrue(end.waitForExistence(timeout: 8))
        end.tap()
        let confirmation = turnElement(identifier: "uls.turn.endConfirmation", labels: [])
        XCTAssertTrue(confirmation.waitForExistence(timeout: 4))
        let confirm = messages.buttons["uls.turn.endConfirmation.confirm"].firstMatch
        XCTAssertTrue(confirm.waitForExistence(timeout: 4))
        XCTAssertTrue(confirm.isHittable)
        confirm.tap()

        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("rev=10"), after)
        XCTAssertTrue(after.contains("current=alice"), after)
        XCTAssertTrue(after.contains("status=Published end turn"), after)
        attachGameplayActionEvidence(name: "End Turn", before: before, after: after)
    }

    func testGameplayActionMaritimeTradeCommitsCanonicalState() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadTurnGameplaySlice()
        let teachingClose = messages.buttons["uls.purchase.close"].firstMatch
        if teachingClose.waitForExistence(timeout: 2) { teachingClose.tap() }

        let before = gameplayActionEvidenceValue()
        let trade = turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"])
        XCTAssertTrue(trade.waitForExistence(timeout: 8))
        trade.tap()
        let maritime = messages.buttons["Bank or Port"].firstMatch
        XCTAssertTrue(maritime.waitForExistence(timeout: 4))
        maritime.tap()
        let confirm = messages.buttons["uls.physicalTrade.confirmMaritime"].firstMatch
        XCTAssertTrue(confirm.waitForExistence(timeout: 4))
        confirm.tap()

        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("rev=10"), after)
        XCTAssertTrue(after.contains("status=Published maritime trade"), after)
        attachGameplayActionEvidence(name: "Maritime Trade", before: before, after: after)
    }

    func testPreviewHostLayoutProbe() throws {
        openUnluckySevensExtension()
        let compactTop = messages.staticTexts["uls.host.probeTop"].firstMatch
        XCTAssertTrue(compactTop.waitForExistence(timeout: 5))
        let uiMarker = messages.descendants(matching: .any)["uls.host.uikitGeometry"].firstMatch
        let compact = XCTAttachment(string: "UIKit=\(uiMarker.value ?? "missing"); UIKitMarker=\(uiMarker.frame); top=\(compactTop.frame)")
        compact.name = "Compact root containment"
        compact.lifetime = .keepAlways
        add(compact)
        XCTAssertGreaterThanOrEqual(compactTop.frame.minY, uiMarker.frame.minY - 2, "SwiftUI top must stay inside independently measured UIKit host.")
        messages.buttons["uls.host.probeExpand"].firstMatch.tap()
        let canvasState = messages.descendants(matching: .any)["uls.host.usableCanvas"].firstMatch
        let expanded = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
            canvasState.frame.height > self.messages.frame.height * 0.65
        }, object: canvasState)
        XCTAssertEqual(XCTWaiter.wait(for: [expanded], timeout: 8), .completed)
        let top = messages.staticTexts["uls.host.probeTop"].firstMatch
        XCTAssertTrue(top.waitForExistence(timeout: 8))
        let geometry = messages.descendants(matching: .any)["uls.host.uikitGeometry"].firstMatch
        let canvas = messages.descendants(matching: .any)["uls.host.usableCanvas"].firstMatch
        let attachment = XCTAttachment(string: "UIKit=\(geometry.value ?? "missing"); canvas=\(canvas.frame); top=\(top.frame); \(currentHostDiagnosticValue())")
        attachment.name = "Minimal host geometry"
        attachment.lifetime = .keepAlways
        add(attachment)
        attachScreenshot(named: "Minimal host markers")
        XCTAssertEqual(canvas.frame.minY, geometry.frame.minY, accuracy: 2)
        XCTAssertEqual(top.frame.minY, canvas.frame.minY, accuracy: 2)
        let bottom = messages.staticTexts["uls.host.probeBottom"].firstMatch
        XCTAssertEqual(bottom.frame.maxY, canvas.frame.maxY, accuracy: 2)
        assertElement(canvas, isContainedIn: messages.frame, message: "Host markers stay inside Messages")
    }

    func testPreviewNewKnightTiming() throws {
        try verifyDevTimingPreview(title: "Preview new Knight", isVictoryPoint: false)
    }

    func testPreviewNewVictoryPointTiming() throws {
        try verifyDevTimingPreview(title: "Preview new Victory Point", isVictoryPoint: true)
    }

    private func verifyDevTimingPreview(title: String, isVictoryPoint: Bool) throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: title)
        hideUXLabChromeWithoutChangingFixture()
        let surface = messages.descendants(matching: .any)["uls.preview.devTiming.surface"].firstMatch
        XCTAssertTrue(surface.waitForExistence(timeout: 5))
        let before = gameplayActionEvidenceValue()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let frame = board.frame
        let mount = boardMountIdentity(of: host)
        let settings = turnElement(identifier: "", labels: ["Settings"])
        XCTAssertGreaterThan(settings.frame.minY, 100)
        attachScreenshot(named: isVictoryPoint ? "New Victory Point timing" : "New Knight timing")
        let buttonID = isVictoryPoint ? "uls.preview.devTiming.disableTutorials" : "uls.preview.devTiming.dismiss"
        messages.buttons[buttonID].firstMatch.tap()
        XCTAssertTrue(surface.waitForNonExistence(timeout: 5))
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        assertFrame(of: board, matches: frame, message: "Timing guidance must not move the board.")
        XCTAssertEqual(boardMountIdentity(of: host), mount)
    }

    func testPreviewCompactBuildGuide() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Preview Build costs")
        hideUXLabChromeWithoutChangingFixture()
        let road = messages.buttons["uls.preview.guide.Road"].firstMatch
        XCTAssertTrue(road.waitForExistence(timeout: 5))
        for title in ["Settlement", "City", "Dev Card"] {
            XCTAssertTrue(messages.buttons["uls.preview.guide.\(title)"].firstMatch.isHittable)
        }
        let before = gameplayActionEvidenceValue()
        attachScreenshot(named: "Preview - Compact Build and Buy guide")
        road.tap()
        XCTAssertEqual(road.value as? String, "Selected")
        let hide = messages.buttons["uls.preview.guide.hideTip"].firstMatch
        hide.tap()
        XCTAssertEqual(hide.value as? String, "Checked")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        verifyPreviewTutorialDisable(captureTabletop: false)
    }

    func testPreviewBuildCosts() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Preview Build costs")
        hideUXLabChromeWithoutChangingFixture()
        XCTAssertTrue(messages.buttons["uls.preview.guide.Road"].firstMatch.waitForExistence(timeout: 5))
        attachScreenshot(named: "Preview - Build costs")
        verifyPreviewTutorialDisable(captureTabletop: false)
    }

    func testPreviewDevPurchase() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Preview Dev purchase")
        hideUXLabChromeWithoutChangingFixture()
        XCTAssertTrue(messages.staticTexts["Buy Dev Card"].firstMatch.waitForExistence(timeout: 5))
        attachScreenshot(named: "Preview - Buy Dev Card")
        verifyPreviewTutorialDisable(captureTabletop: true)
    }

    private func verifyPreviewTutorialDisable(captureTabletop: Bool) {
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        XCTAssertTrue(board.waitForExistence(timeout: 5))
        let originalFrame = board.frame
        let originalMount = boardMountIdentity(of: host)
        let before = gameplayActionEvidenceValue()
        let settings = turnElement(identifier: "", labels: ["Settings"])
        XCTAssertTrue(settings.exists)
        let canvas = messages.descendants(matching: .any)["uls.host.usableCanvas"].firstMatch
        let shell = messages.descendants(matching: .any)["uls.tabletop.shell"].firstMatch
        let uiGeometry = messages.descendants(matching: .any)["uls.host.uikitGeometry"].firstMatch.value ?? "missing"
        let diagnostic = XCTAttachment(string: "UIKit=\(uiGeometry); canvas=\(canvas.frame); shell=\(shell.frame); settings=\(settings.frame); \(currentHostDiagnosticValue())")
        diagnostic.name = "Preview framing diagnostics"
        diagnostic.lifetime = .keepAlways
        add(diagnostic)
        XCTAssertGreaterThan(settings.frame.minY, 100, "Header must not be clipped above the Messages sheet.")
        let disable = messages.buttons["uls.preview.purchase.disableTutorials"].firstMatch
        XCTAssertTrue(disable.waitForExistence(timeout: 5))
        disable.tap()
        XCTAssertTrue(disable.waitForNonExistence(timeout: 5))
        assertFrame(of: board, matches: originalFrame, message: "Disabling tutorial panels must not move the board.")
        XCTAssertEqual(boardMountIdentity(of: host), originalMount)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        let bank = messages.buttons["uls.tabletop.bankRack"].firstMatch
        XCTAssertTrue(bank.isHittable)
        XCTAssertTrue(messages.buttons["uls.tabletop.devDeck"].firstMatch.isHittable)
        if captureTabletop { attachScreenshot(named: "Preview - Tutorial pop-ups disabled") }
        bank.tap()
        XCTAssertTrue((bank.value as? String ?? "").contains("supply"))
        settings.tap()
        let toggle = messages.switches["uls.settings.previewTutorialPopups"].firstMatch
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        XCTAssertEqual(toggle.value as? String, "0")
        toggle.tap()
        messages.buttons["Done"].firstMatch.tap()
        XCTAssertTrue(disable.waitForExistence(timeout: 5))
        assertFrame(of: board, matches: originalFrame, message: "Re-enabling tutorials must preserve board position.")
        XCTAssertEqual(boardMountIdentity(of: host), originalMount)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testPreviewUnavailableDevPurchase() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Preview unavailable Dev")
        hideUXLabChromeWithoutChangingFixture()
        XCTAssertTrue(messages.staticTexts["Need 1 ore"].firstMatch.waitForExistence(timeout: 5))
        attachScreenshot(named: "Preview - Unavailable Dev Card")
    }

    func testPreRollMonopolyResourceFlow() {
        verifyPreRollResourceFlow(kind: "monopoly", status: "Published monopoly play")
    }

    func testPreRollYearOfPlentyResourceFlow() {
        verifyPreRollResourceFlow(kind: "yearOfPlenty", status: "Published year-of-plenty play")
    }

    private func verifyPreRollResourceFlow(kind: String, status: String) {
        openUnluckySevensExtension()
        loadDirectGameplayActionFixture(
            identifier: "uls.uxLab.cleanShot.preRollExpanded.direct",
            label: "Clean expanded pre-roll with Dev Cards"
        )
        prepareExpandedScreenshot(expansionAlreadyRequested: true)
        let dev = messages.buttons["uls.startTurn.devCards"].firstMatch
        let roll = messages.buttons["uls.startTurn.roll"].firstMatch
        let card = messages.buttons["uls.physicalProps.devCard.\(kind)"].firstMatch
        let cancel = messages.buttons["uls.physicalProps.devResourceCancel"].firstMatch
        let play = messages.buttons["uls.physicalProps.devResourceConfirm"].firstMatch
        let picker = messages.descendants(matching: .any)["uls.physicalProps.devResourceSpread"].firstMatch
        XCTAssertTrue(waitForHittable(dev, timeout: 8))
        dev.tap()
        XCTAssertTrue(waitForHittable(card, timeout: 8))
        let before = gameplayActionEvidenceValue()
        XCTAssertEqual(evidenceField("step", in: before), "needsRoll")
        XCTAssertEqual(evidenceField("rev", in: before), "8")
        card.tap()
        XCTAssertTrue(waitForHittable(cancel, timeout: 5))
        XCTAssertTrue(picker.exists && play.exists && !play.isEnabled)
        XCTAssertFalse(roll.exists)
        selectDevResource(prefix: "Wood,")
        XCTAssertEqual(play.isEnabled, kind == "monopoly")
        attachScreenshot(named: "Pre-roll \(kind) resource selection")
        cancel.tap()
        XCTAssertTrue(waitForHittable(card, timeout: 5))
        XCTAssertTrue(roll.isHittable)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        card.tap()
        XCTAssertTrue(waitForHittable(cancel, timeout: 5))
        XCTAssertFalse(play.isEnabled)
        selectDevResource(prefix: "Wood,")
        if kind == "yearOfPlenty" { selectDevResource(prefix: "Brick,") }
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        confirmDevResourceSelection()
        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertEqual(evidenceField("rev", in: after), "9")
        XCTAssertEqual(evidenceField("step", in: after), "needsRoll")
        XCTAssertEqual(evidenceField("status", in: after), status + " rev9")
        XCTAssertTrue(after.contains(kind == "monopoly" ? "m:0, yop:1" : "m:1, yop:0"), after)
        XCTAssertTrue(waitForHittable(roll, timeout: 5))
        XCTAssertFalse(picker.exists || dev.exists)
        attachGameplayActionEvidence(name: "Pre-roll \(kind)", before: before, after: after)
        attachScreenshot(named: "Roll after \(kind)")
    }

    func testPreRollMapInspectionPreservesDevChoices() throws {
        try verifyProductionMapInspection(withDev: true, capturePrompt: true, captureMap: true)
    }

    func testPreRollMapInspectionExpandsCompactRollOnly() throws {
        try verifyProductionMapInspection(withDev: false, capturePrompt: true, captureMap: true)
    }

    func testPreRollMapInspectionAtAccessibilitySize() throws {
        try verifyProductionMapInspection(withDev: true, capturePrompt: false, captureMap: true)
    }

    private func verifyProductionMapInspection(withDev: Bool, capturePrompt: Bool, captureMap: Bool) throws {
        openUnluckySevensExtension()
        if withDev {
            loadDirectGameplayActionFixture(
                identifier: "uls.uxLab.cleanShot.preRollExpanded.direct",
                label: "Clean expanded pre-roll with Dev Cards"
            )
            prepareExpandedScreenshot(expansionAlreadyRequested: true)
        } else {
            assertLaunchFixtureLoaded(title: "Turn needs roll only")
            hideUXLabChromeWithoutChangingFixture()
            let canvas = messages.descendants(matching: .any)["uls.host.usableCanvas"].firstMatch
            XCTAssertTrue(String(describing: canvas.value).contains("style=compact"), "Exercise a real compact entry.")
        }
        let inspect = messages.buttons["uls.preRoll.map.inspect"].firstMatch
        let back = messages.buttons["uls.preRoll.map.return"].firstMatch
        let roll = messages.buttons["uls.startTurn.roll"].firstMatch
        let dev = messages.buttons["uls.startTurn.devCards"].firstMatch
        XCTAssertTrue(waitForHittable(inspect, timeout: 5))
        XCTAssertTrue(roll.exists)
        XCTAssertEqual(dev.exists, withDev)
        let before = gameplayActionEvidenceValue()
        if capturePrompt {
            XCTAssertTrue(roll.isHittable)
            XCTAssertGreaterThanOrEqual(roll.frame.height, 100)
            XCTAssertLessThanOrEqual(roll.frame.maxY, inspect.frame.minY)
            assertElement(roll, isContainedIn: messages.frame, message: "Both dice and Roll Dice fit")
            attachScreenshot(named: "Pre-roll - Inspect Board")
        }
        if withDev {
            dev.tap()
            XCTAssertTrue(messages.descendants(matching: .any)["uls.startTurn.devChooser"].firstMatch.waitForExistence(timeout: 5))
        }
        tapCurrentFrame(of: inspect)
        XCTAssertTrue(waitForHittable(back, timeout: 8))
        prepareExpandedScreenshot(expansionAlreadyRequested: true)
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        XCTAssertTrue(board.waitForExistence(timeout: 5))
        XCTAssertTrue(host.exists)
        let frame = board.frame
        let mount = boardMountIdentity(of: host)
        XCTAssertGreaterThan(frame.width, 100)
        XCTAssertFalse(mount.isEmpty)
        XCTAssertGreaterThanOrEqual(back.frame.minY, frame.maxY - 1, "Return must not cover the board.")
        XCTAssertGreaterThanOrEqual(back.frame.height, 44)
        XCTAssertFalse(roll.exists)
        XCTAssertFalse(dev.exists)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        if captureMap { attachScreenshot(named: "Pre-roll - Unobscured map") }
        // Public map inspection must not turn a board touch into a game action.
        board.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        tapCurrentFrame(of: back)
        XCTAssertTrue(waitForHittable(inspect, timeout: 5))
        XCTAssertTrue(roll.exists)
        XCTAssertEqual(dev.exists, withDev)
        if withDev {
            XCTAssertTrue(messages.descendants(matching: .any)["uls.startTurn.devChooser"].firstMatch.exists,
                          "Returning must preserve the open chooser.")
        }
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        tapCurrentFrame(of: inspect)
        XCTAssertTrue(waitForHittable(back, timeout: 5))
        assertFrame(of: board, matches: frame, message: "Inspection toggles must preserve the expanded board frame.")
        XCTAssertEqual(boardMountIdentity(of: host), mount, "Inspection must retain the mounted SpriteKit view.")
        tapCurrentFrame(of: back)
        XCTAssertTrue(inspect.waitForExistence(timeout: 5))
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        attachGameplayActionEvidence(name: "Read-only pre-roll inspection", before: before, after: gameplayActionEvidenceValue())
    }

    private func catchUp(_ mode: String) {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Catch up " + mode)
        let evidence = gameplayActionEvidenceValue()
        // A launch fixture may already have opened the clean, expanded table.
        let canvas = messages.descendants(matching: .any)["uls.host.usableCanvas"].firstMatch
        let restore = messages.buttons["uls.uxLab.restoreChrome"].firstMatch
        if !restore.exists || canvas.frame.height < 600 {
            prepareExpandedScreenshot()
        }
        XCTAssertGreaterThan(canvas.frame.height, 600)
        XCTAssertTrue(restore.exists)
        let skip = messages.buttons["catch.skip"].firstMatch
        let lookup = messages.buttons["catch.lookup"].firstMatch
        let gains = messages.descendants(matching: .any)["catch.gains"].firstMatch
        let close = messages.buttons["catch.close"].firstMatch
        let replay = messages.buttons["catch.replay"].firstMatch
        let lesson = messages.staticTexts["catch.lesson"].firstMatch
        let teaches = ["replay", "instant", "reduced"].contains(mode)
        if mode == "skip" || mode == "summary" {
            if mode == "skip" {
                XCTAssertTrue(skip.waitForExistence(timeout: 5))
                tapCurrentFrame(of: skip)
            }
            XCTAssertTrue(lookup.waitForExistence(timeout: 11))
            XCTAssertTrue(messages.buttons["uls.startTurn.roll"].firstMatch.exists)
            XCTAssertTrue(replay.exists)
            if mode == "skip" {
                tapCurrentFrame(of: replay)
                XCTAssertTrue(skip.waitForExistence(timeout: 5))
                tapCurrentFrame(of: skip)
                XCTAssertTrue(lookup.waitForExistence(timeout: 5))
            }
            XCTAssertTrue(waitForHittable(lookup, timeout: 6))
            lookup.tap()
        }
        XCTAssertTrue(close.waitForExistence(timeout: 14))
        XCTAssertFalse(skip.exists)
        if teaches {
            XCTAssertTrue(lesson.waitForExistence(timeout: 4))
            XCTAssertEqual(lesson.label, "Collecting resources")
            XCTAssertTrue(messages.descendants(matching: .any)["uls.setupHelp.production"].firstMatch.exists)
            attachScreenshot(named: "Production lesson")
        } else {
            XCTAssertFalse(lesson.exists)
        }
        XCTAssertEqual(gains.exists, mode != "missing")
        XCTAssertFalse(messages.staticTexts["Theo’s turn"].exists)
        if mode == "summary" {
            XCTAssertTrue(gains.label.contains("No resources"))
            attachScreenshot(named: "No production")
        } else if mode != "missing" {
            XCTAssertTrue(gains.label.contains("2 wood") && gains.label.contains("2 brick"))
        }
        if mode == "missing" {
            XCTAssertTrue(messages.staticTexts["catch.missing"].exists)
            attachScreenshot(named: "Unavailable history")
        }
        if mode == "replay" { Thread.sleep(forTimeInterval: 1.5) }
        XCTAssertTrue(waitForHittable(close, timeout: 5))
        close.tap()
        XCTAssertTrue(lookup.waitForExistence(timeout: 4))
        XCTAssertFalse(skip.exists)
        XCTAssertTrue(messages.buttons["uls.startTurn.roll"].firstMatch.exists)
        XCTAssertEqual(gameplayActionEvidenceValue(), evidence)
        XCTAssertEqual(replay.exists, ["replay", "skip", "summary"].contains(mode))
        if teaches {
            lookup.tap()
            XCTAssertTrue(close.waitForExistence(timeout: 5))
            XCTAssertTrue(gains.exists)
            XCTAssertFalse(lesson.exists)
            close.tap()
            XCTAssertTrue(lookup.waitForExistence(timeout: 5))
            XCTAssertEqual(gameplayActionEvidenceValue(), evidence)
        }
    }

    func testCatchSummary() { catchUp("summary") }
    func testCatchReplay() { catchUp("replay") }
    func testCatchSkipReplay() { catchUp("skip") }
    func testCatchMissing() { catchUp("missing") }
    func testCatchReduced() { catchUp("reduced") }
    func testCatchInstant() { catchUp("instant") }

    func testPreviewMapInspection() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Preview map inspection")
        hideUXLabChromeWithoutChangingFixture()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        XCTAssertTrue(board.waitForExistence(timeout: 5))
        let originalFrame = board.frame
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let originalMount = boardMountIdentity(of: host)
        let inspect = messages.buttons["uls.preview.map.inspect"].firstMatch
        XCTAssertTrue(inspect.waitForExistence(timeout: 5))
        attachScreenshot(named: "Preview - Inspect before rolling")
        inspect.tap()
        let back = messages.buttons["uls.preview.map.return"].firstMatch
        XCTAssertTrue(back.waitForExistence(timeout: 5))
        attachScreenshot(named: "Preview - Unobscured map")
        assertFrame(of: board, matches: originalFrame, message: "Inspecting must preserve the board frame.")
        XCTAssertEqual(boardMountIdentity(of: host), originalMount)
        back.tap()
        XCTAssertTrue(inspect.waitForExistence(timeout: 5))
        assertFrame(of: board, matches: originalFrame, message: "Returning must preserve the board frame.")
        XCTAssertEqual(boardMountIdentity(of: host), originalMount)
    }

    func testPreviewRoadBuilding() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Preview Road Building")
        hideUXLabChromeWithoutChangingFixture()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        XCTAssertTrue(board.waitForExistence(timeout: 5))
        let originalFrame = board.frame
        let originalMount = boardMountIdentity(of: host)
        let before = gameplayActionEvidenceValue()
        let progress = messages.descendants(matching: .any)["uls.preview.roads.controls"].firstMatch
        let confirm = messages.buttons["uls.preview.roads.confirm"].firstMatch
        func assertProgress(_ text: String) {
            let expectation = XCTNSPredicateExpectation(
                predicate: NSPredicate(format: "value == %@", text), object: progress
            )
            XCTAssertEqual(XCTWaiter.wait(for: [expectation], timeout: 5), .completed)
        }
        func assertUnchanged() {
            assertFrame(of: board, matches: originalFrame, message: "Road draft must not move the mounted board.")
            XCTAssertEqual(boardMountIdentity(of: host), originalMount)
            XCTAssertEqual(gameplayActionEvidenceValue(), before, "Preview choices must not publish a move.")
            let controls = messages.descendants(matching: .any)["uls.preview.roads.controls"].firstMatch
            if controls.exists {
                XCTAssertGreaterThanOrEqual(controls.frame.minY, board.frame.maxY - 1, "Road review controls must stay below the board.")
            }
        }
        assertProgress("Select Road 1 of 2")
        XCTAssertFalse(confirm.isEnabled)
        attachScreenshot(named: "Preview - Road Building empty draft")
        try tapFirstBoardTarget(kind: "edge", requiresConfirmation: false)
        assertProgress("Select Road 2 of 2")
        XCTAssertFalse(confirm.isEnabled)
        assertUnchanged()
        attachScreenshot(named: "Preview - Road Building first road pending")
        try tapFirstBoardTarget(kind: "edge", requiresConfirmation: false)
        assertProgress("Review 2 roads")
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        assertUnchanged()
        attachScreenshot(named: "Preview - Road Building two-road review")
        messages.buttons["uls.preview.roads.undo"].firstMatch.tap()
        assertProgress("Select Road 2 of 2")
        XCTAssertFalse(confirm.isEnabled)
        assertUnchanged()
        messages.buttons["uls.preview.roads.undo"].firstMatch.tap()
        assertProgress("Select Road 1 of 2")
        assertUnchanged()
        try tapFirstBoardTarget(kind: "edge", requiresConfirmation: false)
        assertProgress("Select Road 2 of 2")
        messages.buttons["uls.preview.roads.cancel"].firstMatch.tap()
        XCTAssertTrue(messages.staticTexts["Canceled. No card played."].firstMatch.waitForExistence(timeout: 5))
        assertUnchanged()
        messages.buttons["uls.preview.roads.restart"].firstMatch.tap()
        assertProgress("Select Road 1 of 2")
        try tapFirstBoardTarget(kind: "edge", requiresConfirmation: false)
        assertProgress("Select Road 2 of 2")
        try tapFirstBoardTarget(kind: "edge", requiresConfirmation: false)
        assertProgress("Review 2 roads")
        confirm.tap()
        XCTAssertTrue(messages.staticTexts["Preview confirmed both roads. No move sent."].firstMatch.waitForExistence(timeout: 5))
        assertUnchanged()
    }

    func testPreviewLifecycle() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Preview lifecycle")
        hideUXLabChromeWithoutChangingFixture()
        let draw = messages.buttons["uls.preview.lifecycle.proposeDraw"].firstMatch
        XCTAssertTrue(draw.waitForExistence(timeout: 5))
        attachScreenshot(named: "Preview - Game actions")
        draw.tap()
        XCTAssertTrue(messages.buttons["uls.preview.lifecycle.confirmProposeDraw"].firstMatch.waitForExistence(timeout: 5))
        attachScreenshot(named: "Preview - Draw confirmation")
        messages.buttons["uls.preview.lifecycle.keepPlaying"].firstMatch.tap()
        messages.buttons["uls.preview.lifecycle.resign"].firstMatch.tap()
        XCTAssertTrue(messages.buttons["uls.preview.lifecycle.keepPlaying"].firstMatch.waitForExistence(timeout: 5))
        attachScreenshot(named: "Preview - Resign confirmation")
        let header = turnElement(identifier: "", labels: ["Settings"])
        let panel = messages.descendants(matching: .any)["uls.preview.lifecycle"].firstMatch
        let canvas = messages.descendants(matching: .any)["uls.host.usableCanvas"].firstMatch
        let geometry = XCTAttachment(string: "canvas=\(canvas.frame); header=\(header.frame); panel=\(panel.frame)")
        geometry.name = "Lifecycle host geometry"
        geometry.lifetime = .keepAlways
        add(geometry)
        XCTAssertGreaterThan(header.frame.minY, 100)
        XCTAssertGreaterThanOrEqual(panel.frame.minY, canvas.frame.minY)
        XCTAssertLessThanOrEqual(panel.frame.maxY, canvas.frame.maxY)
    }

    func testResourceSupplyLabelsInBankAndTrade() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Mixed Bank supply")
        hideUXLabChromeWithoutChangingFixture()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        XCTAssertTrue(board.waitForExistence(timeout: 8))
        let frame = board.frame
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let mount = boardMountIdentity(of: host)
        let bank = messages.buttons["uls.tabletop.bankRack"].firstMatch
        XCTAssertTrue(bank.waitForExistence(timeout: 8))
        XCTAssertEqual(bank.value as? String, "Supply levels hidden")
        bank.tap()
        let bankValue = bank.value as? String ?? ""
        for expected in ["Wood: Bank supply High", "Brick: Bank supply Medium",
                         "Sheep: Bank supply Low", "Wheat: Bank supply empty"] {
            XCTAssertTrue(bankValue.contains(expected), bankValue)
        }
        let dev = messages.descendants(matching: .any)["uls.tabletop.devDeck"].firstMatch
        XCTAssertTrue(String(describing: dev.value).contains("Dev Card supply"))
        XCTAssertFalse(String(describing: dev.value).contains(where: { $0.isNumber }))
        attachScreenshot(named: "Supply - Bank and Dev levels")
        bank.tap()
        XCTAssertEqual(bank.value as? String, "Supply levels hidden")
        turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"]).tap()
        XCTAssertEqual(bank.value as? String, bankValue)
        messages.buttons["Player Trade"].firstMatch.tap()
        for resource in ["wood", "brick", "sheep", "wheat"] {
            let button = messages.buttons["uls.physicalTrade.get.\(resource).add"].firstMatch
            XCTAssertTrue(button.waitForExistence(timeout: 4))
            XCTAssertEqual(button.value as? String, "0 selected")
        }
        XCTAssertFalse(messages.buttons["uls.physicalTrade.get.wheat.add"].firstMatch.isEnabled)
        let brick = messages.buttons["uls.physicalTrade.get.brick.add"].firstMatch
        brick.tap()
        XCTAssertEqual(brick.value as? String, "1 selected")
        XCTAssertTrue(messages.buttons["uls.physicalTrade.give.wood.add"].firstMatch.value
            .map { String(describing: $0).contains("available") } ?? false)
        assertFrame(of: board, matches: frame, message: "Supply labels must not move the board.")
        XCTAssertEqual(boardMountIdentity(of: host), mount)
        attachScreenshot(named: "Supply - Trade automatic reveal")
        messages.buttons["uls.physicalTrade.close"].firstMatch.tap()
        XCTAssertEqual(bank.value as? String, "Supply levels hidden")
        XCTAssertEqual(dev.value as? String, "Supply level hidden")
        attachScreenshot(named: "Supply - Hidden after closing Trade")
        bank.tap()
        turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"]).tap()
        messages.buttons["Player Trade"].firstMatch.tap()
        messages.buttons["uls.physicalTrade.close"].firstMatch.tap()
        XCTAssertEqual(bank.value as? String, bankValue, "Closing Trade preserves manual Bank reveal.")
    }

    func testGameplayActionPlayerTradeOfferCommitsCanonicalState() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadTurnGameplaySlice()
        let teachingClose = messages.buttons["uls.purchase.close"].firstMatch
        if teachingClose.waitForExistence(timeout: 2) { teachingClose.tap() }

        let before = gameplayActionEvidenceValue()
        let trade = turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"])
        XCTAssertTrue(trade.waitForExistence(timeout: 8))
        trade.tap()
        messages.buttons["Player Trade"].firstMatch.tap()
        messages.buttons["Add Wood to Give"].firstMatch.tap()
        messages.buttons["Add Brick to Get"].firstMatch.tap()
        messages.buttons["Choose Players"].firstMatch.tap()
        let maya = messages.buttons["Maya"].firstMatch
        XCTAssertTrue(maya.waitForExistence(timeout: 4))
        maya.tap()
        let send = messages.buttons["Send Offer"].firstMatch
        XCTAssertTrue(send.isEnabled)
        send.tap()

        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("rev=10"), after)
        XCTAssertTrue(after.contains("status=Published trade offer"), after)
        XCTAssertFalse(after.contains("trade=none"), after)
        attachGameplayActionEvidence(name: "Player Trade Offer", before: before, after: after)
    }

    func testGameplayActionTradeAcceptCommitsCanonicalState() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadNotPrimaryOfferSlice()

        let before = gameplayActionEvidenceValue()
        let trade = turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"])
        XCTAssertTrue(trade.waitForExistence(timeout: 8))
        trade.tap()
        let accept = messages.buttons["Accept"].firstMatch
        XCTAssertTrue(accept.waitForExistence(timeout: 4))
        XCTAssertTrue(accept.isEnabled)
        accept.tap()

        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("rev=14"), after)
        XCTAssertTrue(after.contains("status=Applied trade accept"), after)
        XCTAssertFalse(after.contains("responses=none"), after)
        attachGameplayActionEvidence(name: "Trade Accept", before: before, after: after)
    }

    func testGameplayActionBuyDevCardCommitsCanonicalState() throws {
        try verifyGameplayDevPurchase(captureTiming: true)
    }

    func testTutorialTimingPreferenceControls() throws {
        try verifyGameplayDevPurchase(captureTiming: false)
    }

    func testDevPolishBankAndOwnedCards() throws {
        try verifyGameplayDevPurchase(captureTiming: true, captureBank: true)
    }

    func testTwoDifferentNewDevCardsCapture() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Two different new Dev Cards")
        prepareExpandedScreenshot()
        let close = messages.buttons["uls.purchase.close"].firstMatch
        if close.waitForExistence(timeout: 2) { close.tap() }
        let before = gameplayActionEvidenceValue()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let frame = board.frame
        let owned = messages.buttons["uls.physicalProps.ownedDevCards"].firstMatch
        XCTAssertTrue(waitForHittable(owned, timeout: 4))
        owned.tap()
        for kind in ["knight", "monopoly"] {
            let card = turnElement(identifier: "uls.physicalProps.devCard.\(kind)", labels: [])
            XCTAssertTrue(card.waitForExistence(timeout: 4))
            XCTAssertEqual(card.value as? String, "1 ready · 1 new")
        }
        let vp = turnElement(identifier: "uls.physicalProps.devCard.victoryPoint", labels: [])
        XCTAssertEqual(vp.label, "2 hidden VP")
        XCTAssertEqual(vp.value as? String ?? "", "")
        XCTAssertEqual(board.frame, frame)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        attachScreenshot(named: "Two different new Dev Cards - Knight and Monopoly")
    }

    func testDevDrawHelpPreview() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Development Card tips")
        prepareExpandedScreenshot()
        acknowledgeFirstTip("Bank and Development Cards")
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        XCTAssertTrue(board.waitForExistence(timeout: 4))
        let boardFrame = board.frame
        let initial = gameplayActionEvidenceValue()
        XCTAssertTrue(initial.contains("rev=9"), initial)

        let dismiss = messages.buttons["uls.tutorial.devTiming.dismiss"].firstMatch
        let general = messages.descendants(matching: .any)["uls.tutorial.devTiming.generalGuidance"].firstMatch
        let explanation = messages.staticTexts["uls.tutorial.devTiming.explanation"].firstMatch

        func draw(_ rev: Int, inventory: String, title: String?, effect: String = "", capture: Bool = false) {
            let before = gameplayActionEvidenceValue()
            let deck = turnElement(identifier: "uls.tabletop.devDeck", labels: ["Dev Cards"])
            XCTAssertTrue(waitForHittable(deck, timeout: 4))
            deck.doubleTap()
            let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
            XCTAssertTrue(after.contains("rev=\(rev)"), after)
            XCTAssertTrue(after.contains("status=Published dev-card purchase"), after)
            XCTAssertTrue(after.contains("/new:" + inventory), after)
            if let title {
                XCTAssertTrue(waitForHittable(dismiss, timeout: 4))
                XCTAssertTrue(messages.staticTexts[title].firstMatch.exists)
                XCTAssertEqual(general.exists, rev == 10)
                XCTAssertTrue(explanation.label.contains(effect))
                XCTAssertLessThan(explanation.frame.maxY, dismiss.frame.minY)
                XCTAssertTrue(messages.buttons["uls.tutorial.devTiming.disableTutorials"].firstMatch.isHittable)
                if capture { attachScreenshot(named: "Development Cards - " + title) }
                dismiss.tap()
                XCTAssertTrue(dismiss.waitForNonExistence(timeout: 4))
            } else {
                XCTAssertFalse(dismiss.waitForExistence(timeout: 2), "A second Knight should not repeat its lesson.")
            }
            XCTAssertEqual(gameplayActionEvidenceValue(), after)
            assertFrame(of: board, matches: boardFrame, message: "Drawing cards must preserve board geometry.")
        }

        draw(10, inventory: "k:1, m:0, yop:0, rb:0, vp:0", title: "Knight",
             effect: "The 7 discard rule doesn’t apply to Knights.")
        draw(11, inventory: "k:2, m:0, yop:0, rb:0, vp:0", title: nil)
        draw(12, inventory: "k:2, m:1, yop:0, rb:0, vp:0", title: "Monopoly", effect: "all their cards")
        draw(13, inventory: "k:2, m:1, yop:0, rb:0, vp:1", title: "Victory Point",
             effect: "This adds 1 hidden VP. If you have 10+ points on your turn, your VP cards reveal automatically.", capture: true)
        draw(14, inventory: "k:2, m:1, yop:1, rb:0, vp:1", title: "Year of Plenty",
             effect: "Take any two resources from the Bank. You can take two of the same kind.", capture: true)
        draw(15, inventory: "k:2, m:1, yop:1, rb:1, vp:1", title: "Road Building",
             effect: "Build two roads for free. The usual placement rules still apply.", capture: true)
    }

    func testDevPurchaseTeachingCadence() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Dev purchase cadence")
        prepareExpandedScreenshot()
        acknowledgeFirstTip("Bank and Development Cards")
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        XCTAssertTrue(board.waitForExistence(timeout: 4))
        let boardFrame = board.frame
        let initial = gameplayActionEvidenceValue()
        XCTAssertTrue(initial.contains("rev=9"), initial)

        func purchase(expectedRevision: Int, newInventory: String) -> String {
            let before = gameplayActionEvidenceValue()
            let deck = turnElement(identifier: "uls.tabletop.devDeck", labels: ["Dev Cards"])
            XCTAssertTrue(waitForHittable(deck, timeout: 4))
            if expectedRevision == 10 {
                deck.tap()
                checkDeckHint("Tap again to buy")
                XCTAssertEqual(gameplayActionEvidenceValue(), before, "Deck inspection must not publish.")
                XCTAssertEqual(board.frame, boardFrame)
                attachScreenshot(named: "Dev cost in hand")
                Thread.sleep(forTimeInterval: 2.1)
            }
            deck.doubleTap()
            let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
            XCTAssertTrue(after.contains("rev=\(expectedRevision)"), after)
            XCTAssertTrue(after.contains("status=Published dev-card purchase"), after)
            XCTAssertTrue(after.contains(newInventory), after)
            // The modal hides the table from VoiceOver. Compare its frame again on dismissal.
            attachGameplayActionEvidence(name: "Dev purchase revision \(expectedRevision)", before: before, after: after)
            return after
        }

        let first = purchase(expectedRevision: 10, newInventory: "/new:k:1, m:0, yop:0, rb:0, vp:1")
        let dismiss = messages.buttons["uls.tutorial.devTiming.dismiss"].firstMatch
        let general = messages.descendants(matching: .any)["uls.tutorial.devTiming.generalGuidance"].firstMatch
        XCTAssertTrue(waitForHittable(dismiss, timeout: 4))
        XCTAssertTrue(general.exists, "The first purchased type must include general Dev guidance.")
        XCTAssertTrue(general.label.contains("Tap any player’s name"), general.label)
        XCTAssertTrue(first.contains("rev=10"))
        attachScreenshot(named: "Dev cadence 01 - First Knight with general guidance")
        if general.frame.maxY > dismiss.frame.minY {
            let lesson = turnElement(identifier: "uls.tutorial.devTiming.surface", labels: [])
            lesson.swipeUp()
            XCTAssertLessThanOrEqual(general.frame.maxY, dismiss.frame.minY + 1)
            attachScreenshot(named: "First lesson - played cards on profiles")
        }
        dismiss.tap()
        XCTAssertTrue(dismiss.waitForNonExistence(timeout: 4))
        XCTAssertEqual(board.frame, boardFrame)
        XCTAssertEqual(gameplayActionEvidenceValue(), first, "Dismissing teaching must not publish.")

        let second = purchase(expectedRevision: 11, newInventory: "/new:k:2, m:0, yop:0, rb:0, vp:1")
        XCTAssertFalse(dismiss.waitForExistence(timeout: 2), "Another Knight must not repeat its tip.")
        let owned = messages.buttons["uls.physicalProps.ownedDevCards"].firstMatch
        XCTAssertTrue(waitForHittable(owned, timeout: 4))
        owned.tap()
        let knight = turnElement(identifier: "uls.physicalProps.devCard.knight", labels: [])
        XCTAssertTrue(knight.waitForExistence(timeout: 4))
        XCTAssertEqual(knight.value as? String, "1 ready · 2 new")
        let vp = turnElement(identifier: "uls.physicalProps.devCard.victoryPoint", labels: [])
        XCTAssertTrue(vp.exists)
        XCTAssertEqual(vp.label, "2 hidden VP")
        XCTAssertEqual(vp.value as? String ?? "", "", "VP must not display ready or new status.")
        XCTAssertEqual(board.frame, boardFrame, "Owned cards must preserve board geometry.")
        XCTAssertEqual(gameplayActionEvidenceValue(), second, "Owned-card inspection must not publish.")
        attachScreenshot(named: "Dev cadence 02 - One ready and two new Knights")
        messages.buttons["uls.devCards.back"].firstMatch.tap()
        let third = purchase(expectedRevision: 12, newInventory: "/new:k:2, m:1, yop:0, rb:0, vp:1")
        XCTAssertTrue(waitForHittable(dismiss, timeout: 4))
        XCTAssertFalse(general.exists, "A later new type must show only its effect.")
        let effect = messages.descendants(matching: .any)["uls.tutorial.devTiming.explanation"].firstMatch
        XCTAssertTrue(effect.exists)
        XCTAssertEqual(effect.label, "Pick a resource. Everyone else gives you all their cards of that type.")
        attachScreenshot(named: "Dev cadence 03 - New Monopoly effect only")
        dismiss.tap()
        XCTAssertEqual(gameplayActionEvidenceValue(), third, "Later teaching dismissal must not publish.")
        XCTAssertEqual(board.frame, boardFrame)
    }

    private func verifyGameplayDevPurchase(captureTiming: Bool, captureBank: Bool = false) throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadTurnGameplaySlice()
        acknowledgeFirstTip("Bank and Development Cards")

        let before = gameplayActionEvidenceValue()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let originalBoardFrame = board.frame
        if captureBank {
            let bank = turnElement(identifier: "uls.tabletop.bankRack", labels: ["Bank"])
            XCTAssertTrue(waitForHittable(bank, timeout: 4))
            bank.tap()
            XCTAssertEqual(gameplayActionEvidenceValue(), before, "Bank inspection must not publish")
            XCTAssertEqual(board.frame, originalBoardFrame, "Bank inspection must preserve the board frame")
            attachScreenshot(named: "Dev polish 01 - Bank and Dev supply revealed")
            bank.tap()
        }
        let devDeck = turnElement(identifier: "uls.tabletop.devDeck", labels: ["Dev Cards"])
        XCTAssertTrue(devDeck.waitForExistence(timeout: 8))
        XCTAssertTrue(devDeck.isHittable)
        devDeck.tap()

        XCTAssertEqual(gameplayActionEvidenceValue(), before, "Inspecting the deck must not buy")
        if captureTiming && !captureBank { attachScreenshot(named: "Dev Cards 01 - Inspect before buying") }
        Thread.sleep(forTimeInterval: 2.1)
        devDeck.doubleTap()
        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("rev=10"), after)
        XCTAssertTrue(after.contains("status=Published dev-card purchase"), after)
        attachGameplayActionEvidence(name: "Buy Dev Card", before: before, after: after)
        let gotIt = messages.buttons["uls.tutorial.devTiming.dismiss"].firstMatch
        XCTAssertTrue(waitForHittable(gotIt, timeout: 4))
        XCTAssertFalse(messages.buttons["uls.tutorial.devTiming.disableTip"].firstMatch.exists)
        XCTAssertTrue(messages.buttons["uls.tutorial.devTiming.disableTutorials"].firstMatch.exists)
        if captureTiming { attachScreenshot(named: "New Dev Card timing") }
        gotIt.tap()
        XCTAssertEqual(gameplayActionEvidenceValue(), after)
        if captureTiming {
            let owned = messages.buttons["uls.physicalProps.ownedDevCards"].firstMatch
            XCTAssertTrue(waitForHittable(owned, timeout: 4))
            owned.tap()
            XCTAssertTrue(turnElement(identifier: "uls.physicalProps.devChooser", labels: []).waitForExistence(timeout: 4))
            if captureBank {
                XCTAssertEqual(board.frame, originalBoardFrame, "Owned cards must preserve the board frame")
            }
            attachScreenshot(named: "Dev Cards 03 - Owned cards and playability")
            XCTAssertEqual(gameplayActionEvidenceValue(), after, "Inspecting owned cards must not play one")
        }
    }

    func testSlidingBuildCostsReference() throws {
        try verifySlidingBuildCostsReference(capture: true)
    }

    func testSlidingBuildCostsReferenceAtAccessibilitySize() throws {
        try verifySlidingBuildCostsReference(capture: true, verifiesReduceMotion: true)
    }

    private func verifySlidingBuildCostsReference(capture: Bool, verifiesReduceMotion: Bool = false) throws {
        openCanonicalPostRollActionFixture()
        if verifiesReduceMotion {
            let motion = messages.staticTexts["uls.tabletop.motionPolicy"].firstMatch
            XCTAssertTrue(motion.waitForExistence(timeout: 4))
            XCTAssertEqual(motion.value as? String, "reduceMotion=true;spatial=false")
            let proof = XCTAttachment(string: motion.value as? String ?? "missing")
            proof.name = "System Reduce Motion policy"
            proof.lifetime = .keepAlways
            add(proof)
        }
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let mount = boardMountIdentity(of: host)
        checkBuildCostsAwards(capture: capture)
        XCTAssertEqual(boardMountIdentity(of: host), mount)
    }

    func testTableReferenceCopyPreview() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "End turn action")
        hideUXLabChromeWithoutChangingFixture()
        let before = gameplayActionEvidenceValue()
        let close = messages.buttons["uls.purchase.close"].firstMatch
        let army = messages.buttons["uls.reference.award.Largest Army"].firstMatch
        XCTAssertTrue(army.waitForExistence(timeout: 5))
        attachScreenshot(named: "Dev Cards guide")
        army.tap()
        XCTAssertTrue(messages.staticTexts["uls.reference.award.detail"].firstMatch.waitForExistence(timeout: 4))
        close.tap()
        turnElement(identifier: "uls.turnObject.build", labels: ["Build"]).tap()
        let road = messages.buttons["uls.reference.award.Longest Road"].firstMatch
        XCTAssertTrue(road.waitForExistence(timeout: 5))
        attachScreenshot(named: "Build Costs reference")
        road.tap()
        XCTAssertTrue(messages.staticTexts["uls.reference.award.detail"].firstMatch.waitForExistence(timeout: 4))
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        close.tap()
    }

    func testAutomaticDevBankTeaching() throws {
        openUnluckySevensExtension()
        let key = messages.staticTexts["uls.setupHelp.supplyKey"].firstMatch
        XCTAssertTrue(key.waitForExistence(timeout: 8))
        XCTAssertTrue(key.label.contains("filled segment"))
        acknowledgeFirstTip("Bank and Development Cards")
        assertLaunchFixtureLoaded(title: "End turn action")
        hideUXLabChromeWithoutChangingFixture()
        let before = gameplayActionEvidenceValue()
        let bank = messages.buttons["uls.tabletop.bankRack"].firstMatch
        XCTAssertTrue(bank.isHittable)
        bank.tap()
        XCTAssertTrue((bank.value as? String ?? "").contains("supply"))
        turnElement(identifier: "", labels: ["Settings"]).tap()
        messages.switches["uls.settings.tutorialPopups"].firstMatch.tap()
        messages.buttons["Done"].firstMatch.tap()
        XCTAssertFalse(messages.buttons["uls.setupHelp.close"].waitForExistence(timeout: 2))
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        messages.buttons["uls.tabletop.devDeck"].firstMatch.tap()
        checkDeckHint("Tap again to buy")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        Thread.sleep(forTimeInterval: 2.1)
        messages.buttons["uls.tabletop.devDeck"].firstMatch.doubleTap()
        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("status=Published dev-card purchase"), after)
        XCTAssertFalse(messages.buttons["uls.tutorial.devTiming.dismiss"].waitForExistence(timeout: 2))
    }

    func testProductionTutorialPreferenceAndInspection() throws {
        try verifyIndividualTutorialPreferences(captureBuild: true)
    }

    func testIndividualTutorialPreferencesAtAccessibilitySize() throws {
        try verifyIndividualTutorialPreferences(captureBuild: false)
    }

    private func verifyIndividualTutorialPreferences(captureBuild: Bool) throws {
        openCanonicalPostRollActionFixture()
        let before = gameplayActionEvidenceValue()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let frame = board.frame
        let mount = boardMountIdentity(of: host)
        let settings = turnElement(identifier: "", labels: ["Settings"])
        settings.tap()
        let toggle = messages.switches["uls.settings.tutorialPopups"].firstMatch
        XCTAssertTrue(toggle.waitForExistence(timeout: 4))
        XCTAssertEqual(toggle.value as? String, "0")
        let choose = messages.buttons["uls.settings.chooseTutorialTips"].firstMatch
        choose.tap()
        let tip = messages.switches["uls.settings.tip.firstSettlement"].firstMatch
        XCTAssertTrue(tip.waitForExistence(timeout: 4))
        XCTAssertEqual(tip.value as? String, "1")
        tip.tap()
        XCTAssertEqual(tip.value as? String, "0")
        messages.navigationBars["Tutorial Tips"].buttons.firstMatch.tap()
        toggle.tap()
        choose.tap()
        XCTAssertTrue(tip.waitForExistence(timeout: 4))
        XCTAssertEqual(tip.value as? String, "0")
        let list = messages.scrollViews["uls.settings.tips.list"].firstMatch
        let enableAll = messages.buttons["uls.settings.tips.enableAll"].firstMatch
        if captureBuild { attachScreenshot(named: "Tutorial - Individual Settings") }
        for _ in 0..<4 where !enableAll.isHittable { list.swipeUp() }
        XCTAssertTrue(waitForHittable(enableAll, timeout: 4))
        enableAll.tap()
        XCTAssertEqual(tip.value as? String, "1")
        messages.navigationBars["Tutorial Tips"].buttons.firstMatch.tap()
        messages.buttons["Done"].firstMatch.tap()
        acknowledgeFirstTip("Bank and Development Cards", disable: true)
        settings.tap()
        XCTAssertTrue(toggle.waitForExistence(timeout: 4))
        XCTAssertEqual(toggle.value as? String, "0")
        messages.buttons["Done"].firstMatch.tap()
        messages.buttons["uls.tabletop.devDeck"].firstMatch.tap()
        checkDeckHint("Tap again to buy")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        assertFrame(of: board, matches: frame, message: "Tutorial preferences preserve board")
        XCTAssertEqual(boardMountIdentity(of: host), mount)
        attachGameplayActionEvidence(name: "Tutorial preferences are local", before: before, after: gameplayActionEvidenceValue())
    }

    func testGameplayActionSetupSettlementAndRoadCommitCanonicalState() throws {
        openUnluckySevensExtension()
        loadDirectGameplayActionFixture(
            identifier: "uls.uxLab.cleanShot.setupAction.direct",
            label: "Clean setup action"
        )

        func selectAndConfirm(_ kind: String, guidance: String) throws {
            let instruction = messages.staticTexts["uls.setup.instruction"].firstMatch
            XCTAssertTrue(instruction.waitForExistence(timeout: 5))
            XCTAssertEqual(instruction.label, guidance)
            let target = try XCTUnwrap(boardTargetCoordinate(kind: kind, timeout: 5))
            let beforeSelection = gameplayActionEvidenceValue()
            attachScreenshot(named: "Setup guidance for " + kind)
            tapBoardTarget(target)
            XCTAssertEqual(instruction.label, "Tap the same target again")
            XCTAssertTrue(messages.buttons["uls.setupHelp.info"].firstMatch.isHittable)
            XCTAssertEqual(gameplayActionEvidenceValue(), beforeSelection)
            attachScreenshot(named: "Selected setup " + kind)
            tapBoardTarget(target)
        }

        let before = gameplayActionEvidenceValue()
        XCTAssertTrue(before.contains("rev=3"), before)
        try selectAndConfirm("node", guidance: "Choose a glowing corner.")

        let afterSettlement = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(afterSettlement.contains("rev=4"), afterSettlement)
        XCTAssertTrue(afterSettlement.contains("status=Published setup placement"), afterSettlement)
        XCTAssertTrue(afterSettlement.contains("host:R15/S4/C4"), afterSettlement)

        try selectAndConfirm("edge", guidance: "Choose a glowing road beside your settlement.")
        let afterRoad = waitForGameplayActionEvidenceChange(from: afterSettlement, timeout: 6)
        XCTAssertTrue(afterRoad.contains("rev=5"), afterRoad)
        XCTAssertTrue(afterRoad.contains("status=Published setup placement"), afterRoad)
        XCTAssertTrue(afterRoad.contains("host:R14/S4/C4"), afterRoad)
        XCTAssertTrue(afterRoad.contains("current=alice"), afterRoad)
        attachGameplayActionEvidence(name: "Setup Settlement and Road", before: before, after: afterRoad)
    }

    func testGameplayActionBuildRoadCommitsCanonicalState() throws {
        openCanonicalPostRollActionFixture()
        let before = gameplayActionEvidenceValue()
        chooseBuildAction(identifier: "uls.physicalProps.build.buildRoad")
        try tapFirstBoardTarget(kind: "edge", requiresConfirmation: true)

        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("rev=10"), after)
        XCTAssertTrue(after.contains("status=Published road build"), after)
        XCTAssertTrue(after.contains("rawError=-"), after)
        attachGameplayActionEvidence(name: "Build Road", before: before, after: after)
    }

    func testGameplayActionBuildSettlementCommitsCanonicalState() throws {
        openCanonicalPostRollActionFixture()
        let before = gameplayActionEvidenceValue()
        chooseBuildAction(identifier: "uls.physicalProps.build.buildSettlement")
        try tapFirstBoardTarget(kind: "node", requiresConfirmation: true)

        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("rev=10"), after)
        XCTAssertTrue(after.contains("status=Published settlement build"), after)
        XCTAssertTrue(after.contains("rawError=-"), after)
        attachGameplayActionEvidence(name: "Build Settlement", before: before, after: after)
    }

    func testGameplayActionBuildCityCommitsCanonicalState() throws {
        openCanonicalPostRollActionFixture()
        let before = gameplayActionEvidenceValue()
        chooseBuildAction(identifier: "uls.physicalProps.build.buildCity")
        try tapFirstBoardTarget(kind: "node", requiresConfirmation: true)

        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("rev=10"), after)
        XCTAssertTrue(after.contains("status=Published city upgrade"), after)
        XCTAssertTrue(after.contains("rawError=-"), after)
        attachGameplayActionEvidence(name: "Build City", before: before, after: after)
    }

    func testApprovedTableBuildAndEndReminder() throws {
        try checkBuildChooser(checkTimedReminder: true)
    }

    func testCompactBuildWithHand() throws {
        try checkBuildChooser(checkTimedReminder: false)
    }

    private func checkBuildChooser(checkTimedReminder: Bool) throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "End turn action")
        hideUXLabChromeWithoutChangingFixture()
        let end = messages.buttons["uls.turnObject.endTurn"].firstMatch
        let build = messages.buttons["uls.turnObject.build"].firstMatch
        let cancel = messages.buttons["uls.preview.build.cancel"].firstMatch
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let before = gameplayActionEvidenceValue()
        XCTAssertTrue(waitForHittable(end, timeout: 6))
        let boardFrame = board.frame
        let canvas = turnElement(identifier: "uls.host.usableCanvas", labels: [])
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let mount = boardMountIdentity(of: host)
        let hostFrame = host.frame
        let canvasFrame = canvas.frame
        func assertTableStable(_ phase: String) {
            XCTAssertEqual(boardMountIdentity(of: host), mount, phase)
            assertFrame(of: host, matches: hostFrame, message: phase)
            assertFrame(of: canvas, matches: canvasFrame, message: phase)
            assertFrame(of: board, matches: boardFrame, message: phase)
        }
        let endFrame = end.frame
        XCTAssertNotEqual(end.value as? String, "Ready to end turn")
        func checkRow(_ name: String, dragFromHand: Bool = false) {
            XCTAssertTrue(waitForHittable(build, timeout: 5))
            let hand = turnElement(identifier: "uls.preview.tableHand", labels: [])
            XCTAssertTrue(hand.exists)
            let handFrame = hand.frame
            build.tap()
            let chooser = turnElement(identifier: "uls.preview.build.chooser", labels: [])
            XCTAssertTrue(chooser.waitForExistence(timeout: 5))
            attachScreenshot(named: name)
            let tiles = ["buildRoad", "buildSettlement", "buildCity"].map { key in
                let button = messages.buttons["uls.preview.build.choice." + key].firstMatch
                if button.exists {
                    XCTAssertTrue(button.isHittable)
                    return button
                }
                return turnElement(identifier: "uls.build.stock." + key, labels: [])
            }
            for tile in tiles {
                XCTAssertTrue(tile.exists)
                XCTAssertGreaterThanOrEqual(tile.frame.width, 44)
                XCTAssertGreaterThanOrEqual(tile.frame.height, 44)
                XCTAssertEqual(tile.frame.minY, tiles[0].frame.minY, accuracy: 2)
                assertElement(tile, isContainedIn: messages.frame, message: "Build stays on screen")
            }
            XCTAssertLessThanOrEqual(tiles[0].frame.maxX, tiles[1].frame.minX + 1)
            XCTAssertLessThanOrEqual(tiles[1].frame.maxX, tiles[2].frame.minX + 1)
            XCTAssertLessThanOrEqual(chooser.frame.height, 155)
            assertFrame(of: hand, matches: handFrame, message: "Build keeps the hand in place")
            let stack = messages.buttons["uls.physicalProps.ownedDevCards"].firstMatch
            XCTAssertTrue(stack.exists)
            XCTAssertFalse(stack.isEnabled)
            let cards = ["wood", "brick", "sheep", "wheat", "ore"].map {
                turnElement(identifier: "uls.physicalProps.handCard." + $0, labels: [])
            }
            for card in cards {
                XCTAssertTrue(card.exists)
                let frame = card.frame
                XCTAssertGreaterThan(frame.minY, chooser.frame.maxY)
                XCTAssertLessThanOrEqual(frame.maxY, cancel.frame.minY + 1)
            }
            XCTAssertTrue(cancel.isHittable)
            assertTableStable(name)
            if dragFromHand {
                let chooserFrame = chooser.frame
                let start = cards[0].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
                let distance = min(90, canvasFrame.maxY - cards[0].frame.midY - 12)
                XCTAssertGreaterThan(distance, 44)
                start.press(forDuration: 0.08, thenDragTo: start.withOffset(CGVector(dx: 0, dy: distance)),
                            withVelocity: 550, thenHoldForDuration: 0.5)
                assertTableStable("Dragging on the hand preserves the mounted table and host")
                assertFrame(of: chooser, matches: chooserFrame, message: "Dragging keeps Build in place")
                assertFrame(of: hand, matches: handFrame, message: "Dragging keeps the hand in place")
            }
        }
        checkRow("Build choices", dragFromHand: !checkTimedReminder)
        cancel.tap()
        XCTAssertTrue(cancel.waitForNonExistence(timeout: 5))
        assertTableStable("Cancelling Build preserves the mounted table")
        if checkTimedReminder {
            let cue = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", "Ready to end turn"), object: end)
            wait(for: [cue], timeout: 70)
            assertFrame(of: end, matches: endFrame, message: "Reminder preserves End Turn target")
            attachScreenshot(named: "End turn reminder")
            end.tap()
            let keep = messages.buttons["uls.turn.endConfirmation.cancel"].firstMatch
            XCTAssertTrue(waitForHittable(keep, timeout: 5))
            XCTAssertNotEqual(end.value as? String, "Ready to end turn")
            keep.tap()
        }
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        checkRow("Build reopened")
        messages.buttons["uls.preview.build.choice.buildCity"].firstMatch.tap()
        try tapFirstBoardTarget(kind: "node", requiresConfirmation: true)
        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("status=Published city upgrade"), after)
        checkRow("Build after spending")
        XCTAssertTrue(turnElement(identifier: "uls.build.stock.buildCity", labels: []).exists)
        XCTAssertEqual(gameplayActionEvidenceValue(), after)
    }

    func testBuildSupplyAfterCityUpgrade() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "End turn action")
        hideUXLabChromeWithoutChangingFixture()
        let build = messages.buttons["uls.turnObject.build"].firstMatch
        let before = gameplayActionEvidenceValue()
        XCTAssertTrue(waitForHittable(build, timeout: 5))
        build.tap()
        let city = messages.buttons["uls.preview.build.choice.buildCity"].firstMatch
        let settlement = messages.buttons["uls.preview.build.choice.buildSettlement"].firstMatch
        XCTAssertTrue(waitForHittable(city, timeout: 5))
        XCTAssertTrue((city.value as? String ?? "").hasPrefix("3 left,"))
        XCTAssertTrue((settlement.value as? String ?? "").hasPrefix("4 left,"))
        attachScreenshot(named: "Before city upgrade")
        city.tap()
        try tapFirstBoardTarget(kind: "node", requiresConfirmation: true)
        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("rev=10"), after)
        XCTAssertTrue(after.contains("status=Published city upgrade"), after)
        XCTAssertTrue(waitForHittable(build, timeout: 5))
        build.tap()
        XCTAssertTrue(waitForHittable(settlement, timeout: 5))
        XCTAssertTrue((settlement.value as? String ?? "").hasPrefix("5 left,"))
        let spent = turnElement(identifier: "uls.build.stock.buildCity", labels: [])
        XCTAssertTrue((spent.value as? String ?? "").hasPrefix("2 left,"))
        XCTAssertFalse(city.exists)
        XCTAssertEqual(gameplayActionEvidenceValue(), after)
        attachScreenshot(named: "After city upgrade")
    }

    func testGameplayActionBuildCityRapidDoubleTapCommitsCanonicalState() throws {
        openUnluckySevensExtension()
        loadDirectGameplayActionFixture(
            identifier: "uls.uxLab.cleanShot.cityAtSettlementLimit.direct",
            label: "Clean city at settlement limit"
        )
        _ = waitForGameplayActionEvidence(containing: "status=UX Lab loaded City at settlement limit", timeout: 6)
        let close = messages.buttons["uls.purchase.close"].firstMatch
        if close.waitForExistence(timeout: 2) { close.tap() }
        let before = gameplayActionEvidenceValue()
        XCTAssertTrue(before.contains("R15/S0/C3"), before)
        chooseBuildAction(identifier: "uls.physicalProps.build.buildCity")
        let target = try XCTUnwrap(boardTargetCoordinate(kind: "node", timeout: 5))
        target.boardHost.coordinate(withNormalizedOffset: target.normalizedOffset).doubleTap()

        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("rev=10"), after)
        XCTAssertTrue(after.contains("status=Published city upgrade"), after)
        XCTAssertTrue(after.contains("rawError=-"), after)
        XCTAssertTrue(after.contains("R15/S1/C2"), after)
        attachGameplayActionEvidence(name: "Build City Rapid Double Tap", before: before, after: after)
    }

    func testGameplayActionMoveRobberCommitsCanonicalState() throws {
        openUnluckySevensExtension()
        loadDirectGameplayActionFixture(
            identifier: "uls.uxLab.cleanShot.robberAction.direct",
            label: "Clean robber action"
        )

        let before = gameplayActionEvidenceValue()
        XCTAssertTrue(before.contains("rev=12"), before)
        let previousRobber = evidenceField("robber", in: before)
        try tapFirstBoardTarget(kind: "tile", requiresConfirmation: false)

        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("rev=13"), after)
        XCTAssertTrue(after.contains("status=Published robber move"), after)
        XCTAssertNotEqual(evidenceField("robber", in: after), previousRobber)
        XCTAssertTrue(after.contains("rawError=-"), after)
        attachGameplayActionEvidence(name: "Move Robber", before: before, after: after)
    }

    func testGameplayActionChooseRobberVictimCommitsCanonicalState() throws {
        openUnluckySevensExtension()
        loadDirectGameplayActionFixture(
            identifier: "uls.uxLab.cleanShot.robberVictimAction.direct",
            label: "Clean robber victim action"
        )

        let before = gameplayActionEvidenceValue()
        XCTAssertTrue(before.contains("step=needsRobberSteal"), before)
        XCTAssertFalse(before.contains("victims=none"), before)
        try tapFirstBoardTarget(kind: "node", requiresConfirmation: false)

        try finishStealCardChoice(captureFan: true, name: "Seven")

        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("status=Published steal selection"), after)
        XCTAssertTrue(after.contains("step=afterRoll"), after)
        XCTAssertTrue(after.contains("rawError=-"), after)
        attachGameplayActionEvidence(name: "Choose Robber Victim", before: before, after: after)
    }

    func testCaptureMonopolyResourceChoice() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Turn after roll")
        prepareExpandedScreenshot()
        let close = messages.buttons["uls.purchase.close"].firstMatch
        if close.waitForExistence(timeout: 2) { close.tap() }
        let before = gameplayActionEvidenceValue()
        openPlayableDevCard(identifier: "uls.physicalProps.devCard.monopoly")
        selectDevResource(prefix: "Wood,")
        XCTAssertTrue(messages.buttons["uls.physicalProps.devResourceConfirm"].firstMatch.isEnabled)
        attachScreenshot(named: "Monopoly - Choose Wood")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        let play = messages.buttons["uls.physicalProps.devResourceConfirm"].firstMatch
        let cancel = messages.buttons["uls.physicalProps.devResourceCancel"].firstMatch
        XCTAssertEqual(play.label, "Play")
        XCTAssertEqual(cancel.label, "Cancel")
        assertMinimumTarget(play, message: "Play target")
        assertMinimumTarget(cancel, message: "Cancel target")
        let bank = turnElement(identifier: "uls.tabletop.bankRack", labels: ["Bank"])
        XCTAssertNotEqual(bank.value as? String, "Supply levels hidden")
        cancel.tap()
        XCTAssertTrue(turnElement(identifier: "uls.physicalProps.devCard.monopoly", labels: []).waitForExistence(timeout: 4))
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testCaptureYearOfPlentyResourceChoice() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Turn after roll")
        prepareExpandedScreenshot()
        let close = messages.buttons["uls.purchase.close"].firstMatch
        if close.waitForExistence(timeout: 2) { close.tap() }
        let before = gameplayActionEvidenceValue()
        openPlayableDevCard(identifier: "uls.physicalProps.devCard.yearOfPlenty")
        XCTAssertTrue(messages.descendants(matching: .any)["uls.physicalProps.devResourceSpread"].firstMatch.waitForExistence(timeout: 4))
        XCTAssertFalse(messages.buttons["uls.physicalProps.devResourceConfirm"].firstMatch.isEnabled)
        selectDevResource(prefix: "Wood,")
        selectDevResource(prefix: "Brick,")
        XCTAssertTrue(messages.buttons["uls.physicalProps.devResourceConfirm"].firstMatch.isEnabled)
        attachScreenshot(named: "Year of Plenty - Two Resources Selected")
        selectDevResource(prefix: "Wood,")
        let wood = messages.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Wood,")).firstMatch
        XCTAssertEqual(wood.value as? String, "2 selected")
        attachScreenshot(named: "Year of Plenty - Duplicate Resource")
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        let play = messages.buttons["uls.physicalProps.devResourceConfirm"].firstMatch
        let cancel = messages.buttons["uls.physicalProps.devResourceCancel"].firstMatch
        XCTAssertEqual(play.label, "Play")
        XCTAssertEqual(cancel.label, "Cancel")
        assertMinimumTarget(play, message: "Play target")
        assertMinimumTarget(cancel, message: "Cancel target")
        let bank = turnElement(identifier: "uls.tabletop.bankRack", labels: ["Bank"])
        XCTAssertNotEqual(bank.value as? String, "Supply levels hidden")
        cancel.tap()
        XCTAssertTrue(turnElement(identifier: "uls.physicalProps.devCard.monopoly", labels: []).waitForExistence(timeout: 4))
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testGameplayActionPlayMonopolyCommitsCanonicalState() throws {
        openCanonicalPostRollActionFixture()
        let before = gameplayActionEvidenceValue()
        openPlayableDevCard(identifier: "uls.physicalProps.devCard.monopoly")
        selectDevResource(prefix: "Wood,")
        confirmDevResourceSelection()

        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("rev=10"), after)
        XCTAssertTrue(after.contains("status=Published monopoly play"), after)
        XCTAssertTrue(after.contains("rawError=-"), after)
        attachGameplayActionEvidence(name: "Play Monopoly", before: before, after: after)
    }

    func testGameplayActionPlayYearOfPlentyCommitsCanonicalState() throws {
        openCanonicalPostRollActionFixture()
        let before = gameplayActionEvidenceValue()
        openPlayableDevCard(identifier: "uls.physicalProps.devCard.yearOfPlenty")
        selectDevResource(prefix: "Wood,")
        selectDevResource(prefix: "Brick,")
        confirmDevResourceSelection()

        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("rev=10"), after)
        XCTAssertTrue(after.contains("status=Published year-of-plenty play"), after)
        XCTAssertTrue(after.contains("rawError=-"), after)
        attachGameplayActionEvidence(name: "Play Year of Plenty", before: before, after: after)
    }

    func testCaptureKnightBoardChoice() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Turn after roll")
        prepareExpandedScreenshot()
        let close = messages.buttons["uls.purchase.close"].firstMatch
        if close.waitForExistence(timeout: 2) { close.tap() }
        let before = gameplayActionEvidenceValue()
        openPlayableDevCard(identifier: "uls.physicalProps.devCard.knight")
        XCTAssertNotNil(try boardTargetCoordinate(kind: "tile", timeout: 4))
        let cancel = messages.buttons["uls.knight.cancel"].firstMatch
        XCTAssertTrue(cancel.waitForExistence(timeout: 4))
        assertMinimumTarget(cancel, message: "Knight Cancel target")
        let hand = turnElement(identifier: "uls.preview.tableHand", labels: [])
        XCTAssertTrue(hand.waitForExistence(timeout: 4))
        XCTAssertLessThanOrEqual(hand.frame.maxY, cancel.frame.minY - 8)
        attachScreenshot(named: "Knight - Move the Robber")
        cancel.tap()
        XCTAssertTrue(turnElement(identifier: "uls.physicalProps.ownedDevCards", labels: []).waitForExistence(timeout: 4))
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
    }

    func testCaptureRoadBuildingBoardChoices() throws {
        openUnluckySevensExtension()
        loadDirectGameplayActionFixture(
            identifier: "uls.uxLab.cleanShot.roadBuildingExpanded.direct",
            label: "Clean expanded Road Building action"
        )
        prepareExpandedScreenshot(expansionAlreadyRequested: true)
        let before = gameplayActionEvidenceValue()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let frame = board.frame
        openPlayableDevCard(identifier: "uls.physicalProps.devCard.roadBuilding")
        try tapFirstBoardTarget(kind: "edge", requiresConfirmation: false)
        XCTAssertTrue(messages.buttons["uls.roads.cancel"].firstMatch.waitForExistence(timeout: 4))
        XCTAssertFalse(messages.buttons["uls.roads.confirm"].firstMatch.isEnabled)
        attachScreenshot(named: "Road Building - First Road Pending")
        try tapFirstBoardTarget(kind: "edge", requiresConfirmation: false)
        XCTAssertTrue(messages.buttons["uls.roads.confirm"].firstMatch.waitForExistence(timeout: 4))
        let play = messages.buttons["uls.roads.confirm"].firstMatch
        XCTAssertTrue(play.isEnabled)
        XCTAssertEqual(play.label, "Play")
        assertMinimumTarget(play, message: "Road Play target")
        let hand = turnElement(identifier: "uls.preview.tableHand", labels: [])
        XCTAssertTrue(hand.waitForExistence(timeout: 4))
        let controls = turnElement(identifier: "uls.roads.controls", labels: [])
        XCTAssertLessThanOrEqual(hand.frame.maxY, controls.frame.minY - 8)
        attachScreenshot(named: "Road Building - Review Both Roads")
        messages.buttons["uls.roads.undo"].firstMatch.tap()
        XCTAssertFalse(play.isEnabled)
        messages.buttons["uls.roads.undo"].firstMatch.tap()
        XCTAssertFalse(messages.buttons["uls.roads.undo"].firstMatch.isEnabled)
        messages.buttons["uls.roads.cancel"].firstMatch.tap()
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        assertFrame(of: board, matches: frame, message: "Road choices preserve board frame")
    }

    func testGameplayActionPlayRoadBuildingCommitsCanonicalState() throws {
        openUnluckySevensExtension()
        loadDirectGameplayActionFixture(
            identifier: "uls.uxLab.cleanShot.roadBuildingExpanded.direct",
            label: "Clean expanded Road Building action"
        )
        prepareExpandedScreenshot(expansionAlreadyRequested: true)
        let before = gameplayActionEvidenceValue()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let host = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let frame = board.frame
        let mount = boardMountIdentity(of: host)
        openPlayableDevCard(identifier: "uls.physicalProps.devCard.roadBuilding")
        try tapFirstBoardTarget(kind: "edge", requiresConfirmation: false)
        let cancel = messages.buttons["uls.roads.cancel"].firstMatch
        XCTAssertTrue(waitForHittable(cancel, timeout: 4)); cancel.tap()
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        XCTAssertFalse(messages.buttons["uls.roads.confirm"].firstMatch.exists)
        openPlayableDevCard(identifier: "uls.physicalProps.devCard.roadBuilding")
        try tapFirstBoardTarget(kind: "edge", requiresConfirmation: false)
        try tapFirstBoardTarget(kind: "edge", requiresConfirmation: false)

        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        let undo = messages.buttons["uls.roads.undo"].firstMatch
        XCTAssertTrue(waitForHittable(undo, timeout: 4)); undo.tap()
        try tapFirstBoardTarget(kind: "edge", requiresConfirmation: false)
        undo.tap()
        undo.tap()
        try tapFirstBoardTarget(kind: "edge", requiresConfirmation: false)
        try tapFirstBoardTarget(kind: "edge", requiresConfirmation: false)
        XCTAssertEqual(gameplayActionEvidenceValue(), before)
        assertFrame(of: board, matches: frame, message: "Road drafts preserve board frame")
        XCTAssertEqual(boardMountIdentity(of: host), mount)
        let controls = messages.descendants(matching: .any)["uls.roads.controls"].firstMatch
        XCTAssertGreaterThanOrEqual(controls.frame.minY, board.frame.maxY - 1)
        attachScreenshot(named: "Review Road Building")
        let confirm = messages.buttons["uls.roads.confirm"].firstMatch
        XCTAssertTrue(waitForHittable(confirm, timeout: 4)); confirm.tap()
        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("rev=10"), after)
        XCTAssertTrue(after.contains("status=Published road-building play"), after)
        XCTAssertTrue(after.contains("rawError=-"), after)
        attachGameplayActionEvidence(name: "Play Road Building", before: before, after: after)
    }

    func testGameplayActionPlayKnightCommitsCanonicalState() throws {
        openCanonicalPostRollActionFixture()
        let before = gameplayActionEvidenceValue()
        openPlayableDevCard(identifier: "uls.physicalProps.devCard.knight")
        let tile = try XCTUnwrap(evidenceField("knightStealTile", in: before))
        XCTAssertNotEqual(tile, "-")
        try tapFirstBoardTarget(kind: "tile" + tile, requiresConfirmation: false)

        if let victim = try boardTargetCoordinate(kind: "node", timeout: 1.5) {
            tapBoardTarget(victim)
        }

        try finishStealCardChoice(captureFan: false, name: "Knight")

        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("rev=10"), after)
        XCTAssertTrue(after.contains("status=Published knight play"), after)
        XCTAssertTrue(after.contains("rawError=-"), after)
        attachGameplayActionEvidence(name: "Play Knight", before: before, after: after)
    }

    private func finishStealCardChoice(captureFan: Bool, name: String) throws {
        let card = messages.buttons["uls.steal.card.0"].firstMatch
        XCTAssertTrue(card.waitForExistence(timeout: 5), "Expected the real private steal choice")
        if captureFan { attachScreenshot(named: name + " - Face Down Fan") }
        card.tap()
        let overlay = turnElement(identifier: "uls.steal", labels: [])
        let reveal = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", "revealed"), object: overlay)
        XCTAssertEqual(XCTWaiter.wait(for: [reveal], timeout: 6), .completed)
        XCTAssertFalse(card.isEnabled, "A chosen card cannot send again")
        attachScreenshot(named: name + " - Accepted Resource Reveal")
        let continueButton = messages.buttons["uls.steal.continue"].firstMatch
        if continueButton.exists { continueButton.tap() }
        XCTAssertTrue(overlay.waitForNonExistence(timeout: 8))
    }

    func testGameplayGuardrailCancelTransientActionsPreserveCanonicalState() throws {
        openCanonicalPostRollActionFixture()

        let before = gameplayActionEvidenceValue()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let boardHost = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        XCTAssertTrue(board.waitForExistence(timeout: 5))
        XCTAssertTrue(boardHost.waitForExistence(timeout: 4))
        let boardFrame = board.frame
        let boardHostValue = String(describing: boardHost.value)

        chooseBuildAction(identifier: "uls.physicalProps.build.buildRoad")
        XCTAssertNotNil(try boardTargetCoordinate(kind: "edge", timeout: 4))
        let build = turnElement(identifier: "uls.turnObject.build", labels: ["Build"])
        build.tap()
        XCTAssertNil(try boardTargetCoordinate(kind: "edge", timeout: 1))
        XCTAssertEqual(gameplayActionEvidenceValue(), before)

        let trade = turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"])
        XCTAssertTrue(trade.waitForExistence(timeout: 4))
        trade.tap()
        let playerTrade = messages.buttons["Player Trade"].firstMatch
        XCTAssertTrue(playerTrade.waitForExistence(timeout: 4))
        playerTrade.tap()
        let giveWood = messages.buttons["Add Wood to Give"].firstMatch
        let getBrick = messages.buttons["Add Brick to Get"].firstMatch
        XCTAssertTrue(giveWood.waitForExistence(timeout: 4))
        XCTAssertTrue(getBrick.waitForExistence(timeout: 4))
        giveWood.tap()
        getBrick.tap()
        let closeTrade = messages.buttons["uls.physicalTrade.close"].firstMatch
        XCTAssertTrue(closeTrade.waitForExistence(timeout: 4))
        closeTrade.tap()
        XCTAssertTrue(giveWood.waitForNonExistence(timeout: 4))
        XCTAssertEqual(gameplayActionEvidenceValue(), before)

        let end = turnElement(identifier: "uls.turnObject.endTurn", labels: ["End", "End Turn"])
        XCTAssertTrue(end.waitForExistence(timeout: 4))
        end.tap()
        let confirmation = turnElement(identifier: "uls.turn.endConfirmation", labels: [])
        XCTAssertTrue(confirmation.waitForExistence(timeout: 4))
        let keepPlaying = messages.buttons["uls.turn.endConfirmation.cancel"].firstMatch
        XCTAssertTrue(keepPlaying.waitForExistence(timeout: 4))
        keepPlaying.tap()
        XCTAssertTrue(confirmation.waitForNonExistence(timeout: 4))

        let after = gameplayActionEvidenceValue()
        XCTAssertEqual(after, before, "Cancelling transient UI must not publish canonical state.")
        XCTAssertEqual(board.frame, boardFrame)
        XCTAssertEqual(String(describing: boardHost.value), boardHostValue)
        attachGameplayActionEvidence(name: "Cancelled Build Trade and End Turn", before: before, after: after)
        attachScreenshot(named: "Gameplay Guardrails - Cancelled Actions Preserve State")
    }

    func testGameplayGuardrailDeclineTradeCommitsCanonicalState() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadNotPrimaryOfferSlice()

        let before = gameplayActionEvidenceValue()
        let trade = turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"])
        XCTAssertTrue(trade.waitForExistence(timeout: 8))
        trade.tap()
        let decline = messages.buttons["Decline"].firstMatch
        XCTAssertTrue(decline.waitForExistence(timeout: 4))
        XCTAssertTrue(decline.isEnabled)
        decline.tap()

        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 6)
        XCTAssertTrue(after.contains("rev=14"), after)
        XCTAssertTrue(after.contains("status=Applied trade decline"), after)
        XCTAssertFalse(after.contains("responses=none"), after)
        XCTAssertTrue(after.contains("rawError=-"), after)
        attachGameplayActionEvidence(name: "Trade Decline", before: before, after: after)
    }

    func testGameplayGuardrailWaitingPlayerCannotAct() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadNotPrimaryWaitingSlice()

        let before = gameplayActionEvidenceValue()
        let hand = turnElement(identifier: "uls.physicalProps.hand", labels: ["Hand"])
        XCTAssertTrue(hand.waitForExistence(timeout: 8))
        XCTAssertFalse(messages.buttons["uls.turnObject.build"].firstMatch.exists)
        XCTAssertFalse(messages.buttons["uls.turnObject.trade"].firstMatch.exists)
        XCTAssertFalse(messages.buttons["uls.turnObject.endTurn"].firstMatch.exists)
        hand.tap()
        let actionSpread = turnElement(
            identifier: "uls.physicalProps.actionSpread",
            labels: [],
            timeout: 1
        )
        XCTAssertTrue(actionSpread.waitForExistence(timeout: 3))
        XCTAssertEqual(actionSpread.value as? String, "Hand")
        XCTAssertFalse(
            messages.buttons.matching(
                NSPredicate(format: "identifier BEGINSWITH %@", "uls.physicalProps.devCard.")
            ).allElementsBoundByIndex.contains { $0.isEnabled },
            "A waiting player may inspect their Hand but cannot play a Dev Card."
        )

        let after = gameplayActionEvidenceValue()
        XCTAssertEqual(after, before, "A waiting player must not publish or reveal active-turn actions.")
        attachGameplayActionEvidence(name: "Waiting Player Cannot Act", before: before, after: after)
        attachScreenshot(named: "Gameplay Guardrails - Waiting Player")
    }

    func testGameplayActionVictoryPointReachesGameOverSurface() throws {
        openUnluckySevensExtension()
        loadDirectGameplayActionFixture(
            identifier: "uls.uxLab.cleanShot.victoryAction.direct",
            label: "Clean victory action"
        )
        let before = waitForGameplayActionEvidence(
            containing: "status=UX Lab loaded Victory action",
            timeout: 6
        )
        XCTAssertTrue(before.contains("phase=turn"), before)
        XCTAssertTrue(before.contains("winner=-"), before)

        openPlayableDevCard(identifier: "uls.physicalProps.devCard.victoryPoint")

        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 8)
        XCTAssertTrue(after.contains("rev=18"), after)
        XCTAssertTrue(after.contains("phase=gameOver"), after)
        XCTAssertTrue(after.contains("winner=host"), after)
        XCTAssertTrue(after.contains("winningVP=10"), after)
        XCTAssertTrue(after.contains("status=Published victory-point reveal"), after)
        XCTAssertTrue(after.contains("rawError=-"), after)
        XCTAssertTrue(
            messages.descendants(matching: .any)["uls.endScreen"].firstMatch
                .waitForExistence(timeout: 6)
        )
        let settings = messages.buttons["uls.endScreen.settings"].firstMatch
        XCTAssertTrue(settings.waitForExistence(timeout: 4))
        settings.tap()
        messages.buttons["uls.settings.help"].firstMatch.tap()
        messages.buttons["uls.settings.help.gameUpdate"].firstMatch.tap()
        let resend = messages.buttons["uls.settings.resendUpdate"].firstMatch
        XCTAssertTrue(resend.waitForExistence(timeout: 4))
        resend.tap()
        messages.buttons["Back to Help"].firstMatch.tap()
        messages.buttons["Back to Settings"].firstMatch.tap()
        messages.buttons["Done"].firstMatch.tap()
        let resent = waitForGameplayActionEvidence(containing: "status=Resent game update", timeout: 6)
        XCTAssertEqual(evidenceField("hash", in: resent), evidenceField("hash", in: after))
        XCTAssertEqual(evidenceField("rev", in: resent), evidenceField("rev", in: after))
        XCTAssertEqual(evidenceField("winner", in: resent), "host")
        attachGameplayActionEvidence(name: "Resend Winning Snapshot", before: after, after: resent)
        attachGameplayActionEvidence(name: "Reveal Winning Victory Point", before: before, after: after)
        attachScreenshot(named: "Complete Match - Winning Action")
    }

    func testResendGameUpdatePreservesCanonicalState() throws {
        openUnluckySevensExtension()
        loadDirectGameplayActionFixture(identifier: "uls.uxLab.cleanShot.endTurnAction.direct",
                                        label: "Clean end turn action")
        let before = gameplayActionEvidenceValue()
        let menu = openCurrentGameLifecycleMenu()
        menu.tap()
        let resend = messages.buttons["Resend Game Update"].firstMatch
        XCTAssertTrue(resend.waitForExistence(timeout: 4))
        resend.tap()
        let after = waitForGameplayActionEvidence(containing: "status=Resent game update", timeout: 6)
        // Everything before the presentation status is canonical game evidence.
        XCTAssertEqual(before.components(separatedBy: "status=").first,
                       after.components(separatedBy: "status=").first)
        XCTAssertTrue(after.contains("rawError=-"), after)
        attachGameplayActionEvidence(name: "Resend Same Snapshot", before: before, after: after)
        attachScreenshot(named: "Game Information - Resend Update")
    }

    func testLegacyWinningGameCanDeclareVictoryFromGameInformation() throws {
        openUnluckySevensExtension()
        loadDirectGameplayActionFixture(
            identifier: "uls.uxLab.cleanShot.victoryAction.direct",
            label: "Clean victory action"
        )
        let before = waitForGameplayActionEvidence(
            containing: "status=UX Lab loaded Victory action",
            timeout: 6
        )
        XCTAssertTrue(before.contains("phase=turn"), before)
        XCTAssertTrue(before.contains("winner=-"), before)

        let menu = openCurrentGameLifecycleMenu()
        menu.tap()
        let declare = messages.buttons["Declare Victory"].firstMatch
        XCTAssertTrue(declare.waitForExistence(timeout: 4))
        declare.tap()

        let after = waitForGameplayActionEvidenceChange(from: before, timeout: 8)
        XCTAssertTrue(after.contains("rev=18"), after)
        XCTAssertTrue(after.contains("phase=gameOver"), after)
        XCTAssertTrue(after.contains("winner=host"), after)
        XCTAssertTrue(after.contains("winningVP=10"), after)
        XCTAssertTrue(after.contains("status=Published victory-point reveal"), after)
        XCTAssertTrue(after.contains("rawError=-"), after)
        XCTAssertTrue(
            messages.descendants(matching: .any)["uls.endScreen"].firstMatch
                .waitForExistence(timeout: 6)
        )
        attachGameplayActionEvidence(name: "Reveal Winning Victory Point", before: before, after: after)
        attachScreenshot(named: "Legacy Winning Game - Declared Victory")
    }

    func testExpandedRollPlayback() throws {
        verifyRollPlayback(compact: false)
    }

    func testExpandedSkippedRollPlayback() throws {
        verifyRollPlayback(compact: false, skipsAnimations: true)
    }

    func testCompactRollPlayback() throws {
        verifyRollPlayback(compact: true)
    }

    private func verifyRollPlayback(compact: Bool, skipsAnimations: Bool = false) {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Turn needs roll only")
        hideUXLabChromeWithoutChangingFixture()
        let roll = turnElement(identifier: "uls.startTurn.roll", labels: ["Roll dice"])
        XCTAssertTrue(waitForHittable(roll, timeout: 8))
        let canvas = messages.descendants(matching: .any)["uls.host.usableCanvas"].firstMatch
        let style = compact ? "style=compact" : "style=expanded"
        let hostReady = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value CONTAINS %@", style), object: canvas)
        XCTAssertEqual(XCTWaiter.wait(for: [hostReady], timeout: 8), .completed, String(describing: canvas.value))
        XCTAssertEqual(evidenceField("rev", in: gameplayActionEvidenceValue()), "8")
        attachScreenshot(named: compact ? "Compact before roll" : "Expanded before roll")
        let center = canvas.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let bowl = messages.buttons["uls.startTurn.diceRoll"].firstMatch
        roll.tap()
        if !compact && !skipsAnimations {
            // Tap before waiting for the accessibility tree so the roll is still moving.
            center.tap()
        }
        XCTAssertTrue(bowl.waitForExistence(timeout: 8))
        if compact {
            // The compact journey lets the dice finish naturally after expansion.
            let settled = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label BEGINSWITH 'Rolled '"), object: bowl)
            XCTAssertEqual(XCTWaiter.wait(for: [settled], timeout: 10), .completed)
        }
        XCTAssertEqual(bowl.label, "Rolled 3 and 2")
        XCTAssertTrue(String(describing: canvas.value).contains("style=expanded"))
        XCTAssertEqual(evidenceField("rev", in: gameplayActionEvidenceValue()), "9")
        attachScreenshot(named: "Settled dice")
        bowl.tap()
        XCTAssertTrue(bowl.waitForNonExistence(timeout: 8))
        let after = gameplayActionEvidenceValue()
        XCTAssertEqual(evidenceField("rev", in: after), "9", after)
        XCTAssertFalse(after.contains("step=needsRoll"))
        attachScreenshot(named: "After roll")
    }

    func testSettleStartOfTurnDiceBowlForDirectStill() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadStartTurnGameplaySlice()
        let roll = turnElement(
            identifier: "uls.startTurn.roll",
            labels: ["Roll dice"]
        )
        XCTAssertTrue(roll.waitForExistence(timeout: 8))
        roll.tap()
        Thread.sleep(forTimeInterval: 1.50)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = "Start of Turn - 3D Dice Bowl"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testRecordStartOfTurnDiceRollForDirectVideo() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadStartTurnGameplaySlice()
        let roll = turnElement(
            identifier: "uls.startTurn.roll",
            labels: ["Roll dice"]
        )
        XCTAssertTrue(roll.waitForExistence(timeout: 8))
        XCTContext.runActivity(named: "External recording arm window") { _ in
            Thread.sleep(forTimeInterval: 5)
        }
        roll.tap()
        Thread.sleep(forTimeInterval: 3.4)
    }

    func testCaptureStartOfTurnDiceRollFrames() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadStartTurnGameplaySlice()
        let roll = turnElement(
            identifier: "uls.startTurn.roll",
            labels: ["Roll dice"]
        )
        XCTAssertTrue(roll.waitForExistence(timeout: 8))

        attachDiceRollFrame(index: 0)
        roll.tap()
        for index in 1...14 {
            Thread.sleep(forTimeInterval: 0.12)
            attachDiceRollFrame(index: index)
        }
        Thread.sleep(forTimeInterval: 0.45)
        attachDiceRollFrame(index: 15)
    }

    func testCaptureNarrowShortResponsiveCheckpoint() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadTurnGameplaySlice()
        collapseUXLabPanelIfExpanded()

        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let boardHost = turnElement(identifier: "uls.tabletop.boardHost", labels: [])
        let hand = turnElement(identifier: "uls.physicalProps.hand", labels: ["Hand"])
        let build = turnElement(identifier: "uls.turnObject.build", labels: ["Build"])
        let trade = turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"])
        let end = turnElement(identifier: "uls.turnObject.endTurn", labels: ["End", "End Turn"])
        let turnObjects = [hand, build, trade, end]
        XCTAssertTrue(board.waitForExistence(timeout: 8))
        XCTAssertTrue(boardHost.waitForExistence(timeout: 4))
        XCTAssertEqual(
            boardHost.frame.width / boardHost.frame.height,
            430.0 / 520.0,
            accuracy: 0.01,
            "The live board host must preserve the canonical ocean aspect ratio."
        )
        for object in turnObjects {
            XCTAssertTrue(object.waitForExistence(timeout: 4))
            XCTAssertGreaterThanOrEqual(object.frame.width, 44)
            XCTAssertGreaterThanOrEqual(object.frame.height, 44)
        }
        let initialHostDiagnostic = assertTabletopLayoutContract(
            board: board,
            bottomRegion: turnElement(identifier: "uls.turn.objectRail", labels: []),
            interactiveElements: turnObjects
        )
        let hostDiagnosticAttachment = XCTAttachment(string: initialHostDiagnostic)
        hostDiagnosticAttachment.name = "Host Layout Diagnostics"
        hostDiagnosticAttachment.lifetime = .keepAlways
        add(hostDiagnosticAttachment)
        let initialBoardMount = boardMountIdentity(of: boardHost)
        let fixedBoardFrame = board.frame
        let fixedTurnObjectFrames = turnObjects.map(\.frame)
        attachScreenshot(named: "Responsive 01 - Normal Turn")

        let gameInfo = currentGameInformationEntry()
        XCTAssertTrue(gameInfo.waitForExistence(timeout: 4))
        gameInfo.tap()
        let gameInfoSurface = turnElement(identifier: "uls.turn.gameInfo", labels: [])
        XCTAssertTrue(gameInfoSurface.waitForExistence(timeout: 4))
        XCTAssertEqual(gameInfoSurface.frame.midX, fixedBoardFrame.midX, accuracy: 2)
        assertFrame(of: board, matches: fixedBoardFrame, message: "Players must not resize the board.")
        for (object, expectedFrame) in zip(turnObjects, fixedTurnObjectFrames) {
            assertFrame(of: object, matches: expectedFrame, message: "Players must not move the fixed turn rail.")
        }
        XCTAssertEqual(
            currentHostDiagnosticValue(),
            initialHostDiagnostic,
            "Players must not republish the settled Messages host layout."
        )
        attachScreenshot(named: "Responsive 02 - Players")

        let closeGameInfo = messages.buttons["uls.gameInfo.close"].firstMatch
        XCTAssertTrue(closeGameInfo.waitForExistence(timeout: 4))
        closeGameInfo.tap()
        XCTAssertTrue(gameInfoSurface.waitForNonExistence(timeout: 4))

        let currentTrade = turnElement(
            identifier: "uls.turnObject.trade",
            labels: ["Trade"]
        )
        XCTAssertTrue(currentTrade.waitForExistence(timeout: 4))
        let currentTradeFrame = currentTrade.frame
        messages.coordinate(withNormalizedOffset: .zero)
            .withOffset(CGVector(dx: currentTradeFrame.midX, dy: currentTradeFrame.midY))
            .tap()
        let tradeSurface = turnElement(identifier: "uls.turn.tradeSurface", labels: [])
        XCTAssertTrue(
            tradeSurface.waitForExistence(timeout: 4),
            "Trade must finish its route transition before the harness selects a trade kind."
        )
        let playerTrade = exactLabelElement("Player Trade")
        XCTAssertTrue(playerTrade.waitForExistence(timeout: 4))
        playerTrade.tap()
        let tradeComposer = turnElement(
            identifier: "uls.physicalTrade.composerPanel",
            labels: ["Player Trade"]
        )
        XCTAssertTrue(tradeComposer.waitForExistence(timeout: 4))
        assertElement(
            tradeComposer,
            isContainedIn: messages.windows.firstMatch.frame,
            message: "Trade composer must remain fully visible in the Messages host."
        )
        assertFrame(of: board, matches: fixedBoardFrame, message: "Trade must not resize the board.")
        for (object, expectedFrame) in zip(turnObjects, fixedTurnObjectFrames) {
            assertFrame(of: object, matches: expectedFrame, message: "Trade must not move the fixed turn rail.")
        }
        XCTAssertEqual(
            currentHostDiagnosticValue(),
            initialHostDiagnostic,
            "Trade must not republish the settled Messages host layout."
        )
        let currentBoardHost = turnElement(
            identifier: "uls.tabletop.boardHost",
            labels: ["Live game board host"]
        )
        XCTAssertEqual(
            boardMountIdentity(of: currentBoardHost),
            initialBoardMount,
            "Trade must preserve the mounted SpriteKit host."
        )
        _ = assertTabletopLayoutContract(
            board: board,
            bottomRegion: turnElement(identifier: "uls.turn.objectRail", labels: []),
            interactiveElements: turnObjects,
            protectedOverlays: [tradeComposer]
        )
        attachScreenshot(named: "Responsive 03 - Trade Composer")
    }

    func testOpenMessagesExtensionAndCaptureTurnGameplaySlice() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadTurnGameplaySlice()

        XCTAssertTrue(
            turnElement(identifier: "uls.physicalProps.hand", labels: ["Hand"])
                .waitForExistence(timeout: 8),
            "Expected the turn gameplay fixture to render."
        )
        for _ in 0..<3 {
            let currentWheatCard = messages.descendants(matching: .any)[
                "uls.physicalProps.handCard.wheat"
            ]
            if currentWheatCard.waitForExistence(timeout: 2),
               currentWheatCard.label.contains("5 owned") {
                break
            }
            restoreUXLabChrome()
            loadTurnGameplaySlice()
            Thread.sleep(forTimeInterval: 0.5)
        }
        let loadedWheatCard = messages.descendants(matching: .any)[
            "uls.physicalProps.handCard.wheat"
        ]
        XCTAssertTrue(loadedWheatCard.waitForExistence(timeout: 4))
        XCTAssertTrue(loadedWheatCard.label.contains("5 owned"))
        collapseUXLabPanelIfExpanded()
        let settingsHookEvidence = turnElement(
            identifier: "uls.settings.hookEvidence",
            labels: ["Settings hook invocations"]
        )
        let settingsButton = turnElement(identifier: "", labels: ["Settings"])
        XCTAssertTrue(settingsHookEvidence.waitForExistence(timeout: 4))
        XCTAssertTrue(settingsButton.waitForExistence(timeout: 4))
        let initialSettingsHookValue = String(describing: settingsHookEvidence.value)
        settingsButton.tap()
        XCTAssertTrue(
            messages.descendants(matching: .any)["uls.settings.surface"]
                .firstMatch.waitForExistence(timeout: 4),
            "Expected Settings to open over gameplay."
        )
        XCTAssertTrue(
            waitForValueChange(
                of: settingsHookEvidence,
                from: initialSettingsHookValue,
                timeout: 4
            ),
            "Expected Settings to invoke the root navigation hook without requiring a destination in this slice."
        )
        messages.buttons["Done"].firstMatch.tap()
        let handButton = turnElement(identifier: "uls.physicalProps.hand", labels: ["Hand"])
        XCTAssertTrue(handButton.waitForExistence(timeout: 4), "Expected the fixed Hand object.")
        let handAccessibilityState = [
            handButton.label,
            String(describing: handButton.value),
        ]
        .joined(separator: " ")
        XCTAssertTrue(
            handAccessibilityState.contains("resource cards"),
            "Hand must expose its total resource-card count before opening."
        )
        XCTAssertNotNil(
            handAccessibilityState.rangeOfCharacter(from: .decimalDigits),
            "Hand must expose a numeric total resource-card count."
        )
        let buildButton = turnElement(identifier: "uls.turnObject.build", labels: ["Build"])
        let tradeButton = turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"])
        let endButton = turnElement(identifier: "uls.turnObject.endTurn", labels: ["End", "End Turn"])
        let turnObjects = [handButton, buildButton, tradeButton, endButton]
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let boardHost = turnElement(identifier: "uls.tabletop.boardHost", labels: ["Live game board host"])
        let bankRack = turnElement(identifier: "uls.tabletop.bankRack", labels: ["Bank"])
        let publicRail = turnElement(identifier: "uls.turn.publicRail", labels: [])
        let status = turnElement(identifier: "uls.turn.topBar", labels: [])
        let actionWell = turnElement(identifier: "uls.turn.actionWell", labels: ["Reserved turn action well"])
        let handSurface = turnElement(identifier: "uls.physicalProps.actionSpread", labels: [])
        XCTAssertTrue(board.waitForExistence(timeout: 4), "Expected the live board container to be measurable.")
        XCTAssertTrue(boardHost.waitForExistence(timeout: 4), "Expected the live board host identity marker.")
        XCTAssertTrue(bankRack.waitForExistence(timeout: 4), "Expected the bank rack to be measurable.")
        XCTAssertTrue(publicRail.waitForExistence(timeout: 4), "Expected the public table rail.")
        XCTAssertTrue(status.waitForExistence(timeout: 4), "Expected the fixed turn status.")
        XCTAssertTrue(actionWell.waitForExistence(timeout: 4), "Expected the fixed reserved action well.")
        XCTAssertTrue(handSurface.waitForExistence(timeout: 4), "Expected Hand to own the default action well.")
        let fixedBoardFrame = board.frame
        let fixedBankRackFrame = bankRack.frame
        let fixedPublicRailFrame = publicRail.frame
        let fixedStatusFrame = status.frame
        let fixedActionWellFrame = actionWell.frame
        let safeFrame = messages.windows.firstMatch.frame
        expectedTurnActionWellFrame = fixedActionWellFrame
        assertElement(handSurface, isContainedIn: fixedActionWellFrame, message: "Hand must stay inside the reserved action well.")
        let fixedTurnObjectFrames = turnObjects.map(\.frame)
        let fixedTurnRailFrame = unionFrame(of: turnObjects)
        let fixedBoardHostFrame = boardHost.frame
        let fixedBoardHostValue = String(describing: boardHost.value)
        let fixedBoardMount = boardMountIdentity(of: boardHost)
        XCTAssertFalse(fixedBoardHostValue.isEmpty)
        for object in turnObjects {
            XCTAssertTrue(object.exists, "Expected every executable turn object at its fixed anchor.")
            XCTAssertGreaterThanOrEqual(object.frame.width, 44)
            XCTAssertGreaterThanOrEqual(object.frame.height, 44)
        }
        let collapsedBankAccessibility = [bankRack.label, bankRack.value as? String ?? ""].joined(separator: " ")
        XCTAssertEqual(bankRack.label, "Bank")
        XCTAssertNil(
            collapsedBankAccessibility.rangeOfCharacter(from: .decimalDigits),
            "Collapsed Bank accessibility must not disclose exact counts."
        )
        XCTAssertFalse(messages.staticTexts["19"].firstMatch.exists)
        XCTAssertFalse(
            messages.descendants(matching: .any)
                .matching(NSPredicate(format: "label CONTAINS[c] %@", "left in bank"))
                .firstMatch
                .exists,
            "Collapsed Bank must not expose exact count labels before it is tapped."
        )
        assertPersistentTurnGeometry(
            board: board, boardFrame: fixedBoardFrame,
            boardHost: boardHost, boardHostValue: fixedBoardHostValue,
            bankRack: bankRack, bankRackFrame: fixedBankRackFrame,
            publicRail: publicRail, publicRailFrame: fixedPublicRailFrame,
            status: status, statusFrame: fixedStatusFrame,
            turnObjects: turnObjects, turnObjectFrames: fixedTurnObjectFrames,
            turnRailFrame: fixedTurnRailFrame, route: "Hand"
        )
        attachScreenshot(named: "Unlucky Sevens - turn gameplay open hand")

        let concealedBankValue = String(describing: bankRack.value)
        bankRack.tap()
        XCTAssertTrue(
            waitForValueChange(of: bankRack, from: concealedBankValue, timeout: 4),
            "Expected qualitative Bank levels after tapping the public Bank object."
        )
        XCTAssertNil(
            String(describing: bankRack.value).rangeOfCharacter(from: .decimalDigits),
            "Revealed Bank accessibility must expose only H/M/L levels."
        )
        XCTAssertTrue(handSurface.exists, "Bank reveal must not replace the selected Hand spread.")
        assertFrame(
            of: board,
            matches: fixedBoardFrame,
            message: "The board frame must stay fixed when Bank opens."
        )
        assertFrame(
            of: bankRack,
            matches: fixedBankRackFrame,
            message: "The Bank object must stay fixed when its counts open."
        )
        assertFrame(
            of: publicRail,
            matches: fixedPublicRailFrame,
            message: "The public rail must stay fixed when Bank opens."
        )
        assertFrame(
            of: status,
            matches: fixedStatusFrame,
            message: "The top status must stay fixed when Bank opens."
        )
        XCTAssertEqual(boardMountIdentity(of: boardHost), fixedBoardMount)
        assertPersistentTurnGeometry(
            board: board, boardFrame: fixedBoardFrame,
            boardHost: boardHost, boardHostValue: fixedBoardHostValue,
            bankRack: bankRack, bankRackFrame: fixedBankRackFrame,
            publicRail: publicRail, publicRailFrame: fixedPublicRailFrame,
            status: status, statusFrame: fixedStatusFrame,
            turnObjects: turnObjects, turnObjectFrames: fixedTurnObjectFrames,
            turnRailFrame: fixedTurnRailFrame, route: "Bank"
        )
        attachScreenshot(named: "Unlucky Sevens - turn gameplay bank open")

        let revealedBankValue = String(describing: bankRack.value)
        bankRack.tap()
        XCTAssertTrue(
            waitForValueChange(
                of: bankRack,
                from: revealedBankValue,
                timeout: 4
            ),
            "Expected tapping Bank again to conceal its levels."
        )
        XCTAssertTrue(
            handSurface.exists,
            "Expected Hand to remain open while public Bank information toggles."
        )
        assertElement(handSurface, isContainedIn: fixedActionWellFrame, message: "Hand must reuse the reserved action well.")

        XCTAssertTrue(endButton.waitForExistence(timeout: 4))
        endButton.tap()
        let endConfirmation = turnElement(identifier: "uls.turn.endConfirmation", labels: [])
        XCTAssertTrue(
            endConfirmation.waitForExistence(timeout: 4),
            "Expected inline End Turn confirmation."
        )
        assertElement(endConfirmation, isContainedIn: fixedActionWellFrame, message: "End confirmation must reuse the reserved action well.")
        XCTAssertEqual(boardMountIdentity(of: boardHost), fixedBoardMount)
        assertPersistentTurnGeometry(
            board: board, boardFrame: fixedBoardFrame,
            boardHost: boardHost, boardHostValue: fixedBoardHostValue,
            bankRack: bankRack, bankRackFrame: fixedBankRackFrame,
            publicRail: publicRail, publicRailFrame: fixedPublicRailFrame,
            status: status, statusFrame: fixedStatusFrame,
            turnObjects: turnObjects, turnObjectFrames: fixedTurnObjectFrames,
            turnRailFrame: fixedTurnRailFrame, route: "End confirmation"
        )

        endButton.tap()
        XCTAssertTrue(
            endConfirmation.waitForNonExistence(timeout: 4),
            "Selecting End again must close its inline confirmation."
        )
        XCTAssertFalse(endButton.isSelected)

        let gameInfo = currentGameInformationEntry()
        XCTAssertTrue(gameInfo.waitForExistence(timeout: 4))
        gameInfo.tap()
        let gameInfoSurface = turnElement(identifier: "uls.turn.gameInfo", labels: [])
        XCTAssertTrue(
            gameInfoSurface.waitForExistence(timeout: 4),
            "Expected Game Info to replace End Turn confirmation."
        )
        XCTAssertTrue(
            messages.staticTexts["Last turn: Maya rolled 6, built road, ended turn"]
                .firstMatch
                .waitForExistence(timeout: 4),
            "Expected Game Info to expose one public recent-turn recap."
        )
        let gamesInGameInfo = messages.buttons["uls.gameInfo.games"].firstMatch
        XCTAssertTrue(gamesInGameInfo.waitForExistence(timeout: 4))
        XCTAssertGreaterThanOrEqual(
            gameInfoSurface.frame.height,
            fixedActionWellFrame.height,
            "Centered Game Information must remain tall enough for complete player rows."
        )
        XCTAssertEqual(
            gameInfoSurface.frame.midX,
            fixedBoardFrame.midX,
            accuracy: 2,
            "Game Information must share the mounted board's host-local horizontal center."
        )
        XCTAssertGreaterThan(
            gameInfoSurface.frame.minY,
            fixedStatusFrame.maxY,
            "Game Information must stay below the fixed top status."
        )
        XCTAssertLessThan(
            gameInfoSurface.frame.maxY,
            fixedTurnRailFrame.minY,
            "Game Information must float above the unchanged turn-object rail."
        )
        let localPlayerSummary = messages.staticTexts["Kunal · You"].firstMatch
        XCTAssertTrue(localPlayerSummary.waitForExistence(timeout: 4))
        assertElement(
            localPlayerSummary,
            isContainedIn: gameInfoSurface.frame,
            message: "Game Information must show at least one complete player summary."
        )
        assertElement(
            messages.staticTexts["Last turn: Maya rolled 6, built road, ended turn"].firstMatch,
            isContainedIn: gameInfoSurface.frame,
            message: "The short public recap must be visible inside Game Information."
        )
        let occludedBoardHost = messages.descendants(matching: .any)[
            "uls.tabletop.boardHost.occluded"
        ].firstMatch
        XCTAssertTrue(
            occludedBoardHost.waitForExistence(timeout: 4),
            "The centered Game Information focus veil must keep the live board mounted."
        )
        assertFrame(of: board, matches: fixedBoardFrame, message: "The board must stay fixed for Game Info.")
        assertFrame(
            of: occludedBoardHost,
            matches: fixedBoardHostFrame,
            message: "The live board host must stay fixed behind centered Game Information."
        )
        let occludedBoardHostValue = String(describing: occludedBoardHost.value)
        XCTAssertEqual(
            boardMountIdentity(of: occludedBoardHost),
            fixedBoardMount,
            "Game Information must preserve the mounted SpriteKit host."
        )
        XCTAssertTrue(
            occludedBoardHostValue.contains("occlusion=1.0"),
            "Game Information must report the board as visually occluded."
        )
        assertPersistentTurnGeometry(
            board: board, boardFrame: fixedBoardFrame,
            boardHost: occludedBoardHost, boardHostValue: occludedBoardHostValue,
            bankRack: bankRack, bankRackFrame: fixedBankRackFrame,
            publicRail: publicRail, publicRailFrame: fixedPublicRailFrame,
            status: status, statusFrame: fixedStatusFrame,
            turnObjects: turnObjects, turnObjectFrames: fixedTurnObjectFrames,
            turnRailFrame: fixedTurnRailFrame, route: "Game Info"
        )
        attachScreenshot(named: "Unlucky Sevens - turn gameplay game info")

        let gameInfoFrame = gameInfoSurface.frame
        gamesInGameInfo.tap()
        let inlineGamesList = messages.buttons["uls.gameInfo.players"].firstMatch
        XCTAssertTrue(
            inlineGamesList.waitForExistence(timeout: 4),
            "Games must replace the player rows inside Game Information."
        )
        XCTAssertFalse(localPlayerSummary.exists)
        XCTAssertFalse(messages.descendants(matching: .any)["uls.games.library"].firstMatch.exists)
        let manageGames = messages.buttons["uls.gameInfo.manageGames"].firstMatch
        XCTAssertTrue(manageGames.waitForExistence(timeout: 4))
        XCTAssertEqual(manageGames.label, "Your Games")
        assertMinimumTarget(
            manageGames,
            message: "The labeled Your Games destination must preserve a 44-point target."
        )
        assertFrame(
            of: gameInfoSurface,
            matches: gameInfoFrame,
            message: "Switching from Players to Games must preserve the Game Information frame."
        )
        assertFrame(of: board, matches: fixedBoardFrame, message: "The board must stay fixed for inline Games.")
        assertFrame(
            of: occludedBoardHost,
            matches: fixedBoardHostFrame,
            message: "Switching to Games must not move the live board host."
        )
        XCTAssertEqual(String(describing: occludedBoardHost.value), occludedBoardHostValue)
        attachScreenshot(named: "Unlucky Sevens - turn gameplay inline games")

        let playersInGameInfo = messages.buttons["uls.gameInfo.players"].firstMatch
        XCTAssertTrue(playersInGameInfo.waitForExistence(timeout: 4))
        playersInGameInfo.tap()
        if !localPlayerSummary.waitForExistence(timeout: 2), playersInGameInfo.exists {
            playersInGameInfo.tap()
        }
        XCTAssertTrue(localPlayerSummary.waitForExistence(timeout: 4))
        assertFrame(
            of: gameInfoSurface,
            matches: gameInfoFrame,
            message: "Returning to Players must preserve the Game Information frame."
        )

        let closeGameInfo = messages.buttons["uls.gameInfo.close"].firstMatch
        XCTAssertTrue(closeGameInfo.waitForExistence(timeout: 4))
        closeGameInfo.tap()
        XCTAssertTrue(gameInfoSurface.waitForNonExistence(timeout: 4))

        XCTAssertTrue(
            waitForHittable(buildButton, timeout: 4),
            "Build must become tappable after Game Information closes."
        )
        buildButton.tap()
        let disableTeaching = messages.buttons["uls.tutorial.purchase.disable"].firstMatch
        if disableTeaching.waitForExistence(timeout: 1) { disableTeaching.tap() }
        let buildSurface = turnElement(identifier: "uls.physicalProps.actionSpread", labels: [])
        let roadButton = messages.staticTexts["Road"].firstMatch
        let settlementButton = messages.staticTexts["Settlement"].firstMatch
        let cityButton = messages.staticTexts["City"].firstMatch
        if !roadButton.waitForExistence(timeout: 1) {
            XCTAssertTrue(
                waitForHittable(buildButton, timeout: 4),
                "Build must remain tappable if Messages drops the first post-overlay tap."
            )
            buildButton.tap()
        }
        XCTAssertTrue(roadButton.waitForExistence(timeout: 4))
        XCTAssertFalse(messages.buttons["Buy Dev"].firstMatch.exists)
        XCTAssertTrue(buildButton.isSelected)
        assertElement(buildSurface, isContainedIn: fixedActionWellFrame, message: "Build must stay inside the reserved action well.")
        assertFrame(of: board, matches: fixedBoardFrame, message: "The board must stay fixed when Build opens.")
        XCTAssertEqual(String(describing: boardHost.value), fixedBoardHostValue)
        assertPersistentTurnGeometry(
            board: board, boardFrame: fixedBoardFrame,
            boardHost: boardHost, boardHostValue: fixedBoardHostValue,
            bankRack: bankRack, bankRackFrame: fixedBankRackFrame,
            publicRail: publicRail, publicRailFrame: fixedPublicRailFrame,
            status: status, statusFrame: fixedStatusFrame,
            turnObjects: turnObjects, turnObjectFrames: fixedTurnObjectFrames,
            turnRailFrame: fixedTurnRailFrame, route: "Build choices"
        )
        attachScreenshot(named: "Unlucky Sevens - turn gameplay build choices")

        roadButton.tap()
        let placeRoadPrompt = exactLabelElement("Place a Road")
        XCTAssertTrue(placeRoadPrompt.waitForExistence(timeout: 4))
        XCTAssertFalse(
            exactLabelElement("Tap road").exists,
            "Physical Props must keep build guidance in the fixed header instead of covering the board."
        )
        XCTAssertTrue(buildSurface.waitForNonExistence(timeout: 4))
        XCTAssertTrue(buildButton.isSelected)
        assertFrame(of: board, matches: fixedBoardFrame, message: "The board must stay fixed for Road targets.")
        XCTAssertEqual(boardMountIdentity(of: boardHost), fixedBoardMount)
        assertPersistentTurnGeometry(
            board: board, boardFrame: fixedBoardFrame,
            boardHost: boardHost, boardHostValue: fixedBoardHostValue,
            bankRack: bankRack, bankRackFrame: fixedBankRackFrame,
            publicRail: publicRail, publicRailFrame: fixedPublicRailFrame,
            status: status, statusFrame: fixedStatusFrame,
            turnObjects: turnObjects, turnObjectFrames: fixedTurnObjectFrames,
            turnRailFrame: fixedTurnRailFrame, route: "Road targets"
        )
        attachScreenshot(named: "Unlucky Sevens - turn gameplay road targets")
        buildButton.tap()
        XCTAssertTrue(placeRoadPrompt.waitForNonExistence(timeout: 4))

        buildButton.tap()
        for _ in 0..<2 where !settlementButton.exists {
            buildSurface.swipeLeft()
        }
        XCTAssertTrue(settlementButton.waitForExistence(timeout: 4))
        settlementButton.tap()
        let placeSettlementPrompt = exactLabelElement("Place a Settlement")
        XCTAssertTrue(placeSettlementPrompt.waitForExistence(timeout: 4))
        XCTAssertFalse(
            exactLabelElement("Tap node").exists,
            "Physical Props must keep build guidance in the fixed header instead of covering the board."
        )
        assertPersistentTurnGeometry(
            board: board, boardFrame: fixedBoardFrame,
            boardHost: boardHost, boardHostValue: fixedBoardHostValue,
            bankRack: bankRack, bankRackFrame: fixedBankRackFrame,
            publicRail: publicRail, publicRailFrame: fixedPublicRailFrame,
            status: status, statusFrame: fixedStatusFrame,
            turnObjects: turnObjects, turnObjectFrames: fixedTurnObjectFrames,
            turnRailFrame: fixedTurnRailFrame, route: "Settlement targets"
        )
        attachScreenshot(named: "Unlucky Sevens - turn gameplay settlement targets")
        buildButton.tap()
        XCTAssertTrue(placeSettlementPrompt.waitForNonExistence(timeout: 4))

        buildButton.tap()
        for _ in 0..<3 where !cityButton.exists {
            buildSurface.swipeLeft()
        }
        if cityButton.waitForExistence(timeout: 4) {
            cityButton.tap()
            let upgradeCityPrompt = exactLabelElement("Upgrade to a City")
            XCTAssertTrue(upgradeCityPrompt.waitForExistence(timeout: 4))
            XCTAssertFalse(
                exactLabelElement("Tap city").exists,
                "Physical Props must keep build guidance in the fixed header instead of covering the board."
            )
            assertPersistentTurnGeometry(
                board: board, boardFrame: fixedBoardFrame,
                boardHost: boardHost, boardHostValue: fixedBoardHostValue,
                bankRack: bankRack, bankRackFrame: fixedBankRackFrame,
                publicRail: publicRail, publicRailFrame: fixedPublicRailFrame,
                status: status, statusFrame: fixedStatusFrame,
                turnObjects: turnObjects, turnObjectFrames: fixedTurnObjectFrames,
                turnRailFrame: fixedTurnRailFrame, route: "City targets"
            )
            attachScreenshot(named: "Unlucky Sevens - turn gameplay city targets")
            buildButton.tap()
            XCTAssertTrue(upgradeCityPrompt.waitForNonExistence(timeout: 4))
        } else {
            buildButton.tap()
        }

        XCTAssertTrue(tradeButton.waitForExistence(timeout: 4))
        tradeButton.tap()
        let tradeSurface = turnElement(identifier: "uls.turn.tradeSurface", labels: [])
        let playerTrade = exactLabelElement("Player Trade")
        XCTAssertTrue(playerTrade.waitForExistence(timeout: 4))
        XCTAssertTrue(tradeSurface.waitForExistence(timeout: 4))
        XCTAssertTrue(exactLabelElement("Bank or Port").exists)
        XCTAssertTrue(tradeButton.isSelected)
        assertElement(tradeSurface, isContainedIn: fixedActionWellFrame, message: "Trade chooser must stay inside the reserved action well.")
        assertElement(playerTrade, isContainedIn: fixedActionWellFrame, message: "Trade chooser must stay inside the reserved action well.")
        assertPersistentTurnGeometry(
            board: board, boardFrame: fixedBoardFrame,
            boardHost: boardHost, boardHostValue: fixedBoardHostValue,
            bankRack: bankRack, bankRackFrame: fixedBankRackFrame,
            publicRail: publicRail, publicRailFrame: fixedPublicRailFrame,
            status: status, statusFrame: fixedStatusFrame,
            turnObjects: turnObjects, turnObjectFrames: fixedTurnObjectFrames,
            turnRailFrame: fixedTurnRailFrame, route: "Trade chooser"
        )
        attachScreenshot(named: "Unlucky Sevens - turn gameplay trade routes")
        playerTrade.tap()
        let tradeComposerSignal = exactLabelElement("Give")
        let tradeComposer = turnElement(
            identifier: "uls.physicalTrade.composerPanel",
            labels: ["Player Trade"]
        )
        XCTAssertTrue(tradeComposerSignal.waitForExistence(timeout: 4))
        XCTAssertTrue(tradeComposer.waitForExistence(timeout: 4))
        assertElement(
            tradeComposer,
            isContainedIn: safeFrame,
            message: "The expanded Trade composer must remain fully on screen."
        )
        XCTAssertLessThan(
            tradeComposerSignal.frame.minY,
            fixedActionWellFrame.minY,
            "The card-native Trade composer intentionally expands above the shallow action well."
        )
        assertFrame(of: board, matches: fixedBoardFrame, message: "The board must stay fixed for the trade composer.")
        XCTAssertEqual(String(describing: boardHost.value), fixedBoardHostValue)
        assertPersistentTurnGeometry(
            board: board, boardFrame: fixedBoardFrame,
            boardHost: boardHost, boardHostValue: fixedBoardHostValue,
            bankRack: bankRack, bankRackFrame: fixedBankRackFrame,
            publicRail: publicRail, publicRailFrame: fixedPublicRailFrame,
            status: status, statusFrame: fixedStatusFrame,
            turnObjects: turnObjects, turnObjectFrames: fixedTurnObjectFrames,
            turnRailFrame: fixedTurnRailFrame, route: "Trade composer"
        )
        attachScreenshot(named: "Unlucky Sevens - turn gameplay trade composer")
        let cancelTradeDraft = messages.buttons["uls.physicalTrade.close"].firstMatch
        XCTAssertTrue(
            waitForHittable(cancelTradeDraft, timeout: 4),
            "Trade composer Close must remain pinned and reachable in the expanded overlay."
        )
        cancelTradeDraft.tap()
        XCTAssertTrue(tradeComposerSignal.waitForNonExistence(timeout: 4))
        XCTAssertFalse(tradeButton.isSelected)

        handButton.tap()
        let ownedDevCards = turnElement(
            identifier: "uls.physicalProps.ownedDevCards",
            labels: ["Owned Dev Cards"]
        )
        XCTAssertTrue(ownedDevCards.waitForExistence(timeout: 4))
        let ownedDevInventory = String(describing: ownedDevCards.value)
        for expectedKind in ["Knight", "Monopoly", "Year of Plenty", "Road Building", "Victory Point"] {
            XCTAssertTrue(
                ownedDevInventory.contains(expectedKind),
                "Hand must expose every owned Dev Card kind, including \(expectedKind)."
            )
        }
        XCTAssertTrue(ownedDevInventory.contains("1 new"))
        XCTAssertTrue(ownedDevInventory.contains("playable"))
        ownedDevCards.tap()
        let devSurface = turnElement(identifier: "uls.physicalProps.actionSpread", labels: [])
        let monopolyCard = exactLabelElement("Monopoly")
        XCTAssertTrue(monopolyCard.waitForExistence(timeout: 4))
        XCTAssertTrue(messages.staticTexts["Knight"].firstMatch.exists)
        XCTAssertTrue(messages.staticTexts["Year of"].firstMatch.exists)
        XCTAssertTrue(messages.staticTexts["Plenty"].firstMatch.exists)
        XCTAssertTrue(messages.staticTexts["Road"].firstMatch.exists)
        XCTAssertTrue(messages.staticTexts["Builder"].firstMatch.exists)
        let victoryPointLabel = exactLabelElement("Victory")
        XCTAssertTrue(victoryPointLabel.waitForExistence(timeout: 4))
        XCTAssertTrue(exactLabelElement("Point").exists)
        XCTAssertTrue(exactLabelElement("Knight").exists)
        assertElement(devSurface, isContainedIn: fixedActionWellFrame, message: "Dev selection must stay inside the reserved action well.")
        assertPersistentTurnGeometry(
            board: board, boardFrame: fixedBoardFrame,
            boardHost: boardHost, boardHostValue: fixedBoardHostValue,
            bankRack: bankRack, bankRackFrame: fixedBankRackFrame,
            publicRail: publicRail, publicRailFrame: fixedPublicRailFrame,
            status: status, statusFrame: fixedStatusFrame,
            turnObjects: turnObjects, turnObjectFrames: fixedTurnObjectFrames,
            turnRailFrame: fixedTurnRailFrame, route: "Dev choices"
        )
        attachScreenshot(named: "Unlucky Sevens - turn gameplay dev choices")

        monopolyCard.tap()
        let devResourceSpread = turnElement(
            identifier: "uls.physicalProps.devResourceSpread",
            labels: ["Development card resource choices"]
        )
        let monopolyWoodChoice = messages.buttons
            .matching(NSPredicate(format: "label BEGINSWITH %@", "Wood, 19 left in bank"))
            .firstMatch
        XCTAssertTrue(
            monopolyWoodChoice.waitForExistence(timeout: 4),
            "Expected Monopoly resource selection inside the reserved well."
        )
        XCTAssertTrue(devResourceSpread.waitForExistence(timeout: 4))
        assertElement(devResourceSpread, isContainedIn: fixedActionWellFrame, message: "Dev resource selection must stay inside the action well.")
        assertFrame(of: board, matches: fixedBoardFrame, message: "The board must stay fixed for Dev resource selection.")
        XCTAssertEqual(String(describing: boardHost.value), fixedBoardHostValue)
        assertPersistentTurnGeometry(
            board: board, boardFrame: fixedBoardFrame,
            boardHost: boardHost, boardHostValue: fixedBoardHostValue,
            bankRack: bankRack, bankRackFrame: fixedBankRackFrame,
            publicRail: publicRail, publicRailFrame: fixedPublicRailFrame,
            status: status, statusFrame: fixedStatusFrame,
            turnObjects: turnObjects, turnObjectFrames: fixedTurnObjectFrames,
            turnRailFrame: fixedTurnRailFrame, route: "Dev resource selection"
        )
        attachScreenshot(named: "Unlucky Sevens - turn gameplay dev resource selection")

        handButton.tap()
        XCTAssertTrue(ownedDevCards.waitForExistence(timeout: 4))
        ownedDevCards.tap()
        let knightCard = exactLabelElement("Knight")
        XCTAssertTrue(knightCard.waitForExistence(timeout: 4))
        knightCard.tap()
        XCTAssertTrue(exactLabelElement("Move the Robber").waitForExistence(timeout: 4))
        XCTAssertFalse(
            exactLabelElement("Tap tile").exists,
            "Physical Props must keep robber guidance in the fixed header instead of covering the board."
        )
        assertFrame(of: board, matches: fixedBoardFrame, message: "The board must stay fixed for Dev board selection.")
        XCTAssertEqual(boardMountIdentity(of: boardHost), fixedBoardMount)
        assertPersistentTurnGeometry(
            board: board, boardFrame: fixedBoardFrame,
            boardHost: boardHost, boardHostValue: fixedBoardHostValue,
            bankRack: bankRack, bankRackFrame: fixedBankRackFrame,
            publicRail: publicRail, publicRailFrame: fixedPublicRailFrame,
            status: status, statusFrame: fixedStatusFrame,
            turnObjects: turnObjects, turnObjectFrames: fixedTurnObjectFrames,
            turnRailFrame: fixedTurnRailFrame, route: "Dev board selection"
        )
        attachScreenshot(named: "Unlucky Sevens - turn gameplay dev board selection")
        handButton.tap()

        endButton.tap()
        XCTAssertTrue(endConfirmation.waitForExistence(timeout: 4))
        assertElement(endConfirmation, isContainedIn: fixedActionWellFrame, message: "End confirmation must stay inside the action well.")
        let keepPlayingButton = messages.buttons["Keep Playing"].firstMatch
        let confirmEndButton = messages.buttons["End Turn"].firstMatch
        XCTAssertGreaterThanOrEqual(keepPlayingButton.frame.height, 44)
        XCTAssertGreaterThanOrEqual(confirmEndButton.frame.height, 44)
        attachScreenshot(named: "Unlucky Sevens - turn gameplay end confirmation")

        gameInfo.tap()
        XCTAssertTrue(gameInfoSurface.waitForExistence(timeout: 4))
        XCTAssertGreaterThanOrEqual(
            gameInfoSurface.frame.height,
            fixedActionWellFrame.height,
            "Centered Game Information must remain tall enough for complete player rows."
        )
        XCTAssertEqual(
            gameInfoSurface.frame.midX,
            fixedBoardFrame.midX,
            accuracy: 2,
            "Cross-object replacement must preserve the host-local centered Game Information frame."
        )
        XCTAssertGreaterThan(
            gameInfoSurface.frame.minY,
            fixedStatusFrame.maxY,
            "Cross-object replacement must keep Game Information below the fixed status."
        )
        XCTAssertLessThan(
            gameInfoSurface.frame.maxY,
            fixedTurnRailFrame.minY,
            "Cross-object replacement must keep Game Information above the turn-object rail."
        )
        assertElement(
            messages.staticTexts["Kunal · You"].firstMatch,
            isContainedIn: gameInfoSurface.frame,
            message: "Cross-object replacement must retain a complete player summary."
        )
        assertFrame(of: board, matches: fixedBoardFrame, message: "The board must remain fixed after every action-well route.")
        XCTAssertEqual(String(describing: occludedBoardHost.value), occludedBoardHostValue)

        closeGameInfo.tap()
        XCTAssertTrue(gameInfoSurface.waitForNonExistence(timeout: 4))
        let devDeck = turnElement(
            identifier: "uls.tabletop.devDeck",
            labels: ["Buy development card, 12 cards remaining"]
        )
        XCTAssertTrue(devDeck.waitForExistence(timeout: 4))
        devDeck.doubleTap()
        let timingDismiss = messages.buttons["uls.tutorial.devTiming.dismiss"].firstMatch
        if timingDismiss.waitForExistence(timeout: 1) { timingDismiss.tap() }
        XCTAssertTrue(
            handSurface.waitForExistence(timeout: 4),
            "Expected the public draw pile to own Buy Dev and return to Hand after purchase."
        )
        assertElement(handSurface, isContainedIn: fixedActionWellFrame, message: "A draw-pile purchase must return inside the fixed Hand well.")
        assertFrame(of: board, matches: fixedBoardFrame, message: "Buying from the public draw pile must not move the board.")
        XCTAssertEqual(String(describing: boardHost.value), fixedBoardHostValue)
        assertPersistentTurnGeometry(
            board: board, boardFrame: fixedBoardFrame,
            boardHost: boardHost, boardHostValue: fixedBoardHostValue,
            bankRack: bankRack, bankRackFrame: fixedBankRackFrame,
            publicRail: publicRail, publicRailFrame: fixedPublicRailFrame,
            status: status, statusFrame: fixedStatusFrame,
            turnObjects: turnObjects, turnObjectFrames: fixedTurnObjectFrames,
            turnRailFrame: fixedTurnRailFrame, route: "Buy Dev"
        )
        let updatedConcealedBankValue = String(describing: bankRack.value)
        bankRack.tap()
        XCTAssertTrue(waitForValueChange(of: bankRack, from: updatedConcealedBankValue, timeout: 4))
        XCTAssertNil(String(describing: bankRack.value).rangeOfCharacter(from: .decimalDigits))
        XCTAssertTrue(handSurface.exists, "Updated Bank levels must not replace Hand.")
        assertPersistentTurnGeometry(
            board: board, boardFrame: fixedBoardFrame,
            boardHost: boardHost, boardHostValue: fixedBoardHostValue,
            bankRack: bankRack, bankRackFrame: fixedBankRackFrame,
            publicRail: publicRail, publicRailFrame: fixedPublicRailFrame,
            status: status, statusFrame: fixedStatusFrame,
            turnObjects: turnObjects, turnObjectFrames: fixedTurnObjectFrames,
            turnRailFrame: fixedTurnRailFrame, route: "Updated Bank"
        )
        attachScreenshot(named: "Unlucky Sevens - public draw pile purchase")
    }

    func testCurrentGameLifecycleActionsAreDiscoverableForHostDuringSetup() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Setup placement")

        let lifecycleMenu = openCurrentGameLifecycleMenu()
        lifecycleMenu.tap()
        XCTAssertTrue(messages.buttons["uls.games.proposeDraw"].firstMatch.waitForExistence(timeout: 4))
        XCTAssertTrue(messages.buttons["uls.games.resign"].firstMatch.exists)
        XCTAssertTrue(messages.buttons["uls.games.endGame"].firstMatch.exists)
        attachScreenshot(named: "Game Information - Setup Host Lifecycle Actions")
    }

    func testCurrentGameLifecycleActionsAreDiscoverableForNonHostDuringTurn() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Turn after roll")
        loadDirectGameplayActionFixture(
            identifier: "uls.uxLab.cleanShot.lifecycleGuestExpanded.direct",
            label: "Clean expanded guest turn"
        )
        prepareExpandedScreenshot(expansionAlreadyRequested: true)
        assertLaunchFixtureLoaded(title: "Turn after roll")
        let before = gameplayActionEvidenceValue()
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let boardHost = turnElement(identifier: "uls.tabletop.boardHost", labels: ["Live game board host"])
        let boardFrame = board.frame
        let mount = boardMountIdentity(of: boardHost)

        openCurrentGameLifecycleMenu().tap()
        XCTAssertTrue(messages.buttons["uls.games.proposeDraw"].firstMatch.waitForExistence(timeout: 4))
        let resign = messages.buttons["uls.games.resign"].firstMatch
        XCTAssertTrue(resign.exists)
        XCTAssertFalse(messages.buttons["uls.games.endGame"].firstMatch.exists)
        resign.tap()

        let confirmation = messages.descendants(matching: .any)["uls.turn.gameInfo"].firstMatch
        let confirm = messages.buttons["uls.games.confirmResign"].firstMatch
        XCTAssertTrue(confirm.waitForExistence(timeout: 4))
        XCTAssertTrue(messages.staticTexts["Resign?"].firstMatch.exists)
        let keepPlaying = messages.buttons["uls.games.keepPlaying"].firstMatch
        assertMinimumTarget(confirm, message: "Resign confirmation must retain a 44-point target.")
        assertMinimumTarget(keepPlaying, message: "Keep Playing must retain a 44-point target.")
        XCTAssertTrue(confirm.isHittable)
        XCTAssertTrue(keepPlaying.isHittable)
        assertElement(confirmation, isContainedIn: messages.frame, message: "Resign content must fit the host.")
        XCTAssertEqual(canonicalRecoveryFingerprint(from: gameplayActionEvidenceValue()), canonicalRecoveryFingerprint(from: before))
        // The board host intentionally uses its .occluded DEBUG identifier while this
        // surface is open. Compare the normal host's geometry/mount after closing it.
        attachScreenshot(named: "Game Information - Production Resign Confirmation")

        keepPlaying.tap()
        XCTAssertTrue(confirm.waitForNonExistence(timeout: 4))
        XCTAssertTrue(resign.waitForExistence(timeout: 4))
        XCTAssertEqual(canonicalRecoveryFingerprint(from: gameplayActionEvidenceValue()), canonicalRecoveryFingerprint(from: before))
        messages.buttons["uls.games.close"].firstMatch.tap()
        XCTAssertTrue(messages.descendants(matching: .any)["uls.turn.gameInfo"].firstMatch.waitForNonExistence(timeout: 4))
        assertFrame(of: board, matches: boardFrame, message: "Cancel and Close must preserve board geometry.")
        XCTAssertEqual(boardMountIdentity(of: boardHost), mount)
        XCTAssertEqual(canonicalRecoveryFingerprint(from: gameplayActionEvidenceValue()), canonicalRecoveryFingerprint(from: before))

        openCurrentGameLifecycleMenu().tap()
        resign.tap()
        XCTAssertTrue(confirm.waitForExistence(timeout: 4))
        confirm.tap()
        let after = waitForGameplayActionEvidence(containing: "status=Published resignation", timeout: 8)
        XCTAssertEqual(Int(evidenceField("rev", in: after) ?? ""), (Int(evidenceField("rev", in: before) ?? "") ?? 0) + 1)
        XCTAssertEqual(evidenceField("game", in: after), evidenceField("game", in: before))
        XCTAssertEqual(evidenceField("phase", in: after), "turn")
        XCTAssertTrue(after.contains("rawError=-"), after)
        attachGameplayActionEvidence(name: "Production resignation after cancel", before: before, after: after)
    }

    func testCurrentGameLifecycleDrawVoteRemainsInCurrentGame() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Draw vote")
        loadDirectGameplayActionFixture(
            identifier: "uls.uxLab.cleanShot.lifecycleDrawExpanded.direct",
            label: "Clean expanded guest draw vote"
        )
        prepareExpandedScreenshot(expansionAlreadyRequested: true)
        assertLaunchFixtureLoaded(title: "Draw vote")
        let before = gameplayActionEvidenceValue()
        openCurrentGameLifecycleMenu().tap()
        XCTAssertTrue(messages.buttons["uls.games.agreeDraw"].firstMatch.waitForExistence(timeout: 4))
        let declineDraw = messages.buttons["uls.games.declineDraw"].firstMatch
        XCTAssertTrue(declineDraw.exists)
        XCTAssertFalse(messages.buttons["uls.games.proposeDraw"].firstMatch.exists)
        assertMinimumTarget(declineDraw, message: "Declining a draw must remain a real 44-point control.")
        attachScreenshot(named: "Game Information - Production Draw Vote Actions")
        declineDraw.tap()
        let after = waitForGameplayActionEvidence(containing: "status=Published draw rejection", timeout: 8)
        XCTAssertEqual(Int(evidenceField("rev", in: after) ?? ""), (Int(evidenceField("rev", in: before) ?? "") ?? 0) + 1)
        XCTAssertEqual(evidenceField("game", in: after), evidenceField("game", in: before))
        XCTAssertNotEqual(evidenceField("phase", in: after), "gameOver")
        XCTAssertTrue(after.contains("rawError=-"), after)
        attachGameplayActionEvidence(name: "Production draw rejection", before: before, after: after)
    }

    func testCaptureGameExitChoices() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Turn after roll")
        prepareExpandedScreenshot()
        let close = messages.buttons["uls.purchase.close"].firstMatch
        if close.waitForExistence(timeout: 2) { close.tap() }
        let before = canonicalRecoveryFingerprint(from: gameplayActionEvidenceValue())
        openCurrentGameLifecycleMenu().tap()
        for (action, confirmation, name) in [
            ("uls.games.resign", "uls.games.confirmResign", "Leave Game - Resign Confirmation"),
            ("uls.games.endGame", "uls.games.endAnyway", "Leave Game - Host End Confirmation"),
            ("uls.games.proposeDraw", "uls.games.confirmProposeDraw", "Leave Game - Draw Proposal")
        ] {
            let entry = messages.buttons[action].firstMatch
            XCTAssertTrue(entry.waitForExistence(timeout: 4))
            entry.tap()
            XCTAssertTrue(messages.buttons[confirmation].firstMatch.waitForExistence(timeout: 4))
            attachScreenshot(named: name)
            messages.buttons["uls.games.keepPlaying"].firstMatch.tap()
            XCTAssertEqual(canonicalRecoveryFingerprint(from: gameplayActionEvidenceValue()), before)
        }
    }

    func testCurrentGameHostEndRemainsInCurrentGame() throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: "Turn after roll")
        prepareExpandedScreenshot()
        let before = gameplayActionEvidenceValue()
        openCurrentGameLifecycleMenu().tap()
        let endGame = messages.buttons["uls.games.endGame"].firstMatch
        XCTAssertTrue(endGame.waitForExistence(timeout: 4))
        endGame.tap()

        let confirmation = messages.descendants(matching: .any)["uls.turn.gameInfo"].firstMatch
        let hostEndConfirmation = messages.buttons["uls.games.endAnyway"].firstMatch
        XCTAssertTrue(hostEndConfirmation.waitForExistence(timeout: 4))
        XCTAssertTrue(messages.staticTexts["End this game?"].firstMatch.exists)
        XCTAssertTrue(messages.buttons["uls.games.proposeDraw"].firstMatch.exists)
        messages.buttons["uls.games.keepPlaying"].firstMatch.tap()
        XCTAssertTrue(hostEndConfirmation.waitForNonExistence(timeout: 4))
        XCTAssertEqual(canonicalRecoveryFingerprint(from: gameplayActionEvidenceValue()), canonicalRecoveryFingerprint(from: before))

        messages.buttons["uls.games.proposeDraw"].firstMatch.tap()
        let propose = messages.buttons["uls.games.confirmProposeDraw"].firstMatch
        XCTAssertTrue(propose.waitForExistence(timeout: 4))
        XCTAssertTrue(messages.staticTexts["Propose a draw?"].firstMatch.exists)
        XCTAssertEqual(canonicalRecoveryFingerprint(from: gameplayActionEvidenceValue()), canonicalRecoveryFingerprint(from: before))
        assertMinimumTarget(propose, message: "Draw confirmation must retain a 44-point target.")
        assertElement(confirmation, isContainedIn: messages.frame, message: "Draw confirmation must fit the host.")
        attachScreenshot(named: "Game Information - Production Draw Proposal Confirmation")
        propose.tap()
        let proposed = waitForGameplayActionEvidence(containing: "status=Published draw proposal", timeout: 8)
        XCTAssertEqual(Int(evidenceField("rev", in: proposed) ?? ""), (Int(evidenceField("rev", in: before) ?? "") ?? 0) + 1)
        XCTAssertEqual(evidenceField("game", in: proposed), evidenceField("game", in: before))
        XCTAssertTrue(proposed.contains("rawError=-"), proposed)
        attachGameplayActionEvidence(name: "Production confirmed draw proposal", before: before, after: proposed)

        // Publication may dismiss the current surface; open the current game again if needed.
        if !endGame.exists {
            let actionsButton = messages.buttons["uls.gameInfo.lifecycleActions"].firstMatch
            if actionsButton.exists {
                actionsButton.tap()
            } else {
                openCurrentGameLifecycleMenu().tap()
            }
        }
        XCTAssertTrue(endGame.waitForExistence(timeout: 4))
        endGame.tap()
        let endAnyway = messages.buttons["uls.games.endAnyway"].firstMatch
        XCTAssertTrue(endAnyway.waitForExistence(timeout: 4))
        endAnyway.tap()
        let ended = waitForGameplayActionEvidence(containing: "status=Published host end", timeout: 8)
        XCTAssertEqual(Int(evidenceField("rev", in: ended) ?? ""), (Int(evidenceField("rev", in: proposed) ?? "") ?? 0) + 1)
        XCTAssertEqual(evidenceField("phase", in: ended), "gameOver")
        XCTAssertEqual(evidenceField("winner", in: ended), "-")
        XCTAssertTrue(ended.contains("rawError=-"), ended)
        attachGameplayActionEvidence(name: "Production confirmed host end", before: proposed, after: ended)
    }

    func testCaptureSevenStealAnimationPreview() throws {
        try captureStealAnimationPreview(title: "Seven steal preview", capturesFan: true)
    }

    func testCaptureKnightStealAnimationPreview() throws {
        try captureStealAnimationPreview(title: "Knight steal preview", capturesFan: false)
    }

    private func captureStealAnimationPreview(title: String, capturesFan: Bool) throws {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: title)
        prepareExpandedScreenshot()
        let before = canonicalRecoveryFingerprint(from: gameplayActionEvidenceValue())
        let overlay = turnElement(identifier: "uls.steal", labels: [])
        let card = messages.buttons["uls.steal.card.0"].firstMatch
        XCTAssertTrue(card.waitForExistence(timeout: 5))
        if capturesFan { attachScreenshot(named: "Steal - Face Down Fan") }
        card.tap()
        let reveal = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", "revealed"), object: overlay)
        XCTAssertEqual(XCTWaiter.wait(for: [reveal], timeout: 5), .completed)
        XCTAssertFalse(card.isEnabled)
        attachScreenshot(named: title + " - Resource Reveal")
        XCTAssertTrue(overlay.waitForNonExistence(timeout: 8))
        XCTAssertEqual(canonicalRecoveryFingerprint(from: gameplayActionEvidenceValue()), before)
    }

    func testCaptureOpponentVictoryResult() throws {
        captureTerminalReview(title: "Game over", name: "Results - Opponent Victory")
    }

    func testCaptureAgreedDrawResult() throws {
        captureTerminalReview(title: "Agreed draw", name: "Results - Agreed Draw")
    }

    func testCaptureHostEndedResult() throws {
        captureTerminalReview(title: "Host ended", name: "Results - Host Ended")
    }

    private func captureTerminalReview(title: String, name: String) {
        openUnluckySevensExtension()
        assertLaunchFixtureLoaded(title: title)
        prepareExpandedScreenshot()
        let before = canonicalRecoveryFingerprint(from: gameplayActionEvidenceValue())
        let rail = turnElement(identifier: "uls.endScreen", labels: [])
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let newGame = messages.buttons["uls.endScreen.newGame"].firstMatch
        XCTAssertTrue(rail.waitForExistence(timeout: 8))
        XCTAssertTrue(board.exists)
        XCTAssertTrue(newGame.exists)
        assertMinimumTarget(newGame, message: "New game retains its 44pt target.")
        XCTAssertGreaterThanOrEqual(rail.frame.minY - board.frame.maxY, 6)
        let localID = title == "Game over" ? "alice" : "host"
        if localID == "alice" {
            let history = turnElement(identifier: "uls.endScreen.playedDevelopmentCards", labels: [])
            XCTAssertEqual(history.label, "Development cards you played or revealed. Knight: 1 played")
        }
        let seat = turnElement(identifier: "uls.preview.cornerSeat.\(localID)", labels: [])
        let ledger = turnElement(identifier: "uls.endScreen.player.\(localID)", labels: [])
        let score = (seat.value as? String)?.components(separatedBy: " VP").first ?? "missing"
        XCTAssertTrue(ledger.label.contains("\(score) victory points"), "Local final score must match the table tab.")
        attachScreenshot(named: name)
        XCTAssertEqual(canonicalRecoveryFingerprint(from: gameplayActionEvidenceValue()), before)
    }

    func testOpenMessagesExtensionAndCaptureEndScreenCandidate() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadEndScreenSlice()

        let endScreen = turnElement(identifier: "uls.endScreen", labels: [])
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        XCTAssertTrue(
            endScreen.waitForExistence(timeout: 8),
            "Expected the Physical Props end-screen candidate to render."
        )
        XCTAssertTrue(
            board.waitForExistence(timeout: 4),
            "Expected the final live board to remain visible."
        )
        XCTAssertFalse(
            messages.buttons["Games"].firstMatch.exists,
            "Games management belongs on the lobby, not over the final board."
        )
        let outcomeHeader = turnElement(
            identifier: "uls.endScreen.title",
            labels: []
        )
        XCTAssertTrue(outcomeHeader.waitForExistence(timeout: 4))
        XCTAssertTrue(
            outcomeHeader.label.contains("Victory!")
                && outcomeHeader.label.contains("10 points"),
            "The terminal header should lead with the local result."
        )
        XCTAssertTrue(
            turnElement(
                identifier: "uls.endScreen.playedDevelopmentCards",
                labels: []
            ).waitForExistence(timeout: 4),
            "Expected the local player's played development cards to remain visible."
        )
        XCTAssertTrue(
            messages.staticTexts["Final scores"].firstMatch.exists,
            "Expected the result aid to use a printed final-score ledger."
        )
        XCTAssertTrue(
            outcomeHeader.label.contains("Your city secured the victory."),
            "Expected the end screen to explain the decisive winning event."
        )
        for playerID in ["host", "alice", "ben"] {
            XCTAssertTrue(
                turnElement(
                    identifier: "uls.endScreen.player.\(playerID)",
                    labels: []
                ).waitForExistence(timeout: 4),
                "Expected every final player score to render."
            )
        }
        XCTAssertLessThan(
            endScreen.frame.minY,
            endScreen.frame.maxY,
            "Expected the result rail to have visible height."
        )
        XCTAssertGreaterThan(
            endScreen.frame.minY,
            board.frame.midY,
            "Expected the result rail to stay in the lower table zone."
        )
        XCTAssertGreaterThanOrEqual(
            endScreen.frame.minY - board.frame.maxY,
            6,
            "Expected a visible gap between the final board and score rail."
        )
        attachScreenshot(named: "End Screen Candidate - Final Board and Scores")
    }

    func testDrawerRelaunchStartsFreshLobbyWithoutDiscardingSavedGames() throws {
        openUnluckySevensExtension()
        loadRecoveryGamesSlice()
        let savedBefore = evidenceField("savedGames", in: gameplayActionEvidenceValue()) ?? ""
        XCTAssertGreaterThanOrEqual(savedBefore.split(separator: ",").count, 2)

        messages.terminate()
        reopenUnluckySevensAfterMessagesTermination(automaticallyOpensCompactLaunch: false)

        let compactLaunch = messages.descendants(matching: .any)[
            "uls.compactLaunch"
        ].firstMatch
        XCTAssertTrue(
            compactLaunch.waitForExistence(timeout: 8),
            "Fresh app-drawer entry must present the compact robber entrance."
        )

        let skip = messages.buttons["uls.compactLaunch.skip"].firstMatch
        if skip.exists {
            skip.tap()
        }

        XCTAssertTrue(
            waitForCompactLaunchPhase("landed", timeout: 4),
            "Skip or the natural animation must leave the robber settled on Open Lobby."
        )
        attachScreenshot(named: "Drawer Relaunch - Compact Robber Entrance")

        let openLobby = messages.buttons["uls.compactLaunch.openLobby"].firstMatch
        XCTAssertTrue(openLobby.waitForExistence(timeout: 4))
        openLobby.tap()

        let inviteTitle = messages.buttons["uls.lobby.action.Send Invite"].firstMatch
        XCTAssertTrue(inviteTitle.exists, "Open Lobby must reveal the fresh invitation lobby.")
        let freshLobbyEvidence = gameplayActionEvidenceValue()
        XCTAssertTrue(
            freshLobbyEvidence.contains("game=-") && freshLobbyEvidence.contains("phase=-"),
            "A locally saved game must not become the active canonical context on drawer entry."
        )
        attachScreenshot(named: "Drawer Relaunch - Fresh Invitation Lobby")

        openGamesLibraryFromCurrentSurface()
        XCTAssertEqual(
            evidenceField("savedGames", in: freshLobbyEvidence), savedBefore,
            "Fresh drawer entry must preserve the same persisted game identities."
        )
        XCTAssertTrue(messages.descendants(matching: .any)["uls.playerRecord"].firstMatch.waitForExistence(timeout: 4))
        attachScreenshot(named: "Drawer Relaunch - Saved Games Preserved")
    }

    func testRecoveryGamesLibraryUsesDedicatedSurface() throws {
        openUnluckySevensExtension()
        openUXLabPanel()
        activateDirectCleanState(
            identifier: "uls.uxLab.recoveryGames.direct",
            label: "Recovery Games"
        )
        collapseUXLabPanelIfExpanded()

        openGamesLibraryFromCurrentSurface()
        let library = messages.descendants(matching: .any)["uls.playerRecord"].firstMatch
        XCTAssertTrue(library.waitForExistence(timeout: 4))
        let title = messages.staticTexts["Player Record"].firstMatch
        let back = messages.buttons["Back"].firstMatch
        XCTAssertTrue(title.exists)
        XCTAssertTrue(back.exists)
        XCTAssertEqual(title.frame.midX, messages.frame.midX, accuracy: 3)
        XCTAssertEqual(title.frame.midY, back.frame.midY, accuracy: 4)
        XCTAssertTrue(messages.descendants(matching: .any)["uls.playerRecord.stats"].firstMatch.exists)
        XCTAssertFalse(messages.buttons["Open"].firstMatch.exists)
        XCTAssertFalse(messages.buttons["Reconnect to Chat"].firstMatch.exists)
        XCTAssertFalse(messages.buttons["Resend Latest State"].firstMatch.exists)
        let heading = messages.staticTexts.matching(NSPredicate(format: "label == %@", "Overall Stats")).firstMatch
        XCTAssertTrue(heading.waitForExistence(timeout: 3))
        attachScreenshot(named: "Player Record - Overall Stats")

        let swipeStart = messages.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.76))
        let swipeEnd = messages.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.30))
        swipeStart.press(forDuration: 0.05, thenDragTo: swipeEnd)
        XCTAssertTrue(
            messages.descendants(matching: .any)["uls.playerRecord.honors"].firstMatch
                .waitForExistence(timeout: 3)
        )
        XCTAssertTrue(
            messages.descendants(matching: .any)["uls.playerRecord.recentGames"].firstMatch
                .waitForExistence(timeout: 3)
        )
        attachScreenshot(named: "Player Record - Honors and Group")
    }

    func testOpenMessagesExtensionAndCapturePendingActivePlayerTradeSlice() throws {
        openUnluckySevensExtension()
        activateUXLabQuickState(
            title: "Pending",
            identifier: "uls.uxLab.cleanShot.pendingTrade"
        )

        let tradeButton = turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"])
        XCTAssertTrue(tradeButton.waitForExistence(timeout: 8))
        XCTAssertEqual(
            tradeButton.value as? String,
            "Pending offer",
            "VoiceOver must announce the pending offer while preserving the stable Trade label."
        )
        tradeButton.tap()
        let replaceOffer = messages.buttons["Replace Offer"].firstMatch
        XCTAssertTrue(
            waitForHittable(replaceOffer, timeout: 4),
            "Pending Trade must keep Replace Offer pinned and reachable."
        )
        XCTAssertTrue(tradeButton.isSelected)
        attachScreenshot(named: "Physical Trade Correction - Pending Offer")
        replaceOffer.tap()
        XCTAssertTrue(
            turnElement(
                identifier: "uls.physicalTrade.composerPanel",
                labels: ["Player Trade"]
            )
            .waitForExistence(timeout: 4)
        )
    }

    func testCapturePendingTradeBannerPolish() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadNotPrimaryOfferSlice()
        hideUXLabChromeWithoutChangingFixture()

        let pendingBanner = turnElement(
            identifier: "uls.trade.pendingBanner",
            labels: ["Maya offers 2 sheep for 1 ore · 2 players"]
        )
        XCTAssertTrue(waitForHittable(pendingBanner, timeout: 6))
        attachScreenshot(named: "Physical Trade Correction - Pending Strip")

        pendingBanner.tap()
        XCTAssertTrue(
            waitForHittable(messages.buttons["Accept"].firstMatch, timeout: 4),
            "The integrated pending-trade strip must still open the incoming offer."
        )
    }

    func testSettleTurnBankForDirectStill() throws {
        openSettledTurnGameplaySlice()

        let bankRack = turnElement(identifier: "uls.tabletop.bankRack", labels: ["Bank"])
        XCTAssertTrue(bankRack.waitForExistence(timeout: 4))
        let concealedValue = String(describing: bankRack.value)
        bankRack.tap()
        XCTAssertTrue(waitForValueChange(of: bankRack, from: concealedValue, timeout: 4))
        XCTAssertNil(String(describing: bankRack.value).rangeOfCharacter(from: .decimalDigits))
        Thread.sleep(forTimeInterval: 1)
    }

    func testSettleTurnPendingTradeForDirectStill() throws {
        openUnluckySevensExtension()
        activateUXLabQuickState(
            title: "Pending",
            identifier: "uls.uxLab.cleanShot.pendingTrade"
        )

        let tradeButton = turnElement(identifier: "uls.turnObject.trade", labels: ["Trade"])
        XCTAssertTrue(tradeButton.waitForExistence(timeout: 8))
        XCTAssertEqual(tradeButton.value as? String, "Pending offer")
        tradeButton.tap()
        XCTAssertTrue(waitForHittable(messages.buttons["Replace Offer"].firstMatch, timeout: 4))
        Thread.sleep(forTimeInterval: 1)
    }

    func testSettleTurnBuildTargetForDirectStill() throws {
        openSettledTurnGameplaySlice()

        let buildButton = turnElement(identifier: "uls.turnObject.build", labels: ["Build"])
        XCTAssertTrue(buildButton.waitForExistence(timeout: 4))
        buildButton.tap()
        let roadButton = exactLabelElement("Road")
        XCTAssertTrue(roadButton.waitForExistence(timeout: 4))
        roadButton.tap()
        XCTAssertTrue(exactLabelElement("Place a Road").waitForExistence(timeout: 4))
        Thread.sleep(forTimeInterval: 1)
    }

    func testSettleTurnDevResourceForDirectStill() throws {
        openSettledTurnGameplaySlice()

        let ownedDevCards = turnElement(
            identifier: "uls.physicalProps.ownedDevCards",
            labels: ["Owned Dev Cards"]
        )
        XCTAssertTrue(ownedDevCards.waitForExistence(timeout: 4))
        ownedDevCards.tap()
        let monopolyCard = exactLabelElement("Monopoly")
        XCTAssertTrue(monopolyCard.waitForExistence(timeout: 4))
        monopolyCard.tap()
        XCTAssertTrue(
            messages.buttons
                .matching(NSPredicate(format: "label BEGINSWITH %@", "Wood, 19 left in bank"))
                .firstMatch
                .waitForExistence(timeout: 4)
        )
        Thread.sleep(forTimeInterval: 1)
    }

    func testSettleTurnEndConfirmationForDirectStill() throws {
        openSettledTurnGameplaySlice()

        let endButton = turnElement(identifier: "uls.turnObject.endTurn", labels: ["End", "End Turn"])
        XCTAssertTrue(endButton.waitForExistence(timeout: 4))
        endButton.tap()
        XCTAssertTrue(
            turnElement(identifier: "uls.turn.endConfirmation", labels: ["End turn confirmation"])
                .waitForExistence(timeout: 4)
        )
        Thread.sleep(forTimeInterval: 1)
    }

    func testOpenMessagesExtensionAndCaptureCollapsedHandTraySlice() throws {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadTurnGameplaySlice()

        XCTAssertTrue(
            turnElement(identifier: "uls.physicalProps.hand", labels: ["Hand"])
                .waitForExistence(timeout: 8),
            "Expected the turn gameplay fixture to render."
        )
        collapseUXLabPanelIfExpanded()
        let handButton = turnElement(identifier: "uls.physicalProps.hand", labels: ["Hand"])
        XCTAssertTrue(handButton.waitForExistence(timeout: 4))
        handButton.tap()

        XCTAssertTrue(
            messages.descendants(matching: .any)
                .matching(identifier: "uls.physicalProps.handContents")
                .firstMatch
                .waitForNonExistence(timeout: 4),
            "Expected the Hand object to close the action well."
        )
        XCTAssertFalse(
            messages.buttons["Close shelf"].firstMatch.exists,
            "The collapsed hand tray should not render the legacy hand shelf."
        )
        attachScreenshot(named: "Unlucky Sevens - empty turn action well")
    }

    func testOpenMessagesExtensionAndCapturePhysicalPropsRoundFour() throws {
        openUnluckySevensExtension()
        openUXLabPanel()
        loadTabletopComparison(
            identifier: "uls.uxLab.cleanShot.tabletopPhysicalProps",
            label: "Physical props comparison"
        )

        let handButton = turnElement(identifier: "uls.physicalProps.hand", labels: ["Hand"])
        let buildButton = turnElement(identifier: "uls.turnObject.build", labels: ["Build"])
        let actionSpread = turnElement(identifier: "uls.physicalProps.actionSpread", labels: [])
        let bankRack = turnElement(identifier: "uls.tabletop.bankRack", labels: ["Bank"])
        let developmentDeck = turnElement(
            identifier: "uls.tabletop.devDeck",
            labels: ["Dev Cards"]
        )
        let ownedDevCards = turnElement(
            identifier: "uls.physicalProps.ownedDevCards",
            labels: ["Owned Dev Cards"]
        )
        let board = turnElement(identifier: "uls.tabletop.board", labels: [])
        let boardHost = turnElement(identifier: "uls.tabletop.boardHost", labels: ["Live game board host"])
        let publicRail = turnElement(identifier: "uls.turn.publicRail", labels: [])
        let actionWell = turnElement(identifier: "uls.turn.actionWell", labels: ["Reserved turn action well"])

        XCTAssertTrue(handButton.waitForExistence(timeout: 8))
        XCTAssertTrue(buildButton.waitForExistence(timeout: 4))
        XCTAssertTrue(actionSpread.waitForExistence(timeout: 4))
        XCTAssertTrue(bankRack.waitForExistence(timeout: 4))
        XCTAssertTrue(developmentDeck.waitForExistence(timeout: 4))
        XCTAssertTrue(ownedDevCards.waitForExistence(timeout: 4))
        XCTAssertTrue(board.waitForExistence(timeout: 4))
        XCTAssertTrue(boardHost.waitForExistence(timeout: 4))
        XCTAssertTrue(publicRail.waitForExistence(timeout: 4))
        XCTAssertTrue(actionWell.waitForExistence(timeout: 4))
        XCTAssertGreaterThanOrEqual(handButton.frame.width, 44)
        XCTAssertGreaterThanOrEqual(handButton.frame.height, 44)
        XCTAssertGreaterThanOrEqual(buildButton.frame.width, 44)
        XCTAssertGreaterThanOrEqual(buildButton.frame.height, 44)

        let fixedBoardFrame = board.frame
        let fixedBoardHostValue = String(describing: boardHost.value)
        let fixedPublicRailFrame = publicRail.frame
        let fixedActionWellFrame = actionWell.frame
        let fixedHandFrame = handButton.frame
        let fixedBuildFrame = buildButton.frame
        assertElement(
            actionSpread,
            isContainedIn: fixedActionWellFrame,
            message: "The physical Hand spread must remain on the reserved felt."
        )
        XCTAssertFalse(
            turnElement(identifier: "uls.turnObject.devCards", labels: ["Dev"]).exists,
            "Owned Dev Cards must be nested inside Hand rather than occupying a rail anchor."
        )
        attachScreenshot(named: "Physical Props Round 4 - Default Hand")

        ownedDevCards.tap()
        let devChooser = turnElement(
            identifier: "uls.physicalProps.devChooser",
            labels: ["Playable Dev Cards"]
        )
        if !devChooser.waitForExistence(timeout: 2), ownedDevCards.exists {
            ownedDevCards.tap()
        }
        XCTAssertTrue(devChooser.waitForExistence(timeout: 4))
        assertFrame(of: board, matches: fixedBoardFrame, message: "Dev chooser must not resize the board.")
        assertFrame(of: publicRail, matches: fixedPublicRailFrame, message: "Dev chooser must not move the public rail.")
        XCTAssertEqual(String(describing: boardHost.value), fixedBoardHostValue)
        attachScreenshot(named: "Physical Props Round 4 - Dev Chooser")

        handButton.tap()
        XCTAssertTrue(ownedDevCards.waitForExistence(timeout: 4))

        buildButton.tap()
        XCTAssertTrue(buildButton.isSelected)
        assertElement(
            actionSpread,
            isContainedIn: fixedActionWellFrame,
            message: "The build props must remain on the reserved felt."
        )
        assertFrame(of: board, matches: fixedBoardFrame, message: "Build must not resize the board.")
        assertFrame(of: publicRail, matches: fixedPublicRailFrame, message: "Build must not move the public rail.")
        assertFrame(of: handButton, matches: fixedHandFrame, message: "Build must not rearrange Hand.")
        assertFrame(of: buildButton, matches: fixedBuildFrame, message: "Build must stay at its anchor.")
        XCTAssertEqual(String(describing: boardHost.value), fixedBoardHostValue)
        attachScreenshot(named: "Physical Props Round 4 - Build Spread")

        buildButton.tap()
        handButton.tap()
        XCTAssertTrue(actionSpread.waitForExistence(timeout: 4))
        let concealedBankValue = String(describing: bankRack.value)
        let concealedDevValue = String(describing: developmentDeck.value)
        bankRack.tap()
        XCTAssertTrue(
            waitForValueChange(of: bankRack, from: concealedBankValue, timeout: 4),
            "Expected tapping Bank to reveal exact counts in place."
        )
        XCTAssertTrue(
            waitForValueChange(of: developmentDeck, from: concealedDevValue, timeout: 4),
            "Expected tapping Bank to reveal the Dev Cards count in place."
        )
        XCTAssertNil(
            String(describing: bankRack.value).rangeOfCharacter(from: .decimalDigits),
            "Bank reveal must expose only qualitative H/M/L levels."
        )
        XCTAssertNil(
            String(describing: developmentDeck.value).rangeOfCharacter(from: .decimalDigits),
            "Dev Cards reveal must expose only a qualitative H/M/L level."
        )
        XCTAssertTrue(actionSpread.exists, "Bank reveal must leave Hand selected and visible.")
        XCTAssertTrue(handButton.isSelected, "Bank reveal must leave Hand selected.")
        assertFrame(of: board, matches: fixedBoardFrame, message: "Bank reveal must not resize the board.")
        assertFrame(of: publicRail, matches: fixedPublicRailFrame, message: "Bank reveal must not move the public rail.")
        assertFrame(of: handButton, matches: fixedHandFrame, message: "Bank reveal must not rearrange Hand.")
        assertFrame(of: buildButton, matches: fixedBuildFrame, message: "Bank reveal must not rearrange Build.")
        XCTAssertEqual(String(describing: boardHost.value), fixedBoardHostValue)
        attachScreenshot(named: "Physical Props Round 4 - Revealed Bank")
    }

    func testSettlePhysicalPropsDefaultHandForDirectStill() throws {
        openUnluckySevensExtension()
        openUXLabPanel()
        loadTabletopComparison(
            identifier: "uls.uxLab.cleanShot.tabletopPhysicalProps",
            label: "Physical props comparison"
        )

        let handButton = turnElement(identifier: "uls.physicalProps.hand", labels: ["Hand"])
        XCTAssertTrue(handButton.waitForExistence(timeout: 8))
        XCTAssertTrue(handButton.isSelected)
        XCTAssertTrue(
            turnElement(identifier: "uls.physicalProps.actionSpread", labels: [])
                .waitForExistence(timeout: 4)
        )
    }

    func testSettlePhysicalPropsDevChooserForDirectStill() throws {
        openUnluckySevensExtension()
        openUXLabPanel()
        loadTabletopComparison(
            identifier: "uls.uxLab.cleanShot.tabletopPhysicalProps",
            label: "Physical props comparison"
        )

        let ownedDevCards = turnElement(
            identifier: "uls.physicalProps.ownedDevCards",
            labels: ["Owned Dev Cards"]
        )
        XCTAssertTrue(ownedDevCards.waitForExistence(timeout: 8))
        ownedDevCards.tap()
        XCTAssertTrue(
            turnElement(
                identifier: "uls.physicalProps.devChooser",
                labels: ["Playable Dev Cards"]
            ).waitForExistence(timeout: 4)
        )
        Thread.sleep(forTimeInterval: 2)
    }

    func testSettlePhysicalPropsBuildForDirectStill() throws {
        openUnluckySevensExtension()
        openUXLabPanel()
        loadTabletopComparison(
            identifier: "uls.uxLab.cleanShot.tabletopPhysicalProps",
            label: "Physical props comparison"
        )

        let buildButton = turnElement(identifier: "uls.turnObject.build", labels: ["Build"])
        XCTAssertTrue(buildButton.waitForExistence(timeout: 8))
        buildButton.tap()
        XCTAssertTrue(buildButton.isSelected)
        Thread.sleep(forTimeInterval: 10)
        attachScreenshot(named: "Physical Props Round 13 - Tall Build")
    }

    func testSettlePhysicalPropsOceanGlowForDirectStill() throws {
        settlePhysicalPropsOceanStyle(
            identifier: "uls.uxLab.oceanStyle.shallowGlow",
            label: "Glow",
            screenshotName: "Physical Props Ocean - Shallow Glow"
        )
    }

    func testSettlePhysicalPropsOceanDepthForDirectStill() throws {
        settlePhysicalPropsOceanStyle(
            identifier: "uls.uxLab.oceanStyle.verticalDepth",
            label: "Depth",
            screenshotName: "Physical Props Ocean - Vertical Depth"
        )
    }

    func testSettlePhysicalPropsOceanHaloForDirectStill() throws {
        settlePhysicalPropsOceanStyle(
            identifier: "uls.uxLab.oceanStyle.edgeVignette",
            labels: ["Halo", "Edge"],
            screenshotName: "Physical Props Ocean - Shoreline Halo"
        )
    }

    func testSettlePhysicalPropsBankForDirectStill() throws {
        openUnluckySevensExtension()
        openUXLabPanel()
        loadTabletopComparison(
            identifier: "uls.uxLab.cleanShot.tabletopPhysicalProps",
            label: "Physical props comparison"
        )

        let bankRack = turnElement(identifier: "uls.tabletop.bankRack", labels: ["Bank"])
        XCTAssertTrue(bankRack.waitForExistence(timeout: 8))
        let concealedValue = String(describing: bankRack.value)
        bankRack.tap()
        XCTAssertTrue(waitForValueChange(of: bankRack, from: concealedValue, timeout: 4))
    }

    private func settlePhysicalPropsOceanStyle(
        identifier: String,
        label: String? = nil,
        labels: [String]? = nil,
        screenshotName: String
    ) {
        openUnluckySevensExtension()
        openUXLabPanel()

        let styleButton = turnElement(
            identifier: identifier,
            labels: labels ?? label.map { [$0] } ?? []
        )
        XCTAssertTrue(styleButton.waitForExistence(timeout: 4))
        styleButton.tap()

        loadTabletopComparison(
            identifier: "uls.uxLab.cleanShot.tabletopPhysicalProps",
            label: "Physical props comparison"
        )

        let buildButton = turnElement(identifier: "uls.turnObject.build", labels: ["Build"])
        XCTAssertTrue(buildButton.waitForExistence(timeout: 8))
        buildButton.tap()
        XCTAssertTrue(buildButton.isSelected)
        Thread.sleep(forTimeInterval: 10)
        attachScreenshot(named: screenshotName)
    }

    private func openUnluckySevensExtension(
        automaticallyOpensCompactLaunch: Bool = true
    ) {
        messages.launch()
        handleFirstRunPrompts()
        openExistingConversation()
        if !waitForUnluckySevensSurface(timeout: 3) {
            openMessagesAppDrawer()
            openUnluckySevensFromDrawer()
        }
        XCTAssertTrue(
            waitForUnluckySevensSurface(timeout: 8),
            "Expected Unlucky Sevens after resolving the current Messages state."
        )

        if automaticallyOpensCompactLaunch {
            let openLobby = messages.buttons["uls.compactLaunch.openLobby"].firstMatch
            if openLobby.waitForExistence(timeout: 1) {
                openLobby.tap()
                XCTAssertTrue(
                    openLobby.waitForNonExistence(timeout: 8),
                    "Open Lobby must dismiss the compact launch gate."
                )
            }
        }
        dismissPersistedUtilitySurfaces()
    }

    private func reopenUnluckySevensAfterMessagesTermination(
        automaticallyOpensCompactLaunch: Bool = true
    ) {
        openUnluckySevensExtension(
            automaticallyOpensCompactLaunch: automaticallyOpensCompactLaunch
        )
    }

    private func gameplayActionEvidenceValue(timeout: TimeInterval = 4) -> String {
        let evidence = messages.descendants(matching: .any)[
            "uls.gameplay.actionEvidence"
        ].firstMatch
        XCTAssertTrue(
            evidence.waitForExistence(timeout: timeout),
            "Expected DEBUG gameplay action evidence."
        )
        return evidence.value as? String ?? ""
    }

    private func canonicalRecoveryFingerprint(from evidence: String) -> String {
        var fields: [String: String] = [:]
        for component in evidence.split(separator: ";") {
            let pair = component.split(separator: "=", maxSplits: 1).map(String.init)
            guard pair.count == 2 else { continue }
            fields[pair[0]] = pair[1]
        }

        let requiredKeys = ["game", "rev", "phase", "hash"]
        for key in requiredKeys {
            XCTAssertNotNil(fields[key], "Recovery evidence is missing \(key): \(evidence)")
        }
        return requiredKeys.map { "\($0)=\(fields[$0] ?? "-")" }.joined(separator: ";")
    }

    private func waitForGameplayActionEvidence(
        containing expectedText: String,
        timeout: TimeInterval
    ) -> String {
        let evidence = messages.descendants(matching: .any)[
            "uls.gameplay.actionEvidence"
        ].firstMatch
        XCTAssertTrue(evidence.waitForExistence(timeout: timeout))
        let predicate = NSPredicate(format: "value CONTAINS %@", expectedText)
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: evidence)
        XCTAssertEqual(
            XCTWaiter.wait(for: [expectation], timeout: timeout),
            .completed,
            "Expected gameplay fixture evidence containing \(expectedText)."
        )
        return evidence.value as? String ?? ""
    }

    private func openCanonicalPostRollActionFixture(dismissTeaching: Bool = true) {
        openUnluckySevensExtension()
        loadDirectGameplayActionFixture(
            identifier: "uls.uxLab.cleanShot.endTurnAction.direct",
            label: "Clean end turn action"
        )
        _ = waitForGameplayActionEvidence(
            containing: "status=UX Lab loaded End turn action",
            timeout: 6
        )
        if dismissTeaching {
            let close = messages.buttons["uls.purchase.close"].firstMatch
            if close.waitForExistence(timeout: 2) { close.tap() }
        }
    }

    private func loadDirectGameplayActionFixture(identifier: String, label: String) {
        waitForUXLabChrome()
        openUXLabPanel()
        activateDirectCleanState(identifier: identifier, label: label)
    }

    private struct BoardTargetCoordinate {
        let boardHost: XCUIElement
        let identifier: Int
        let normalizedOffset: CGVector
    }

    private func boardTargetCoordinate(
        kind: String,
        timeout: TimeInterval
    ) throws -> BoardTargetCoordinate? {
        let boardHost = messages.descendants(matching: .any)["uls.tabletop.boardHost"].firstMatch
        guard boardHost.waitForExistence(timeout: timeout) else {
            return nil
        }

        let deadline = Date().addingTimeInterval(timeout)
        repeat {
            let diagnostic = boardHost.value as? String ?? ""
            let prefix = "target.\(kind)="
            if let field = diagnostic
                .split(separator: ";")
                .map(String.init)
                .first(where: { $0.hasPrefix(prefix) }) {
                let components = field.dropFirst(prefix.count).split(separator: ",")
                if components.count == 3,
                   let identifier = Int(components[0]),
                   let x = Double(components[1]),
                   let y = Double(components[2]) {
                    let normalizedOffset = CGVector(dx: x, dy: y)
                    XCTAssertTrue((0...1).contains(x), "Board target x must be normalized: \(field)")
                    XCTAssertTrue((0...1).contains(y), "Board target y must be normalized: \(field)")
                    return BoardTargetCoordinate(
                        boardHost: boardHost,
                        identifier: identifier,
                        normalizedOffset: normalizedOffset
                    )
                }
                XCTFail("Malformed \(kind) target in board diagnostic: \(field)")
                return nil
            }

            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        } while Date() < deadline

        return nil
    }

    private func tapBoardTarget(_ target: BoardTargetCoordinate) {
        target.boardHost.coordinate(withNormalizedOffset: target.normalizedOffset).tap()
    }

    private func tapFirstBoardTarget(kind: String, requiresConfirmation: Bool) throws {
        let target = try XCTUnwrap(
            boardTargetCoordinate(kind: kind, timeout: 5),
            "Expected a legal \(kind) board target in the live board diagnostic."
        )
        tapBoardTarget(target)

        guard requiresConfirmation else { return }
        XCTAssertTrue(target.boardHost.waitForExistence(timeout: 4))
        tapBoardTarget(target)
    }

    private func chooseBuildAction(identifier: String) {
        let build = turnElement(identifier: "uls.turnObject.build", labels: ["Build"])
        XCTAssertTrue(build.waitForExistence(timeout: 5))
        build.tap()

        let tableChoice = messages.buttons[identifier.replacingOccurrences(of: "uls.physicalProps.build.", with: "uls.preview.build.choice.")].firstMatch
        if tableChoice.waitForExistence(timeout: 1) {
            XCTAssertTrue(tableChoice.isEnabled)
            tableChoice.tap()
            return
        }
        let labelPrefix: String
        switch identifier {
        case "uls.physicalProps.build.buildRoad":
            labelPrefix = "Road,"
        case "uls.physicalProps.build.buildSettlement":
            labelPrefix = "Settlement,"
        case "uls.physicalProps.build.buildCity":
            labelPrefix = "City,"
        default:
            XCTFail("Unknown build choice \(identifier).")
            return
        }

        let choice = messages.buttons
            .matching(identifier: "uls.physicalProps.buildSpread")
            .matching(NSPredicate(format: "label BEGINSWITH %@", labelPrefix))
            .firstMatch
        XCTAssertTrue(choice.waitForExistence(timeout: 4), "Expected build choice \(labelPrefix).")
        XCTAssertTrue(choice.isEnabled)
        choice.tap()
    }

    private func openPlayableDevCard(identifier: String) {
        let ownedCards = turnElement(identifier: "uls.physicalProps.ownedDevCards", labels: ["Owned Dev Cards"])
        XCTAssertTrue(ownedCards.waitForExistence(timeout: 4))
        XCTAssertTrue(waitForHittable(ownedCards, timeout: 4))
        tapCurrentFrame(of: ownedCards)
        let card = turnElement(identifier: identifier, labels: [])
        XCTAssertTrue(card.waitForExistence(timeout: 4))
        XCTAssertTrue(card.isEnabled)
        tapCurrentFrame(of: card)
    }

    private func selectDevResource(prefix: String) {
        let resource = messages.buttons
            .matching(NSPredicate(format: "label BEGINSWITH %@", prefix))
            .firstMatch
        XCTAssertTrue(resource.waitForExistence(timeout: 4), "Expected Dev Card resource \(prefix).")
        XCTAssertTrue(resource.isEnabled)
        resource.tap()
    }

    private func confirmDevResourceSelection() {
        let confirm = messages.buttons["uls.physicalProps.devResourceConfirm"].firstMatch
        XCTAssertTrue(confirm.waitForExistence(timeout: 4))
        XCTAssertTrue(confirm.isEnabled)
        confirm.tap()
    }

    private func evidenceField(_ field: String, in evidence: String) -> String? {
        evidence.split(separator: ";")
            .map(String.init)
            .first { $0.hasPrefix("\(field)=") }?
            .dropFirst(field.count + 1)
            .description
    }

    private func waitForGameplayActionEvidenceChange(
        from previousValue: String,
        timeout: TimeInterval
    ) -> String {
        let evidence = messages.descendants(matching: .any)[
            "uls.gameplay.actionEvidence"
        ].firstMatch
        let predicate = NSPredicate(format: "value != %@", previousValue)
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: evidence)
        XCTAssertEqual(
            XCTWaiter.wait(for: [expectation], timeout: timeout),
            .completed,
            "Expected the canonical gameplay evidence to change."
        )
        return evidence.value as? String ?? ""
    }

    private func attachGameplayActionEvidence(
        name: String,
        before: String,
        after: String
    ) {
        let attachment = XCTAttachment(
            string: "before:\n\(before)\n\nafter:\n\(after)"
        )
        attachment.name = "Gameplay Action - \(name)"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func dismissPersistedUtilitySurfaces() {
        let keepPlaying = messages.buttons["uls.games.keepPlaying"].firstMatch
        if keepPlaying.waitForExistence(timeout: 0.2) {
            keepPlaying.tap()
        }
        let closeGameActions = messages.buttons["uls.games.close"].firstMatch
        if closeGameActions.exists {
            closeGameActions.tap()
        }

        let library = messages.descendants(matching: .any)["uls.games.library"].firstMatch
        if library.exists {
            messages.buttons["Back"].firstMatch.tap()
        }
    }

    private func handleFirstRunPrompts() {
        let promptButtons = ["Continue", "OK", "Not Now", "Skip"]

        for _ in 0..<4 {
            var handledPrompt = false

            for label in promptButtons {
                let button = messages.buttons[label].firstMatch
                if button.waitForExistence(timeout: 1) {
                    button.tap()
                    handledPrompt = true
                    break
                }
            }

            if !handledPrompt {
                return
            }
        }
    }

    private func openExistingConversation() {
        if waitForInviteSlice(timeout: 1) || messages.buttons["add"].firstMatch.waitForExistence(timeout: 2) {
            return
        }

        let cancelButton = messages.buttons["Cancel"].firstMatch
        if cancelButton.exists {
            cancelButton.tap()
        }

        let knownConversationLabels = [
            "+1 (888) 555-1212",
            "+1 (555) 564-8583",
        ]

        for label in knownConversationLabels {
            let conversation = messages.collectionViews["ConversationList"].cells
                .containing(.staticText, identifier: label).firstMatch
            if conversation.waitForExistence(timeout: 2) {
                // Messages exposes nested cells; the outer cell can swallow a synthesized tap.
                // Target the observed participant label inside the matched conversation.
                let participant = conversation.staticTexts[label].firstMatch
                XCTAssertTrue(participant.waitForExistence(timeout: 2))
                participant.tap()
                let add = messages.buttons["add"].firstMatch
                if !add.waitForExistence(timeout: 3), participant.exists, participant.isHittable {
                    participant.tap()
                }
                XCTAssertTrue(add.waitForExistence(timeout: 5),
                              "Expected the selected conversation to open before app drawer navigation.")
                return
            }

            let text = messages.staticTexts[label].firstMatch
            if text.waitForExistence(timeout: 2) {
                text.tap()
                return
            }

            let button = messages.buttons[label].firstMatch
            if button.waitForExistence(timeout: 1) {
                button.tap()
                return
            }
        }

        let firstCell = messages.cells.firstMatch
        if firstCell.waitForExistence(timeout: 2) {
            firstCell.tap()
            return
        }

        messages.coordinate(withNormalizedOffset: CGVector(dx: 0.50, dy: 0.30)).tap()
    }

    private func openMessagesAppDrawer() {
        if waitForInviteSlice(timeout: 1) || messages.staticTexts["Unlucky Sevens"].firstMatch.exists {
            return
        }

        focusMessageComposer()
        // Messages can preserve a photo-only `+` state or ignore the first
        // drawer tap while the composer is settling. Re-focus and re-query
        // controls between bounded attempts; never retain a stale XCUIElement.
        for attempt in 0..<4 {
            tapMessagesDrawerButton()
            if waitForFullMessagesAppDrawer(timeout: attempt == 0 ? 3 : 4) {
                return
            }
            focusMessageComposer()
        }

        XCTFail("Expected the complete Messages apps drawer to open.")
    }

    private func focusMessageComposer() {
        let messageField = firstExistingElement(
            [
                messages.textFields["messageBodyField"].firstMatch,
                messages.textFields["Message"].firstMatch,
                messages.textViews["messageBodyField"].firstMatch,
                messages.textViews["Message"].firstMatch,
            ],
            timeout: 2
        )
        if messageField.exists && messageField.isHittable {
            messageField.tap()
        }
    }

    private func tapMessagesDrawerButton() {
        let drawerButtons = [
            messages.buttons["add"].firstMatch,
            messages.buttons["Apps"].firstMatch,
            messages.buttons["More"].firstMatch,
            messages.buttons["App Store"].firstMatch,
        ]

        if let drawerButton = drawerButtons.first(where: { $0.waitForExistence(timeout: 1) }) {
            drawerButton.tap()
            return
        }

        messages.coordinate(withNormalizedOffset: CGVector(dx: 0.07, dy: 0.94)).tap()
    }

    private func waitForFullMessagesAppDrawer(timeout: TimeInterval) -> Bool {
        if messages.staticTexts["Unlucky Sevens"].firstMatch.waitForExistence(timeout: timeout) {
            return true
        }

        let knownFullDrawerEntries = [
            "Stickers",
            "Apple Cash",
            "Audio",
            "#images",
            "Digital Touch",
            "Memoji",
        ]
        return knownFullDrawerEntries.contains { label in
            messages.staticTexts[label].firstMatch.exists
                || messages.buttons[label].firstMatch.exists
        }
    }

    private func openUnluckySevensFromDrawer() {
        if waitForUnluckySevensSurface(timeout: 2) {
            return
        }

        for launchAttempt in 0..<3 {
            if waitForUnluckySevensSurface(timeout: 1) {
                return
            }
            let appsDrawer = messages.popovers.collectionViews.firstMatch
            XCTAssertTrue(
                appsDrawer.waitForExistence(timeout: 3),
                "Expected the complete Messages apps drawer collection."
            )

            for _ in 0..<8 {
                let appRow = firstExistingElement(
                    [
                        messages.cells[
                            "com.apple.messages.MSMessageExtensionBalloonPlugin:0000000000:me.ksharda.games.unluckysevens.messagesextension"
                        ].firstMatch,
                    ],
                    timeout: 1
                )
                // The drawer can still be scrolling when the extension cell first appears.
                if appRow.exists && appRow.isHittable {
                    appRow.tap()
                    if waitForUnluckySevensSurface(timeout: 30) {
                        return
                    }
                    break
                }

                appsDrawer.swipeUp()
            }

            guard launchAttempt < 2 else { break }
            // The host can finish expanding after the last poll, especially after sleep.
            // A composer still present in the hierarchy may already be behind the game.
            if waitForUnluckySevensSurface(timeout: 3) { return }
            focusMessageComposer()
            tapMessagesDrawerButton()
            XCTAssertTrue(
                waitForFullMessagesAppDrawer(timeout: 5),
                "Expected the Messages apps drawer to reopen after an extension launch stall."
            )
        }

        XCTFail("Unlucky Sevens did not finish loading from the Messages app drawer.")
    }

    private func waitForUnluckySevensSurface(timeout: TimeInterval) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        repeat {
            // A modal first-use lesson hides the underlying fixture from accessibility.
            if messages.descendants(matching: .any)["uls.setupHelp.panel"].firstMatch.exists
                || waitForInviteSlice(timeout: 0.2)
                || messages.descendants(matching: .any)["uls.compactLaunch"].firstMatch.exists
                || messages.buttons["uls.uxLab.toggle"].firstMatch.exists
                || messages.buttons["uls.uxLab.restoreChrome"].firstMatch.exists
                || messages.descendants(matching: .any)["uls.gameplay.actionEvidence"].firstMatch.exists
                || messages.descendants(matching: .any)["uls.host.usableCanvas"].firstMatch.exists
                || messages.descendants(matching: .any)["uls.games.library"].firstMatch.exists
            {
                return true
            }
            RunLoop.current.run(until: Date().addingTimeInterval(0.2))
        } while Date() < deadline
        return false
    }

    private func waitForCompactLaunchPhase(
        _ expectedPhase: String,
        timeout: TimeInterval
    ) -> Bool {
        let launch = messages.descendants(matching: .any)["uls.compactLaunch"].firstMatch
        let deadline = Date().addingTimeInterval(timeout)
        repeat {
            if launch.exists, launch.value as? String == expectedPhase {
                return true
            }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        } while Date() < deadline
        return false
    }

    private func openUXLabPanel() {
        let existingPanel = messages.descendants(matching: .any)["uls.uxLab.panel"].firstMatch
        if existingPanel.exists {
            return
        }

        let toggle = waitForUXLabChrome()
        toggle.tap()

        var panelSignal = firstExistingElement(
            [
                messages.staticTexts["Single-device UX Lab"].firstMatch,
                messages.buttons["uls.uxLab.load"].firstMatch,
                messages.buttons["Load"].firstMatch,
            ],
            timeout: 4
        )
        if !panelSignal.exists, toggle.exists {
            toggle.tap()
            panelSignal = firstExistingElement(
                [
                    messages.staticTexts["Single-device UX Lab"].firstMatch,
                    messages.buttons["uls.uxLab.load"].firstMatch,
                    messages.buttons["Load"].firstMatch,
                ],
                timeout: 4
            )
        }
        XCTAssertTrue(panelSignal.exists, "Expected the UX Lab panel to open.")
    }

    @discardableResult
    private func waitForUXLabChrome() -> XCUIElement {
        let restoreChrome = messages.buttons["uls.uxLab.restoreChrome"].firstMatch
        if restoreChrome.waitForExistence(timeout: 1) {
            restoreChrome.tap()
        }

        let toggle = firstExistingElement(
            [
                messages.buttons["uls.uxLab.toggle"].firstMatch,
                messages.buttons["Preview"].firstMatch,
                messages.buttons["UX Lab"].firstMatch,
            ],
            timeout: 8
        )
        XCTAssertTrue(toggle.exists, "Expected the UX Lab toggle to be visible.")
        return toggle
    }

    private func loadCleanSetupGameplaySlice() {
        activateUXLabQuickState(
            title: "Setup",
            identifier: "uls.uxLab.cleanShot.setupPlacement"
        )
    }

    private func loadStartTurnGameplaySlice() {
        activateUXLabQuickState(
            title: "Start",
            identifier: "uls.uxLab.cleanShot.turnNeedsRoll"
        )
    }

    private func loadTurnGameplaySlice() {
        openUXLabPanel()
        activateDirectCleanState(
            identifier: "uls.uxLab.cleanShot.header.turnAfterRoll",
            label: "Clean turn screenshot"
        )
    }

    private func loadEndScreenSlice() {
        openUXLabPanel()
        let endControl = firstExistingElement(
            [
                messages.buttons["uls.uxLab.cleanShot.gameOver.direct"].firstMatch,
                messages.descendants(matching: .any)[
                    "uls.uxLab.cleanShot.gameOver.direct"
                ].firstMatch,
                messages.buttons["Clean end screen"].firstMatch,
                messages.descendants(matching: .any)["Clean end screen"].firstMatch,
            ],
            timeout: 4
        )
        XCTAssertTrue(endControl.exists, "Expected the UX Lab End state to be available.")
        tapCurrentFrame(of: endControl)
    }

    private func loadRecoveryGamesSlice() {
        openUXLabPanel()
        activateDirectCleanState(
            identifier: "uls.uxLab.recoveryGames.direct",
            label: "Recovery Games"
        )
        XCTAssertTrue(
            messages.descendants(matching: .any)["uls.uxLab.panel"]
                .firstMatch.waitForNonExistence(timeout: 4),
            "Recovery navigation must begin after the DEBUG UX Lab stops intercepting production controls."
        )
    }

    private func prepareExpandedScreenshot(expansionAlreadyRequested: Bool = false) {
        let canvas = messages.descendants(matching: .any)["uls.host.usableCanvas"].firstMatch
        XCTAssertTrue(canvas.waitForExistence(timeout: 4))
        if expansionAlreadyRequested {
            let expanded = XCTNSPredicateExpectation(
                predicate: NSPredicate(format: "value CONTAINS %@", "style=expanded"),
                object: canvas
            )
            XCTAssertEqual(XCTWaiter.wait(for: [expanded], timeout: 8), .completed)
            XCTAssertTrue(messages.descendants(matching: .any)["uls.uxLab.panel"].firstMatch.waitForNonExistence(timeout: 4))
            return
        }
        if String(describing: canvas.value).contains("style=expanded") {
            let hideChrome = messages.buttons["uls.uxLab.hideChrome"].firstMatch
            if hideChrome.exists && hideChrome.isHittable {
                tapCurrentFrame(of: hideChrome)
            }
            XCTAssertTrue(messages.descendants(matching: .any)["uls.uxLab.panel"].firstMatch.waitForNonExistence(timeout: 4))
            return
        }

        // Expand lives in the header; opening the panel can race a clean fixture's hide.
        _ = waitForUXLabChrome()
        let restore = messages.buttons["uls.uxLab.restoreChrome"].firstMatch
        XCTAssertTrue(restore.waitForNonExistence(timeout: 4), "Restored header must settle before using its controls.")
        let expand = messages.buttons["uls.uxLab.expandScreenshot"].firstMatch
        XCTAssertTrue(expand.waitForExistence(timeout: 4))
        XCTAssertTrue(waitForHittable(expand, timeout: 4))
        tapCurrentFrame(of: expand)
        let expanded = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "value CONTAINS %@", "style=expanded"),
            object: canvas
        )
        XCTAssertEqual(XCTWaiter.wait(for: [expanded], timeout: 8), .completed)
        XCTAssertTrue(messages.descendants(matching: .any)["uls.uxLab.panel"].firstMatch.waitForNonExistence(timeout: 4))
    }

    private func hideUXLabChromeWithoutChangingFixture() {
        let panel = messages.descendants(matching: .any)["uls.uxLab.panel"].firstMatch
        if !panel.exists {
            return
        }

        let hideChrome = firstExistingElement(
            [
                messages.buttons["uls.uxLab.hideChrome"].firstMatch,
                messages.descendants(matching: .any)["uls.uxLab.hideChrome"].firstMatch,
            ],
            timeout: 4
        )
        XCTAssertTrue(
            hideChrome.exists,
            "Expected a DEBUG-only control that hides UX Lab chrome without reseeding persisted games."
        )
        tapCurrentFrame(of: hideChrome)
        XCTAssertTrue(
            panel.waitForNonExistence(timeout: 4),
            "UX Lab must stop intercepting production controls after Messages relaunch."
        )
    }

    private func assertLaunchFixtureLoaded(title: String) {
        let evidence = messages.descendants(matching: .any)[
            "uls.gameplay.actionEvidence"
        ].firstMatch
        XCTAssertTrue(
            evidence.waitForExistence(timeout: 8),
            "Expected DEBUG gameplay evidence for the launch-time fixture contract."
        )
        XCTAssertTrue(
            String(describing: evidence.value).contains("status=UX Lab loaded \(title)"),
            "Expected launch-time fixture '\(title)' before inspecting production lifecycle UI."
        )
    }

    private func loadNotPrimaryWaitingSlice() {
        activateUXLabQuickState(
            title: "Wait",
            identifier: "uls.uxLab.cleanShot.notPrimary.waiting"
        )
    }

    private func loadNotPrimaryOfferSlice() {
        activateUXLabQuickState(
            title: "Offer",
            identifier: "uls.uxLab.cleanShot.notPrimary.offer"
        )
    }

    private func loadNotPrimaryMultiTypeOfferSlice() {
        activateUXLabQuickState(
            title: "Multi Offer",
            identifier: "uls.uxLab.cleanShot.notPrimary.multiOffer"
        )
    }

    private func loadNotPrimaryDiscardWaitingSlice() {
        activateUXLabQuickState(
            title: "Discard Wait",
            identifier: "uls.uxLab.cleanShot.notPrimary.discard"
        )
    }

    private func loadActionableDiscardSlice() {
        openUXLabPanel()
        activateDirectCleanState(
            identifier: "uls.uxLab.cleanShot.pendingDiscard.direct",
            label: "Clean actionable discard"
        )
    }

    private func activateUXLabQuickState(title: String, identifier: String) {
        let directButton = messages.buttons[identifier].firstMatch
        if waitForHittable(directButton, timeout: 1) {
            directButton.tap()
            if !directButton.waitForNonExistence(timeout: 2), waitForHittable(directButton, timeout: 1) {
                directButton.tap()
            }
            return
        }

        openUXLabPanel()
        let panelButton = messages.buttons[identifier].firstMatch
        if waitForHittable(panelButton, timeout: 2) {
            panelButton.tap()
            return
        }

        let menu = firstExistingElement(
            [
                messages.buttons["uls.uxLab.quickStates"].firstMatch,
                messages.buttons["States"].firstMatch,
            ],
            timeout: 4
        )
        XCTAssertTrue(menu.exists, "Expected the UX Lab state menu to be visible.")
        menu.tap()

        let menuItem = firstExistingElement(
            [
                messages.buttons[identifier].firstMatch,
                messages.buttons[title].firstMatch,
            ],
            timeout: 4
        )
        XCTAssertTrue(menuItem.exists, "Expected the UX Lab \(title) state to be available.")
        menuItem.tap()
        if !menuItem.waitForNonExistence(timeout: 2), waitForHittable(menuItem, timeout: 1) {
            menuItem.tap()
        }
    }

    private func activateUXLabNestedQuickState(
        title: String,
        identifier: String
    ) {
        let directControl = messages.buttons[identifier].firstMatch
        if directControl.waitForExistence(timeout: 1) {
            directControl.tap()
            return
        }

        openUXLabPanel()
        let panelControl = messages.buttons[identifier].firstMatch
        if waitForHittable(panelControl, timeout: 2) {
            panelControl.tap()
            return
        }

        let menu = firstExistingElement(
            [
                messages.buttons["uls.uxLab.quickStates"].firstMatch,
                messages.buttons["States"].firstMatch,
            ],
            timeout: 4
        )
        XCTAssertTrue(menu.exists, "Expected the UX Lab state menu to be visible.")
        menu.tap()

        let lobbyMenu = firstExistingElement(
            [
                messages.buttons["uls.uxLab.lobbyStates"].firstMatch,
                messages.buttons["Lobby"].firstMatch,
                messages.descendants(matching: .any)["uls.uxLab.lobbyStates"].firstMatch,
                messages.descendants(matching: .any)["Lobby"].firstMatch,
            ],
            timeout: 4
        )
        XCTAssertTrue(lobbyMenu.exists, "Expected the UX Lab Lobby state group to be available.")
        lobbyMenu.tap()

        let menuItem = firstExistingElement(
            [
                messages.buttons[identifier].firstMatch,
                messages.buttons[title].firstMatch,
                messages.descendants(matching: .any)[identifier].firstMatch,
                messages.descendants(matching: .any)[title].firstMatch,
            ],
            timeout: 4
        )
        XCTAssertTrue(menuItem.exists, "Expected the UX Lab \(title) state to be available.")
        menuItem.tap()
    }

    private func openSettledTurnGameplaySlice() {
        openUnluckySevensExtension()
        waitForUXLabChrome()
        loadTurnGameplaySlice()
        XCTAssertTrue(
            turnElement(identifier: "uls.physicalProps.hand", labels: ["Hand"])
                .waitForExistence(timeout: 8),
            "Expected the normal post-roll Turn Screen to settle."
        )
        collapseUXLabPanelIfExpanded()
    }

    private func loadTabletopComparison(identifier: String, label: String) {
        let button = firstExistingElement(
            [
                messages.buttons[identifier].firstMatch,
                messages.buttons[label].firstMatch,
            ],
            timeout: 4
        )

        XCTAssertTrue(button.exists, "Expected the UX Lab tabletop comparison button to be visible.")
        button.tap()
    }

    private func collapseUXLabPanelIfExpanded() {
        let toggle = firstExistingElement(
            [
                messages.buttons["uls.uxLab.toggle"].firstMatch,
                messages.buttons["UX Lab"].firstMatch,
                messages.buttons["Preview"].firstMatch,
            ],
            timeout: 2
        )

        if toggle.exists {
            toggle.tap()
        }
    }

    private func attachScreenshot(named name: String) {
        // Messages embeds the extension through multiple compositing surfaces. A
        // screenshot taken in the first idle turn after a tray transition can
        // preserve frames while capturing those surfaces as black rectangles.
        // Give Core Animation one settled presentation interval before evidence.
        Thread.sleep(forTimeInterval: 1.0)
        let attachment = XCTAttachment(screenshot: messages.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func assertFrame(
        of element: XCUIElement,
        matches expectedFrame: CGRect,
        message: String
    ) {
        let actualFrame = element.frame
        XCTAssertEqual(actualFrame.midX, expectedFrame.midX, accuracy: 1, message)
        XCTAssertEqual(actualFrame.midY, expectedFrame.midY, accuracy: 1, message)
        XCTAssertEqual(actualFrame.width, expectedFrame.width, accuracy: 1, message)
        XCTAssertEqual(actualFrame.height, expectedFrame.height, accuracy: 1, message)
    }

    private func turnElement(
        identifier: String,
        labels: [String],
        timeout: TimeInterval = 4
    ) -> XCUIElement {
        var candidates: [XCUIElement] = []
        if !identifier.isEmpty {
            candidates.append(
                messages.descendants(matching: .any)
                    .matching(identifier: identifier)
                    .firstMatch
            )
        }

        for label in labels {
            candidates.append(messages.buttons[label].firstMatch)
            candidates.append(messages.otherElements[label].firstMatch)
            candidates.append(messages.staticTexts[label].firstMatch)
            candidates.append(
                messages.descendants(matching: .any)
                    .matching(NSPredicate(format: "label == %@", label))
                    .firstMatch
            )
        }

        precondition(!candidates.isEmpty)
        return firstExistingElement(candidates, timeout: timeout)
    }

    private func exactLabelElement(
        _ label: String,
        timeout: TimeInterval = 4
    ) -> XCUIElement {
        firstExistingElement(
            [
                messages.buttons[label].firstMatch,
                messages.otherElements[label].firstMatch,
                messages.staticTexts[label].firstMatch,
                messages.descendants(matching: .any)
                    .matching(NSPredicate(format: "label == %@", label))
                    .firstMatch,
            ],
            timeout: timeout
        )
    }

    private func unionFrame(of elements: [XCUIElement]) -> CGRect {
        elements.map(\.frame).reduce(CGRect.null) { result, frame in
            result.isNull ? frame : result.union(frame)
        }
    }

    private func assertElement(
        _ element: XCUIElement,
        isContainedIn container: CGRect,
        message: String
    ) {
        let compositorTolerance: CGFloat = 1.5
        let frame = element.frame
        XCTAssertGreaterThanOrEqual(frame.minX, container.minX - compositorTolerance, message)
        XCTAssertGreaterThanOrEqual(frame.minY, container.minY - compositorTolerance, message)
        XCTAssertLessThanOrEqual(frame.maxX, container.maxX + compositorTolerance, message)
        XCTAssertLessThanOrEqual(frame.maxY, container.maxY + compositorTolerance, message)
    }

    private func assertMinimumTarget(
        _ element: XCUIElement,
        message: String
    ) {
        let floatingPointTolerance: CGFloat = 0.01
        XCTAssertTrue(element.waitForExistence(timeout: 4), message)
        XCTAssertGreaterThanOrEqual(element.frame.width + floatingPointTolerance, 44, message)
        XCTAssertGreaterThanOrEqual(element.frame.height + floatingPointTolerance, 44, message)
    }

    @discardableResult
    private func assertTabletopLayoutContract(
        board: XCUIElement,
        bottomRegion: XCUIElement,
        cornerOceanExtension: CGFloat = 0,
        interactiveElements: [XCUIElement],
        protectedOverlays: [XCUIElement] = []
    ) -> String {
        let hostCanvas = messages.descendants(matching: .any)["uls.host.usableCanvas"].firstMatch
        let tabletopShell = messages.descendants(matching: .any)["uls.tabletop.shell"].firstMatch
        XCTAssertTrue(hostCanvas.waitForExistence(timeout: 4))
        XCTAssertTrue(tabletopShell.waitForExistence(timeout: 4))
        XCTAssertTrue(board.waitForExistence(timeout: 4))
        XCTAssertTrue(bottomRegion.waitForExistence(timeout: 4))
        let boardHost = turnElement(
            identifier: "uls.tabletop.boardHost",
            labels: ["Live game board host"]
        )
        XCTAssertTrue(boardHost.waitForExistence(timeout: 4))

        let hostFrame = hostCanvas.frame
        let shellFrame = tabletopShell.frame
        assertElement(
            hostCanvas,
            isContainedIn: messages.frame,
            message: "The settled Messages usable canvas must remain inside the real host window."
        )
        assertElement(
            tabletopShell,
            isContainedIn: hostFrame,
            message: "The tabletop shell must remain inside the Messages usable canvas."
        )
        assertElement(
            boardHost,
            isContainedIn: shellFrame,
            message: "The mounted canonical board viewport must remain inside the tabletop shell."
        )
        XCTAssertEqual(
            boardHost.frame.width / (boardHost.frame.height - cornerOceanExtension),
            430.0 / 520.0,
            accuracy: 0.01,
            "The fitted viewport must preserve its aspect ratio before adding water for player tabs."
        )
        XCTAssertEqual(
            boardHost.frame.midX,
            shellFrame.midX,
            accuracy: 2,
            "The mounted canonical board viewport must remain horizontally centered."
        )
        XCTAssertLessThanOrEqual(
            boardHost.frame.maxY,
            bottomRegion.frame.minY + 1.5,
            "The mounted board viewport must finish above the fixed lower region."
        )

        let diagnostic = currentHostDiagnosticValue()
        let totalBottomClearance = safeBottomInset(from: diagnostic)
            + (hostFrame.maxY - bottomRegion.frame.maxY)
        XCTAssertGreaterThanOrEqual(
            totalBottomClearance + 0.5,
            12,
            "The lower region must retain at least 12 points of total host-edge clearance."
        )

        for interactiveElement in interactiveElements {
            assertMinimumTarget(
                interactiveElement,
                message: "Every fixed tabletop control must remain at least 44 points."
            )
            assertElement(
                interactiveElement,
                isContainedIn: shellFrame,
                message: "Every fixed tabletop control must remain inside the shell."
            )
        }
        for overlay in protectedOverlays {
            XCTAssertTrue(overlay.waitForExistence(timeout: 4))
            assertElement(
                overlay,
                isContainedIn: shellFrame,
                message: "Temporary tabletop overlays must remain inside the stable shell."
            )
        }
        return diagnostic
    }

    private func currentHostDiagnosticValue() -> String {
        let hostCanvas = messages.descendants(matching: .any)["uls.host.usableCanvas"].firstMatch
        XCTAssertTrue(hostCanvas.waitForExistence(timeout: 4))
        return hostCanvas.value as? String ?? String(describing: hostCanvas.value)
    }

    private func safeBottomInset(from diagnostic: String) -> CGFloat {
        guard let safeComponent = diagnostic.split(separator: ";").first(where: {
            $0.hasPrefix("safe=")
        }) else {
            XCTFail("Host diagnostics must include safe-area insets: \(diagnostic)")
            return 0
        }
        let values = safeComponent.dropFirst("safe=".count).split(separator: ",")
        guard values.count == 4, let bottom = Double(values[2]) else {
            XCTFail("Host safe-area diagnostics are malformed: \(diagnostic)")
            return 0
        }
        return CGFloat(bottom)
    }

    private func boardMountIdentity(of boardHost: XCUIElement) -> String {
        XCTAssertTrue(boardHost.waitForExistence(timeout: 4))
        let diagnostic = boardHost.value as? String ?? String(describing: boardHost.value)
        return boardMountIdentity(from: diagnostic)
    }

    private func boardMountIdentity(from diagnostic: String) -> String {
        guard let mountRange = diagnostic.range(of: "mount=") else {
            XCTFail("Board diagnostics must expose the mounted SKView identity: \(diagnostic)")
            return ""
        }
        return String(
            diagnostic[mountRange.upperBound...]
                .prefix { $0 != ";" && $0 != ")" }
        )
    }

    private func assertNoRetiredGameplayShelf() {
        XCTAssertFalse(
            messages.descendants(matching: .any)
                .matching(identifier: "uls.overlayShelf")
                .firstMatch.exists,
            "The approved production journey must not render the retired gameplay shelf."
        )
    }

    private func waitForGamesEntryPoint() -> Bool {
        let lobbyGames = messages.buttons["uls.lobby.games"].firstMatch
        if lobbyGames.waitForExistence(timeout: 2) {
            return true
        }

        let gameInformation = currentGameInformationEntry()
        guard gameInformation.waitForExistence(timeout: 4) else {
            return false
        }
        gameInformation.tap()
        return messages.buttons["uls.gameInfo.playerRecord"].firstMatch.waitForExistence(timeout: 4)
    }

    private func openGamesLibraryFromCurrentSurface() {
        let hostCanvas = messages.descendants(matching: .any)["uls.host.usableCanvas"].firstMatch
        if hostCanvas.waitForExistence(timeout: 2) {
            let tolerance: CGFloat = 1.5
            let visibleHostBounds = messages.frame.insetBy(dx: -tolerance, dy: -tolerance)
            guard visibleHostBounds.contains(hostCanvas.frame) else {
                XCTFail(
                    "The settled usable canvas is outside the Messages window: \(hostCanvas.frame)."
                )
                return
            }
        }

        for _ in 0..<8 {
            let library = messages.descendants(matching: .any)["uls.playerRecord"].firstMatch
            if library.exists {
                return
            }

            let playerRecord = messages.buttons["uls.gameInfo.playerRecord"].firstMatch
            if playerRecord.exists {
                tapCurrentFrame(of: playerRecord)
                RunLoop.current.run(until: Date().addingTimeInterval(0.4))
                continue
            }

            let gameInformation = currentGameInformationEntry()
            if gameInformation.exists {
                tapCurrentFrame(of: gameInformation)
                RunLoop.current.run(until: Date().addingTimeInterval(0.3))
                continue
            }

            let lobbyGames = firstExistingElement(
                [
                    messages.buttons["uls.lobby.games"].firstMatch,
                    messages.buttons["Player Record"].firstMatch,
                ],
                timeout: 1
            )
            if lobbyGames.exists {
                tapCurrentFrame(of: lobbyGames)
                RunLoop.current.run(until: Date().addingTimeInterval(0.4))
                continue
            }

            RunLoop.current.run(until: Date().addingTimeInterval(0.25))
        }

        XCTFail("Expected Player Record from the current recognized surface.")
    }

    private func assertVisibleLobbyAction(_ element: XCUIElement, title: String) {
        let message = "\(title) must be fully visible and tappable in the Messages host."
        assertMinimumTarget(element, message: message)
        XCTAssertTrue(element.isHittable, message)
        assertElement(element, isContainedIn: messages.frame, message: message)
    }

    private func revealLobbyActionIfNeeded(_ element: XCUIElement) {
        for _ in 0..<4 where !element.isHittable {
            messages.descendants(matching: .any)["uls.lobby.tableSurface"].firstMatch.swipeUp()
        }
    }

    private func assertPersistentTurnGeometry(
        board: XCUIElement,
        boardFrame: CGRect,
        boardHost: XCUIElement,
        boardHostValue: String,
        bankRack: XCUIElement,
        bankRackFrame: CGRect,
        publicRail: XCUIElement,
        publicRailFrame: CGRect,
        status: XCUIElement,
        statusFrame: CGRect,
        turnObjects: [XCUIElement],
        turnObjectFrames: [CGRect],
        turnRailFrame: CGRect,
        route: String
    ) {
        assertFrame(of: board, matches: boardFrame, message: "Board moved on \(route).")
        XCTAssertEqual(
            boardMountIdentity(of: boardHost),
            boardMountIdentity(from: boardHostValue),
            "The SpriteKit SKView remounted on \(route)."
        )
        assertFrame(of: bankRack, matches: bankRackFrame, message: "Bank moved on \(route).")
        assertFrame(of: publicRail, matches: publicRailFrame, message: "Public rail moved on \(route).")
        assertFrame(of: status, matches: statusFrame, message: "Top status moved on \(route).")
        if let expectedTurnActionWellFrame {
            let actionWell = turnElement(
                identifier: "uls.turn.actionWell",
                labels: ["Reserved turn action well"]
            )
            XCTAssertTrue(actionWell.exists, "Reserved action well disappeared on \(route).")
            assertFrame(
                of: actionWell,
                matches: expectedTurnActionWellFrame,
                message: "Reserved action well moved or resized on \(route)."
            )
        }
        XCTAssertEqual(turnObjects.count, turnObjectFrames.count)
        for (object, expectedFrame) in zip(turnObjects, turnObjectFrames) {
            assertFrame(of: object, matches: expectedFrame, message: "A turn-object anchor moved on \(route).")
        }
        assertFrame(
            of: turnObjects[0],
            matches: turnObjectFrames[0],
            message: "Turn rail was not measurable on \(route)."
        )
        let actualRailFrame = unionFrame(of: turnObjects)
        XCTAssertEqual(actualRailFrame.midX, turnRailFrame.midX, accuracy: 1, "Turn rail moved on \(route).")
        XCTAssertEqual(actualRailFrame.midY, turnRailFrame.midY, accuracy: 1, "Turn rail moved on \(route).")
        XCTAssertEqual(actualRailFrame.width, turnRailFrame.width, accuracy: 1, "Turn rail resized on \(route).")
        XCTAssertEqual(actualRailFrame.height, turnRailFrame.height, accuracy: 1, "Turn rail resized on \(route).")
    }

    private func waitForInviteSlice(timeout: TimeInterval) -> Bool {
        firstExistingElement(
            [
                messages.staticTexts["uls.lobby.inviteTitle"].firstMatch,
                messages.staticTexts["Invite Friends to Table"].firstMatch,
                messages.staticTexts["A table is open"].firstMatch,
            ],
            timeout: timeout
        )
        .exists
    }

    private func attachDiceRollFrame(index: Int) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = String(format: "Dice Roll Frame %02d", index)
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func firstExistingElement(_ candidates: [XCUIElement], timeout: TimeInterval) -> XCUIElement {
        let deadline = Date().addingTimeInterval(timeout)

        repeat {
            if let element = candidates.first(where: { $0.exists }) {
                return element
            }

            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        } while Date() < deadline

        return candidates[0]
    }

    private func waitForValueChange(
        of element: XCUIElement,
        from initialValue: String,
        timeout: TimeInterval
    ) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        repeat {
            if String(describing: element.value) != initialValue {
                return true
            }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        } while Date() < deadline
        return false
    }

    private func waitForHittable(
        _ element: XCUIElement,
        timeout: TimeInterval
    ) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        repeat {
            if element.exists, element.isHittable {
                return true
            }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        } while Date() < deadline
        return element.exists && element.isHittable
    }
}
