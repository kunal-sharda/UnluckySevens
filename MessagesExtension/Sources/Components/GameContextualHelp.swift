import SwiftUI
import ULS_CoreGame

extension EnvironmentValues {
    @Entry var helpPreferences: AppPreferences? = nil
}

enum GameHelpTopic: Hashable {
    case development
    case settlement, road, secondSettlement, production, bank
    case discard(hand: [ResourceV1], required: Int)
    case moveRobber, steal
    case buildRoad, buildSettlement, buildCity
    case playerTrade
    case bankTrade(give: ResourceV1, receive: ResourceV1, rate: Int)
    case score(shown: Int, hidden: Int, total: Int)

    init?(mode: GameMode, discard: GameDiscardPanelModel?) {
        switch mode {
        case .buildRoad: self = .buildRoad
        case .buildSettlement: self = .buildSettlement
        case .buildCity: self = .buildCity
        case .discard:
            guard case let .publishDiscard(required, chips) = discard?.action else { return nil }
            self = .discard(hand: chips.flatMap { Array(repeating: $0.resource, count: $0.count) },
                            required: required)
        case .robberMove, .devCardKnightMove: self = .moveRobber
        case .robberVictim, .devCardKnightVictim: self = .steal
        default: return nil
        }
    }

    init?(model: GameSetupPlacementModel) {
        guard model.isLocalPlayerActive else { return nil }
        switch (model.pairNumber, model.piece) {
        case (1, .settlement): self = .settlement
        case (1, .road): self = .road
        case (2, .settlement): self = .secondSettlement
        default: return nil
        }
    }

    var lesson: GameTutorialTip? {
        switch self {
        case .settlement: .firstSettlement
        case .secondSettlement: .secondSettlement
        case .discard: .discard
        case .moveRobber: .moveRobber
        case .production: .production
        case .bank: .devPurchase
        default: nil
        }
    }

    var cueID: String {
        if let lesson { return lesson.rawValue }
        switch self {
        case .road: return "setupRoad"
        case .buildRoad: return "buildRoad"
        case .buildCity: return "buildCity"
        case .buildSettlement: return "buildSettlement"
        case .steal: return "steal"
        case .bankTrade: return "bankTrade"
        case .playerTrade: return "playerTrade"
        case .score: return "score"
        case .development: return "development"
        default: return title
        }
    }

    var title: String {
        switch self {
        case .development: "Development Cards"
        case .settlement: "Your first settlement"
        case .road: "Your first road"
        case .secondSettlement: "Your second settlement"
        case .production: GameTutorialTip.production.title
        case .bank: "Bank and Development Cards"
        case .discard: "Discarding on a seven"
        case .moveRobber: "Moving the robber"
        case .steal: "Stealing a resource"
        case .buildRoad: "Building roads"
        case .buildSettlement: "Building settlements"
        case .buildCity: "Building cities"
        case .playerTrade: "Trading with players"
        case .bankTrade: "Trading with the Bank"
        case .score: "Your score"
        }
    }
    var text: String {
        switch self {
        case .development:
            "New action cards are ready next turn. You can play one per turn at any point you’re free to act."
        case .settlement:
            "More dots mean better odds."
        case .road:
            "Your first road has to connect\nto your first settlement."
        case .secondSettlement:
            "You start with one card from each resource tile touching this settlement."
        case .production:
            "When anyone rolls a tile’s number, you collect that resource for each settlement or city touching the tile."
        case .bank:
            "Tap the Bank to see how many\nresource and Dev cards are left."
        case .discard:
            "If you have more than seven\nresource cards, you discard\nhalf, rounded down."
        case .moveRobber:
            "The robber blocks the tile you pick.\nNo one collects from that tile."
        case .steal:
            "Tap a highlighted settlement or city\nto steal a random resource card."
        case .buildRoad:
            "Connect new roads to your own\nroads, settlements or cities."
        case .buildSettlement:
            "You can build a settlement anywhere\nalong your roads as long as all\nneighboring corners are empty."
        case .buildCity:
            "Upgrading to a city doubles what\nyou collect and adds 1 VP."
        case .playerTrade:
            "Every trade has to include the\nplayer whose turn it is."
        case .score:
            "Your VP cards count right away.\nOnly you can see them until you win."
        case let .bankTrade(_, _, rate):
            switch rate {
            case 2: "Your port lets you trade two of the\nresource shown instead of four."
            case 3: "Your port lets you trade three\nmatching cards instead of four."
            default: "You can trade four matching cards\nfor any one resource in the Bank."
            }
        }
    }

