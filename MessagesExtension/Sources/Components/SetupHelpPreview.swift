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
            "More dots mean a number is more likely to roll. When choosing where to settle, consider the odds and which resources you’ll need."
        case .road:
            "Your first road starts at your first settlement. Think about where you’d like to settle next before you choose a direction."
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
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                GameTabletopPiecePropView(kind: topic == .road ? .road : .settlement,
                                          color: playerColor, isSelected: false)
                    .frame(width: topic == .road ? 39 : 31, height: 32)
                    .rotationEffect(.degrees(topic == .road ? -30 : 0))
                Text(topic.title).font(.title2.bold()).accessibilityAddTraits(.isHeader)
            }
            Text(topic.text).font(.body).lineSpacing(2)
            if topic == .settlement {
                SetupRollComparison()
                VStack(alignment: .leading, spacing: 4) {
                    Divider()
                    Button {
                        expanded.toggle()
                    } label: {
                        HStack {
                            Text("Setup").font(.headline)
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
                        Text("Everyone places two settlements and two roads. The order reverses after the first round, so the last player goes twice in a row!")
                            .font(.body).lineSpacing(2)
                            .accessibilityIdentifier("uls.setupHelp.order")
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

private struct SetupRollComparison: View {
    var body: some View {
        HStack(spacing: 0) {
            example(6)
            Divider().frame(height: 32)
            example(3)
        }
        .padding(.vertical, 3)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("With two dice, 5 of 36 outcomes give you a 6, and 2 of 36 give you a 3.")
        .accessibilityIdentifier("uls.setupHelp.odds")
    }

    private func example(_ number: Int) -> some View {
        let dots = GameBoardScene.numberTokenPipCount(for: number)
        let ink = number == 6 ? Color(red: 0.65, green: 0.18, blue: 0.14) : Color(uiColor: GameBoardPalette.ink)
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                token(number, dots: dots, ink: ink)
                odds(dots).fixedSize()
            }
            VStack(spacing: 5) {
                token(number, dots: dots, ink: ink)
                odds(dots)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func odds(_ dots: Int) -> some View {
        Text("\(dots) in 36").font(.subheadline.weight(.semibold))
    }

    private func token(_ number: Int, dots: Int, ink: Color) -> some View {
        ZStack {
            Circle()
                .fill(Color(uiColor: GameBoardPalette.tokenFill))
                .overlay(Circle().strokeBorder(Color(uiColor: GameBoardPalette.tokenStroke), lineWidth: 1.3))
            Text("\(number)")
                .font(.system(size: 26, weight: .bold, design: .serif))
                .offset(y: -4)
            HStack(spacing: 1.5) {
                ForEach(0..<dots, id: \.self) { _ in Circle().frame(width: 3, height: 3) }
            }
            .offset(y: 12)
        }
        .foregroundStyle(ink)
        .frame(width: 46, height: 46)
    }
}
#endif
