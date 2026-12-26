#if DEBUG
import SwiftUI
import ULS_CoreGame

enum SetupHelpPreviewTopic: Hashable {
    case settlement, road, secondSettlement, production, bank

    init?(model: GameSetupPlacementModel) {
        guard model.isLocalPlayerActive else { return nil }
        switch (model.pairNumber, model.piece) {
        case (1, .settlement): self = .settlement
        case (1, .road): self = .road
        case (2, .settlement): self = .secondSettlement
        default: return nil
        }
    }

    var title: String {
        switch self {
        case .settlement: "Your first settlement"
        case .road: "Your first road"
        case .secondSettlement: "Your second settlement"
        case .production: "Collecting resources"
        case .bank: "Bank and Development Cards"
        }
    }
    var text: String {
        switch self {
        case .settlement:
            "More dots mean better odds.\nLook for resources you’ll need!"
        case .road:
            "Build toward your next settlement."
        case .secondSettlement:
            "You start with one card from each resource tile touching this settlement."
        case .production:
            "You collect resources whenever\nanyone rolls one of your numbers."
        case .bank:
            "Tap the Bank to see how many\nresource and Dev cards are left."
        }
    }
}

struct PreviewHelpButton: View {
    let topic: SetupHelpPreviewTopic
    let animates: Bool
    let open: () -> Void
    @State private var seen = false
    @State private var glow = false

    var body: some View {
        Button {
            seen = true
            open()
        } label: {
            Text(Image(systemName: "info.circle"))
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(seen ? GameTheme.surface : GameTheme.accent)
                .shadow(color: GameTheme.accent.opacity(glow && !seen ? 0.72 : 0), radius: 5)
                .frame(width: 44, height: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Rules and tips for " + topic.title)
        .accessibilityValue(seen ? "" : "New tip available")
        .accessibilityIdentifier("uls.setupHelp.info")
        .task {
            guard animates, !seen else { return }
            withAnimation(.easeInOut(duration: 0.75).repeatCount(2, autoreverses: true)) {
                glow = true
            }
        }
    }
}

struct SetupHelpPreviewHeader: View {
    let model: GameSetupPlacementModel
    let topic: SetupHelpPreviewTopic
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
                Text(model.title)
                    .font(.headline.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.74)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("uls.setup.status")
                PreviewHelpButton(topic: topic, animates: animates, open: open)
            }
            .padding(.leading, 44)
            .padding(.trailing, 20)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .padding(.horizontal, 4)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.setup.topBar")
    }
}

struct SetupHelpPreviewPanel: View {
    let topic: SetupHelpPreviewTopic
    let playerColor: Color
    let order: [GameSetupPlacementModel.OrderEntry]
    let bank: GameBankTrayModel
    let developmentDeckCount: Int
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
                Button(action: close) {
                    Text("Done")
                        .font(.headline)
                        .foregroundStyle(GameTheme.surface)
                        .frame(maxWidth: .infinity, minHeight: 46)
                        .background(GameTheme.felt, in: RoundedRectangle(cornerRadius: 9))
                }
                .accessibilityIdentifier("uls.setupHelp.close")
            }
            .buttonStyle(.plain)
            .foregroundStyle(GameTheme.felt)
            .padding(22)
            .frame(maxWidth: 350)
            .background(GameTheme.surface, in: RoundedRectangle(cornerRadius: 16))
            .padding(20)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
            .accessibilityIdentifier("uls.setupHelp.panel")
        }
    }

    private var explanation: some View {
        VStack(spacing: 16) {
            Text(topic.title)
                .font(.title3.bold())
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            switch topic {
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
            }
            Group {
                if topic == .production || topic == .bank {
                    balancedText(topic.text)
                } else {
                    Text(topic.text)
                        .multilineTextAlignment(.center)
                        .lineSpacing(2)
                }
            }
            .font(.body)
            .accessibilityIdentifier("uls.setupHelp.takeaway")
            if topic == .production {
                Text("You can’t collect from the robber’s tile.")
                    .font(.subheadline.weight(.medium))
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier("uls.setupHelp.resourceNote")
            } else if topic == .secondSettlement {
                QuickStrategyNote()
            } else if topic == .bank {
                Text("Each dot is about ⅓ of the starting supply.")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier("uls.setupHelp.supplyKey")
                Divider()
                DevPurchaseExample()
                VStack(spacing: 6) {
                    Text("Tap Dev Cards to buy one.")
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

private struct QuickStrategyNote: View {
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lightbulb.fill")
                .font(.title3)
                .foregroundStyle(Color(red: 0.62, green: 0.36, blue: 0.08))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text("Quick strategy")
                    .font(.caption.bold().smallCaps())
                    .tracking(0.8)
                    .foregroundStyle(Color(red: 0.42, green: 0.25, blue: 0.07))
                Text("Look for resources you’d lack based on your rolls.")
                    .font(.subheadline)
                    .accessibilityIdentifier("uls.setupHelp.resourceNote")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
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
        .accessibilityLabel("The resource cards and the Dev deck both show supply dots.")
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
                tile(.wood, radius: radius)
                    .position(x: width / 2, y: radius)
                tile(.brick, radius: radius)
                    .position(x: width * 1.5, y: radius)
                tile(.wheat, radius: radius)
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

    private func tile(_ resource: ResourceV1, radius: CGFloat) -> some View {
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
            GameTabletopResourceStampView(resource: resource, size: CGSize(width: 25, height: 25),
                                          usesMiniatureAsset: false)
        }
        .frame(width: radius * 2, height: radius * 2)
    }
}

private struct ProductionExample: View {
    let playerColor: Color

    var body: some View {
        HStack(spacing: 24) {
            payout(.settlement, cards: 1)
            payout(.city, cards: 2)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Each settlement earns one card. Each city earns two cards.")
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
#endif
