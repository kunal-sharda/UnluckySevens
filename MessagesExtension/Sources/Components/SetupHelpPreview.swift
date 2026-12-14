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
            "The dots under each number show how likely it is to roll. Each dot represents one of the 36 possible dice outcomes, so more dots mean a higher chance.\n\nIf this is new to you, consider both the roll probability and the value of the resource when choosing where to settle."
        case .road:
            "Your first road has to connect to your first settlement. If you’re new to the game, consider where you’d like to place your next settlement before deciding which direction to go."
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
                        Text("Each player gets to place two settlements and two roads. Once everyone has placed their first settlement and road, the order reverses, so the last player gets to go twice in a row!")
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
#endif