    var strategy: String? {
        switch self {
        case .settlement: "Look for resources you’ll need!"
        case .road: "Build toward your next settlement."
        case .secondSettlement: "Look for resources you’d lack based on your rolls."
        case .discard: "Check Build Costs and keep the cards you need for your next build."
        default: nil
        }
    }
}

struct GameHelpButton: View {
    let topic: GameHelpTopic
    let animates: Bool
    var onPaper = false
    private var restingColor: Color { onPaper ? GameTheme.felt : GameTheme.surface }
    private var cueColor: Color {
        onPaper ? Color(red: 0.62, green: 0.36, blue: 0.08) : GameTheme.accent
    }
    let open: () -> Void
    @Environment(\.helpPreferences) private var preferences
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var seen = true
    @State private var glow = false
    @Environment(\.panelHelp) private var panel
    @State private var requestedHelp = false
    @AccessibilityFocusState private var focused: Bool

    var body: some View {
        Button {
            seen = true
            requestedHelp = true
            if let lesson = topic.lesson { preferences?.markRead(lesson) }
            open()
        } label: {
            Text(Image(systemName: "info.circle"))
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(seen ? restingColor : cueColor)
                .shadow(color: GameTheme.accent.opacity(glow && !seen ? 0.72 : 0), radius: 5)
                .frame(width: 44, height: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Rules and tips for " + topic.title)
        .accessibilityValue(seen ? "" : "New tip available")
        .accessibilityIdentifier("uls.setupHelp.info")
        .accessibilityFocused($focused)
        .onChange(of: panel?.wrappedValue) { previous, current in
            guard requestedHelp, previous != nil, current == nil else { return }
            requestedHelp = false
            if previous == topic { focused = true }
        }
        .task(id: preferences == nil ? nil : topic.cueID) {
            seen = true
            glow = false
            guard let preferences, preferences.claimCue(topic.cueID) else { return }
            seen = false
            guard animates, !preferences.skipsAnimations, !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.75).repeatCount(2, autoreverses: true)) {
                glow = true
            }
        }
    }
}

struct GameHelpHeader: View {
    let title: String
    var isSetup = true
    let topic: GameHelpTopic
    let animates: Bool
    let settings: () -> Void
    let open: () -> Void

    var body: some View {
        ZStack(alignment: .leading) {
            Button("Settings", systemImage: "gearshape.fill", action: settings)
                .labelStyle(.iconOnly)
                .font(.system(size: 20, weight: .semibold))
                .frame(width: 44, height: 44)
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text(title)
                    .font(isSetup ? .headline.bold() : .subheadline.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.74)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier(isSetup ? "uls.setup.status" : "uls.turn.status")
                GameHelpButton(topic: topic, animates: animates, open: open)
            }
            .padding(.leading, 44)
            .padding(.trailing, 20)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .padding(.horizontal, 4)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(isSetup ? "uls.setup.topBar" : "uls.turn.topBar")
    }
}

