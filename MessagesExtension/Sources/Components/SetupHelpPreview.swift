#if DEBUG
import SwiftUI

enum SetupHelpPreviewTopic: Hashable {
    case settlement, road

    init?(model: GameSetupPlacementModel) {
        guard model.pairNumber == 1, model.isLocalPlayerActive else { return nil }
        switch model.piece {
        case .settlement: self = .settlement
        case .road: self = .road
        case .done: return nil
        }
    }

    var title: String { self == .settlement ? "Your first settlement" : "Your first road" }
    var text: String {
        switch self {
        case .settlement:
            "More dots mean better odds.\nLook for resources you’ll need!"
        case .road:
            "Build toward your next settlement."
        }
    }
}

struct SetupHelpPreviewHeader: View {
    let model: GameSetupPlacementModel
    let topic: SetupHelpPreviewTopic
    let animates: Bool
    let settings: () -> Void
    let open: () -> Void
    @State private var seen = false
    @State private var glow = false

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
            }
            Text(topic.text)
                .font(.body)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .accessibilityIdentifier("uls.setupHelp.takeaway")
            if topic == .settlement {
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