struct GameHelpPanel: View {
    let topic: GameHelpTopic
    let playerColor: Color
    let opponentColor: Color
    let players: [GameInfoPlayerSummary]
    let order: [GameSetupPlacementModel.OrderEntry]
    let bank: GameBankTrayModel
    let developmentDeckCount: Int
    let openCosts: () -> Void
    let disable: (() -> Void)?
    let close: () -> Void
    @State private var expanded = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.52).ignoresSafeArea()
            VStack(spacing: 18) {
                ViewThatFits(in: .vertical) {
                    explanation.fixedSize(horizontal: false, vertical: true)
                    ScrollView { explanation }.scrollBounceBehavior(.basedOnSize)
                }
                GameHelpActions(close: close, disable: disable)
            }
            .buttonStyle(.plain)
            .foregroundStyle(GameTheme.felt)
            .padding([.horizontal, .top], 22)
            .padding(.bottom, disable == nil ? 22 : 10)
            .frame(maxWidth: 350)
            .background(GameTheme.surface, in: RoundedRectangle(cornerRadius: 16))
            .padding(20)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
            .accessibilityAction(.escape, close)
            .accessibilityIdentifier("uls.setupHelp.panel")
        }
    }

    @ViewBuilder private var explanation: some View {
        #if DEBUG
        if topic == .settlement && UserDefaults.standard.bool(forKey: "uls.debug.beginnerPreview") {
            BeginnerOpeningPreview(playerColor: playerColor, openCosts: openCosts, showsScoring: $expanded)
        } else {
            topicExplanation
        }
        #else
        topicExplanation
        #endif
    }

    private var topicExplanation: some View {
        VStack(spacing: 16) {
            Text(topic.title)
                .font(.title3.bold())
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            switch topic {
            case .development:
                EmptyView()
            case .settlement:
                SetupRollComparison()
            case .road:
                SetupRoadExample(playerColor: playerColor)
            case .secondSettlement:
                StartingResourcesExample(playerColor: playerColor)
            case .production:
                ProductionExample(playerColor: playerColor)
            case .bank:
                BankSupplyExample(bank: bank, deckCount: developmentDeckCount)
            case let .discard(hand, required):
                DiscardHelpExample(hand: hand, required: required)
            case .moveRobber:
                RobberHelpExample()
            case .steal:
                StealHelpExample()
            case .buildRoad:
                BuildRouteExample(playerColor: playerColor, opponentColor: opponentColor)
            case .buildSettlement:
                SettlementSpacingExample(playerColor: playerColor)
            case .buildCity:
                ProductionExample(playerColor: playerColor, showsPoints: true)
            case .playerTrade:
                PlayerTradeHelpExample(players: players)
            case let .bankTrade(give, receive, rate):
                BankTradeHelpExample(give: give, receive: receive, rate: rate)
            case let .score(shown, hidden, total):
                ScoreHelpExample(shown: shown, hidden: hidden, total: total)
            }
            balancedText(topic.text)
                .font(.body)
                .accessibilityIdentifier("uls.setupHelp.takeaway")
            if let strategy = topic.strategy {
                GameTableNote(title: "Quick strategy", symbol: "lightbulb.fill") {
                    Text(strategy)
                        .accessibilityIdentifier("uls.setupHelp.resourceNote")
                }
            }
            if topic == .development {
                ForEach(GameDevCardVisualKind.allCases) { kind in
                    Divider()
                    GameDevelopmentEffect(kind: kind, compact: true)
                }
            } else if case .score = topic {
                balancedText("You win when you have at least 10 VP\nand it’s your turn.")
                    .font(.subheadline.weight(.medium))
            } else if topic == .playerTrade {
                balancedText("You can send an offer to several players,\nbut only one trade goes through.")
                    .font(.subheadline.weight(.medium))
                    .accessibilityIdentifier("uls.setupHelp.offerRule")
            } else if case .bankTrade = topic {
                PortHelpDisclosure(expanded: $expanded)
            } else if topic == .buildRoad {
                balancedText("Another player’s settlement or city\nblocks your road at that corner.")
                    .font(.subheadline.weight(.medium))
                    .accessibilityIdentifier("uls.setupHelp.buildRule")
            } else if topic == .production {
                Text(ProductionExample.robberNote)
                    .font(.subheadline.weight(.medium))
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier("uls.setupHelp.resourceNote")
            } else if topic == .moveRobber {
                balancedText("You can then steal one random\nresource from a neighboring player.")
                    .font(.subheadline.weight(.medium))
            } else if topic == .bank {
                Text("Each filled segment represents about ⅓ of the starting supply.")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier("uls.setupHelp.supplyKey")
                Divider()
                DevPurchaseExample()
                VStack(spacing: 6) {
                    Text("Double-tap Dev Cards to buy a random hidden card.")
                        .font(.body)
                    balancedText("You can find all Dev card types\nand costs in Build Costs.")
                        .font(.subheadline)
                }
                .multilineTextAlignment(.center)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("uls.setupHelp.devInfo")
            }
            if topic == .settlement || topic == .secondSettlement {
                VStack(alignment: .leading, spacing: 4) {
                    Divider()
                    Button {
                        expanded.toggle()
                    } label: {
                        HStack {
                            Text("Snake order setup").font(.headline)
                            Spacer()
                            Image(systemName: expanded ? "chevron.up" : "chevron.down")
                                .font(.subheadline.bold())
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .accessibilityValue(expanded ? "Expanded" : "Collapsed")
                    .accessibilityIdentifier("uls.setupHelp.details")
                    if expanded {
                        Text("We shuffle the order for round 1,\nthen reverse it for round 2.")
                            .font(.subheadline)
                            .lineSpacing(2)
                            .accessibilityIdentifier("uls.setupHelp.order")
                        SetupOrderExample(order: order)
                            .padding(.top, 8)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private func balancedText(_ copy: String) -> some View {
        ViewThatFits(in: .horizontal) {
            Text(copy).fixedSize(horizontal: true, vertical: true)
            Text(copy.replacingOccurrences(of: "\n", with: " "))
        }
        .multilineTextAlignment(.center)
        .lineSpacing(2)
    }
}

struct GameTableNote<Content: View>: View {
    let title: LocalizedStringKey
    let symbol: String
    @ViewBuilder let content: Content

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(Color(red: 0.62, green: 0.36, blue: 0.08))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption.bold().smallCaps())
                    .tracking(0.8)
                    .foregroundStyle(GameTheme.noteHeading)
                    .accessibilityAddTraits(.isHeader)
                content
                    .font(.subheadline)
                    .foregroundStyle(GameTheme.felt)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(GameTheme.noteFill, in: RoundedRectangle(cornerRadius: 10))
    }
}

private struct BankSupplyExample: View {
    let bank: GameBankTrayModel
    let deckCount: Int

    var body: some View {
        HStack(spacing: 19) {
            HStack(spacing: 3) {
                ForEach(bank.chips) { chip in
                    pile(.resource(chip.resource), level: GamePublicPileLevel.resourceFilledSegments(remaining: chip.count))
                }
            }
            pile(.developmentBack, level: GamePublicPileLevel.devCardFilledSegments(remaining: deckCount), depth: 3)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Resource cards and the Dev deck show three-segment supply bars.")
        .accessibilityIdentifier("uls.setupHelp.piles")
    }

    private func pile(_ face: GameTabletopPortraitCardView.Face, level: Int, depth: Int = 1) -> some View {
        GameTabletopPortraitCardView(face: face, size: CGSize(width: 35, height: 48), stackDepth: depth)
            .overlay(alignment: .bottom) {
                HStack(spacing: 2) {
                    ForEach(0..<3) { index in
                        Rectangle()
                            .fill(index < level ? GameTheme.surface : .clear)
                            .frame(width: 6, height: 4)
                            .overlay(Rectangle().strokeBorder(GameTheme.surface, lineWidth: 0.75))
                    }
                }
                .padding(.bottom, 4)
            }
    }
}

private struct DevPurchaseExample: View {
    var body: some View {
        HStack(spacing: 14) {
            HStack(spacing: 4) {
                ForEach(ResourceV1.allCases.filter { CoreBuildCostsV1.developmentCard.count(for: $0) > 0 }, id: \.self) { resource in
                    GameTabletopPortraitCardView(face: .resource(resource), size: CGSize(width: 32, height: 43))
                }
            }
            Image(systemName: "arrow.right").font(.headline)
            GameTabletopPortraitCardView(face: .developmentBack, size: CGSize(width: 32, height: 43))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("One sheep, one wheat and one ore buy a Dev card.")
        .accessibilityIdentifier("uls.setupHelp.devPrice")
    }
}

private struct StartingResourcesExample: View {
    let playerColor: Color

    var body: some View {
        let radius: CGFloat = 28
        let width = sqrt(3) * radius
        HStack(spacing: 12) {
            ZStack {
                HelpResourceHex(resource: .wood, radius: radius)
                    .position(x: width / 2, y: radius)
                HelpResourceHex(resource: .brick, radius: radius)
                    .position(x: width * 1.5, y: radius)
                HelpResourceHex(resource: .wheat, radius: radius)
                    .position(x: width, y: radius * 2.5)
                GameTabletopPiecePropView(kind: .settlement, color: playerColor, isSelected: false)
                    .frame(width: 27, height: 27)
                    .position(x: width, y: radius * 1.5)
            }
            .frame(width: 2 * width, height: 3.5 * radius)
            Image(systemName: "arrow.right").font(.headline)
            HStack(spacing: 4) {
                ForEach([ResourceV1.wood, .brick, .wheat], id: \.self) { resource in
                    GameTabletopPortraitCardView(face: .resource(resource), size: CGSize(width: 31, height: 41))
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("For example, settling here gives you one wood, one brick and one wheat.")
        .accessibilityIdentifier("uls.setupHelp.startingCards")
    }

}

private struct HelpResourceHex: View {
    let resource: ResourceV1
    let radius: CGFloat
    var showsStamp = true

    var body: some View {
        let hex = Path { path in
            for i in 0..<6 {
                let angle = CGFloat(i) * .pi / 3 - .pi / 6
                let point = CGPoint(x: radius * (1 + cos(angle)), y: radius * (1 + sin(angle)))
                if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
            path.closeSubpath()
        }
        return ZStack {
            hex.fill(Color(uiColor: GameBoardPalette.resourceFill(for: resource)))
            hex.stroke(GameTheme.surface, lineWidth: 1.5)
            if showsStamp {
                GameTabletopResourceStampView(resource: resource, size: CGSize(width: 25, height: 25),
                                              usesMiniatureAsset: false)
            }
        }
        .frame(width: radius * 2, height: radius * 2)
    }
}

private struct DiscardHelpExample: View {
    let hand: [ResourceV1]
    let required: Int

    var body: some View {
        HStack(spacing: 12) {
            VStack(spacing: 8) {
                HStack(spacing: -18) {
                    ForEach(hand.prefix(10).indices, id: \.self) { index in
                        GameTabletopPortraitCardView(face: .resource(hand[index]), size: CGSize(width: 28, height: 39))
                    }
                }
                Text("\(hand.count) in hand")
            }
            Image(systemName: "arrow.right").offset(y: -13)
            VStack(spacing: 8) {
                HStack(spacing: -15) {
                    ForEach(0..<min(required, 5), id: \.self) { _ in
                        HiddenResourceExample().frame(width: 28, height: 39)
                    }
                }
                Text("Discard \(required)")
            }
        }
        .font(.subheadline.weight(.semibold))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(hand.count) resource cards in hand. Discard \(required).")
        .accessibilityIdentifier("uls.setupHelp.discard")
    }
}

private struct RobberHelpExample: View {
    var body: some View {
        HStack(spacing: 18) {
            HelpResourceHex(resource: .wheat, radius: 40, showsStamp: false)
                .overlay { RobberIdentityMark().frame(width: 34, height: 62) }
            Image(systemName: "arrow.right").font(.headline)
            GameTabletopPortraitCardView(face: .resource(.wheat), size: CGSize(width: 39, height: 52))
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: "nosign")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Color(red: 0.66, green: 0.15, blue: 0.10))
                        .background(GameTheme.surface, in: Circle())
                        .offset(x: 10, y: 7)
                }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("The robber blocks this wheat tile, so it gives no wheat.")
        .accessibilityIdentifier("uls.setupHelp.robber")
    }
}

private struct HiddenResourceExample: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 5)
            .fill(GamePhysicalTurnPalette.nameTileFill)
            .overlay {
                RoundedRectangle(cornerRadius: 3)
                    .strokeBorder(GamePhysicalTurnPalette.detailInk.opacity(0.6), lineWidth: 1)
                    .padding(2)
                RobberIdentityMark().padding(7)
            }
            .shadow(color: .black.opacity(0.18), radius: 1, y: 1)
    }
}

private struct StealHelpExample: View {
    var body: some View {
        ZStack {
            ForEach(-2...2, id: \.self) { index in
                HiddenResourceExample()
                    .frame(width: 48, height: 64)
                    .rotationEffect(.degrees(Double(index) * 8))
                    .offset(x: CGFloat(index) * 29, y: index == 0 ? -10 : CGFloat(abs(index)) * 5)
                    .zIndex(index == 0 ? 1 : 0)
            }
        }
        .frame(width: 180, height: 100)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("One card drawn from a face-down hand.")
        .accessibilityIdentifier("uls.setupHelp.steal")
    }
}

private struct BuildRouteExample: View {
    let playerColor: Color
    let opponentColor: Color

    var body: some View {
        HStack(spacing: 24) {
            route(blocked: false)
            route(blocked: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("You can extend a road past your own settlement, but not past another player’s settlement.")
        .accessibilityIdentifier("uls.setupHelp.buildRoad")
    }

    private func route(blocked: Bool) -> some View {
        VStack(spacing: 6) {
            RoadCornerExample(color: playerColor, edge: 56, extending: !blocked,
                              cornerColor: blocked ? opponentColor : playerColor)
            Text(blocked ? "Blocked" : "Open")
                .font(.subheadline.weight(.semibold))
        }
    }
}

private struct SettlementSpacingExample: View {
    let playerColor: Color

    var body: some View {
        RoadCornerExample(color: playerColor, edge: 86, extending: false, cornerColor: nil)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Two settlements connected by two roads with one empty corner between them.")
            .accessibilityIdentifier("uls.setupHelp.buildSettlement")
    }
}

// Two adjoining hex edges. The middle corner is either occupied or left open for the distance example.
private struct RoadCornerExample: View {
    let color: Color
    let edge: CGFloat
    let extending: Bool
    let cornerColor: Color?

    var body: some View {
        let run = edge * sqrt(3) / 2
        let center = run + (cornerColor == nil ? 22 : 10)
        let top: CGFloat = cornerColor == nil ? 10 : 23
        let bottom = top + edge / 2
        ZStack {
            road(angle: -30).position(x: center - run / 2, y: (top + bottom) / 2)
            if let cornerColor {
                if extending {
                    Path { path in
                        path.move(to: CGPoint(x: center, y: top))
                        path.addLine(to: CGPoint(x: center + run, y: bottom))
                    }
                    .stroke(color, style: StrokeStyle(lineWidth: 5, lineCap: .round, dash: [5, 7]))
                }
                settlement(cornerColor).position(x: center, y: top)
            } else {
                road(angle: 30).position(x: center + run / 2, y: (top + bottom) / 2)
                Circle().fill(GameTheme.surface).overlay(Circle().strokeBorder(GameTheme.felt, lineWidth: 2))
                    .frame(width: 16, height: 16).position(x: center, y: top)
                settlement(color).position(x: center - run, y: bottom)
                settlement(color).position(x: center + run, y: bottom)
            }
        }
        .frame(width: center * 2, height: bottom + (cornerColor == nil ? 20 : 8))
    }

    private func road(angle: Double) -> some View {
        GameTabletopPiecePropView(kind: .road, color: color, isSelected: false)
            .frame(width: edge / 0.76, height: 42)
            .rotationEffect(.degrees(angle))
    }

    private func settlement(_ tint: Color) -> some View {
        GameTabletopPiecePropView(kind: .settlement, color: tint, isSelected: false)
            .frame(width: 39, height: 38)
    }
}

struct ProductionExample: View {
    static let robberNote = "You can’t collect from the robber’s tile."
    let playerColor: Color
    var showsPoints = false

    var body: some View {
        HStack(spacing: 24) {
            VStack(spacing: 8) {
                payout(.settlement, cards: 1)
                if showsPoints { Text("1 VP") }
            }
            VStack(spacing: 8) {
                payout(.city, cards: 2)
                if showsPoints { Text("2 VP") }
            }
        }
        .font(.subheadline.weight(.semibold))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(showsPoints
            ? "A settlement is worth one VP and earns one card. A city is worth two VP and earns two cards."
            : "Each settlement earns one card. Each city earns two cards.")
        .accessibilityIdentifier("uls.setupHelp.production")
    }

    private func payout(_ piece: GameTabletopPiecePropView.Kind, cards: Int) -> some View {
        HStack(spacing: 6) {
            GameTabletopPiecePropView(kind: piece, color: playerColor, isSelected: false)
                .frame(width: cards == 2 ? 48 : 36, height: 34)
            Image(systemName: "arrow.right").font(.subheadline.weight(.semibold))
            HStack(spacing: 3) {
                ForEach(0..<cards, id: \.self) { _ in
                    GameTabletopPortraitCardView(face: .resource(.wheat), size: CGSize(width: 29, height: 39))
                }
            }
        }
    }
}

private struct SetupRollComparison: View {
    var body: some View {
        HStack(spacing: 16) {
            example(6)
            example(3)
        }
        .frame(maxWidth: 226)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("With two dice, 5 of 36 outcomes give you a 6, and 2 of 36 give you a 3.")
        .accessibilityIdentifier("uls.setupHelp.odds")
    }

    private func example(_ number: Int) -> some View {
        let dots = GameBoardScene.numberTokenPipCount(for: number)
        let ink = number == 6 ? Color(red: 0.65, green: 0.18, blue: 0.14) : Color(uiColor: GameBoardPalette.ink)
        return VStack(spacing: 6) {
            token(number, dots: dots, ink: ink)
            Text("\(dots) in 36")
                .font(.subheadline.weight(.semibold))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    private func token(_ number: Int, dots: Int, ink: Color) -> some View {
        ZStack {
            Circle()
                .fill(Color(uiColor: GameBoardPalette.tokenFill))
                .overlay(Circle().strokeBorder(Color(uiColor: GameBoardPalette.tokenStroke), lineWidth: 1.3))
            Text("\(number)")
                .font(Font(GameBoardScene.numberTokenFont(ofSize: 30)))
                .offset(y: -5)
            HStack(spacing: 2) {
                ForEach(0..<dots, id: \.self) { _ in Circle().frame(width: 3.5, height: 3.5) }
            }
            .offset(y: 14)
        }
        .foregroundStyle(ink)
        .frame(width: 54, height: 54)
    }
}

private struct SetupRoadExample: View {
    let playerColor: Color

    var body: some View {
        // Two adjacent edges of a point-up hex. Only the first road is placed.
        let edge: CGFloat = 78
        let run = edge * sqrt(3) / 2
        let rise = edge / 2
        let ink = GameTheme.felt.opacity(0.65)
        ZStack {
            Path { path in
                path.move(to: CGPoint(x: run + 22, y: 12))
                path.addLine(to: CGPoint(x: 2 * run + 6, y: 12 + rise - 9))
            }
            .stroke(ink, style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [5, 6]))

            GameTabletopPiecePropView(kind: .road, color: playerColor, isSelected: false)
                .frame(width: edge / 0.76, height: 46)
                .rotationEffect(.degrees(-30))
                .position(x: 22 + run / 2, y: 12 + rise / 2)
            GameTabletopPiecePropView(kind: .settlement, color: playerColor, isSelected: false)
                .frame(width: 40, height: 40)
                .position(x: 22, y: 12 + rise)

            let outline = Path(GamePieceGeometry.structurePath(kind: .settlement, radius: 23.6))
                .applying(CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 2 * run + 22, ty: 12 + rise))
            outline.fill(playerColor.opacity(0.1))
            outline.stroke(ink, style: StrokeStyle(lineWidth: 2, lineJoin: .round))
        }
        .frame(width: 2 * run + 44, height: rise + 34)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Your first road starts at your settlement. The dashed line shows where you could extend it later.")
        .accessibilityIdentifier("uls.setupHelp.roadExample")
    }
}

private struct SetupOrderExample: View {
    let order: [GameSetupPlacementModel.OrderEntry]

    var body: some View {
        let split = order.count / 2
        VStack(spacing: 8) {
            round("Round 1", entries: order.prefix(split))
            round("Round 2", entries: order.dropFirst(split))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Snake order setup. " + order.map(\.displayName).joined(separator: ", "))
        .accessibilityIdentifier("uls.setupHelp.sequence")
    }

    private func round(_ title: String, entries: ArraySlice<GameSetupPlacementModel.OrderEntry>) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack { Text(title); Spacer(); players(entries) }
            VStack(alignment: .leading, spacing: 6) { Text(title); players(entries) }
        }
        .font(.subheadline.weight(.medium))
    }

    private func players(_ entries: ArraySlice<GameSetupPlacementModel.OrderEntry>) -> some View {
        HStack(spacing: 8) {
            ForEach(entries) { entry in
                if entry.id != entries.first?.id {
                    Image(systemName: "arrow.right").font(.system(size: 12)).foregroundStyle(.secondary)
                }
                let tint = entry.playerTint
                Circle()
                    .fill(Color(red: tint.red, green: tint.green, blue: tint.blue))
                    .overlay(Circle().strokeBorder(GameTheme.felt.opacity(0.25)))
                    .frame(width: 26, height: 26)
                    .overlay {
                        Text(entry.displayName.prefix(1).uppercased())
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(tint.green > 0.6 ? GameTheme.felt : Color.white)
                    }
            }
        }
        .fixedSize()
    }
}

struct GameHelpActions: View {
    let close: () -> Void
    let disable: (() -> Void)?
    var isDraw = false

    var body: some View {
        VStack(spacing: 4) {
            Button(action: close) {
                Text(disable == nil ? "Done" : "Got it")
                    .font(.headline)
                    .foregroundStyle(GameTheme.surface)
                    .frame(maxWidth: .infinity, minHeight: 46)
                    .background(GameTheme.felt, in: RoundedRectangle(cornerRadius: 9))
            }
            .accessibilityIdentifier(isDraw ? "uls.tutorial.devTiming.dismiss" : "uls.setupHelp.close")
            if let disable {
                Button("Turn off tips", action: disable)
                    .font(.subheadline.weight(.medium))
                    .frame(minHeight: 44)
                    .accessibilityIdentifier(isDraw ? "uls.tutorial.devTiming.disableTutorials" : "uls.setupHelp.disable")
            }
        }
        .buttonStyle(.plain)
    }
}

#if DEBUG
private struct BeginnerOpeningPreview: View {
    let playerColor: Color
    let openCosts: () -> Void
    @Binding var showsScoring: Bool

    var body: some View {
        VStack(spacing: 12) {
            Text("Reach 10 Victory Points")
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
            Text("Win on your turn with 10 VP. Collect resources and trade to build settlements and cities.")
            HStack(alignment: .top, spacing: 16) {
                piece(.settlement, "Settlement", "1 VP")
                piece(.city, "City", "2 VP total")
            }
            Button { showsScoring.toggle() } label: {
                Label("Other ways to score", systemImage: showsScoring ? "chevron.up" : "chevron.down")
                    .font(.subheadline.weight(.semibold))
                    .frame(minHeight: 44)
            }
            .accessibilityValue(showsScoring ? "Expanded" : "Collapsed")
            .accessibilityIdentifier("uls.beginner.scoring")
            if showsScoring {
                HStack {
                    GameTabletopPortraitCardView(face: .ownedDevelopment(.victoryPoint),
                                                 size: CGSize(width: 30, height: 42))
                        .accessibilityHidden(true)
                    Text("Longest Road and Largest Army earn 2 VP each. Each Victory Point card adds 1 VP.")
                        .font(.subheadline)
                }
            }
            Divider()
            Text("Your first settlement").font(.headline).accessibilityAddTraits(.isHeader)
            SetupRollComparison()
            Text("More dots mean better odds. Pick a corner near resources you’ll need for your next build.")
            Button(action: openCosts) {
                Label("Check Build Costs", systemImage: "list.bullet.rectangle")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(GameTheme.felt.opacity(0.08), in: RoundedRectangle(cornerRadius: 9))
            }
            .accessibilityIdentifier("uls.beginner.costs")
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func piece(_ kind: GameTabletopPiecePropView.Kind, _ name: String, _ points: String) -> some View {
        VStack(spacing: 3) {
            GameTabletopPiecePropView(kind: kind, color: playerColor, isSelected: false)
                .frame(width: 52, height: 44)
                .accessibilityHidden(true)
            Text(name).font(.subheadline)
            Text(points).font(.headline)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
#endif
