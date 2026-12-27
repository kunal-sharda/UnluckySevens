#if DEBUG
import SwiftUI
import ULS_CoreGame

/// Keep the help control in the panel, above the scrim that covers the normal turn heading.
struct TradeHelpHeading: ViewModifier {
    @Environment(\.panelHelpPreview) private var help
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let topic: SetupHelpPreviewTopic

    init(topic: SetupHelpPreviewTopic) {
        self.topic = topic
    }

    init(quote: GameTradeMaritimeOption?) {
        if let quote, let give = quote.give.first(where: { $0.count > 0 }),
           let receive = quote.receive.first(where: { $0.count > 0 }) {
            topic = .bankTrade(give: give.resource, receive: receive.resource, rate: quote.ratio)
        } else {
            // Show a standard exchange example when there is no current quote.
            topic = .bankTrade(give: .wood, receive: .brick, rate: 4)
        }
    }

    func body(content: Content) -> some View {
        if let help {
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                content.lineLimit(1).minimumScaleFactor(0.8)
                PreviewHelpButton(topic: topic, animates: !reduceMotion) {
                    help.wrappedValue = topic
                }
                .buttonStyle(.plain)
            }
            .padding(.leading, 24)
            .padding(.horizontal, 42)
        } else {
            content
        }
    }
}

struct PlayerTradeHelpExample: View {
    let players: [GameInfoPlayerSummary]

    var body: some View {
        let others = players.filter { !$0.isCurrentPlayer }
        HStack(alignment: .top, spacing: 6) {
            if let first = others.first {
                seat(first)
                exchange
            }
            if let active = players.first(where: \.isCurrentPlayer) {
                seat(active)
            }
            if others.count > 1 {
                exchange
                seat(others[1])
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("The active player can trade with anyone at the table.")
        .accessibilityIdentifier("uls.setupHelp.tradePlayers")
    }

    private var exchange: some View {
        Image(systemName: "arrow.left.arrow.right")
            .font(.body.weight(.semibold))
            .frame(height: 54)
    }

    private func seat(_ player: GameInfoPlayerSummary) -> some View {
        VStack(spacing: 5) {
            GamePlayerAvatarView(player: player, size: 42)
                .overlay {
                    let tint = player.playerTint
                    if min(tint.red, tint.green, tint.blue) > 0.7 {
                        Circle().stroke(GameTheme.felt.opacity(0.62), lineWidth: 1.25)
                    }
                }
                .frame(width: 54, height: 54)
                .overlay {
                    if player.isCurrentPlayer {
                        Circle().strokeBorder(GamePhysicalTurnPalette.selectedKeyline, lineWidth: 3)
                    }
                }
            Text(player.isLocalPlayer ? "You" : player.displayName)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .frame(maxWidth: 80)
    }
}

struct BankTradeHelpExample: View {
    let give: ResourceV1
    let receive: ResourceV1
    let rate: Int

    var body: some View {
        HStack(spacing: 16) {
            HStack(spacing: -12) {
                ForEach(0..<rate, id: \.self) { _ in
                    GameTabletopPortraitCardView(face: .resource(give), size: CGSize(width: 42, height: 56))
                }
            }
            Image(systemName: "arrow.right").font(.headline)
            GameTabletopPortraitCardView(face: .resource(receive), size: CGSize(width: 42, height: 56))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Trade \(rate) \(give.rawValue) for one \(receive.rawValue).")
        .accessibilityIdentifier("uls.setupHelp.tradeBank")
    }
}

struct PortHelpDisclosure: View {
    @Binding var expanded: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Divider()
            Button {
                expanded.toggle()
            } label: {
                HStack {
                    Text("How ports work").font(.headline)
                    Spacer()
                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .font(.subheadline.bold())
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .accessibilityValue(expanded ? "Expanded" : "Collapsed")
            .accessibilityIdentifier("uls.setupHelp.ports")
            if expanded {
                Text("A settlement or city on a port gets you a better rate.")
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 12) {
                    GameMerchantShipPropView(isSelected: false)
                        .frame(width: 40, height: 38)
                    Text("3:1").font(.headline)
                    Text("Three of any one resource")
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("uls.setupHelp.portAny")
                HStack(spacing: 12) {
                    GameTabletopResourceStampView(resource: .brick, size: CGSize(width: 26, height: 26),
                                                  usesMiniatureAsset: false)
                        .frame(width: 34, height: 34)
                        .background(Color(uiColor: GameBoardPalette.resourceFill(for: .brick)),
                                    in: RoundedRectangle(cornerRadius: 6))
                        .frame(width: 40, height: 38)
                    Text("2:1").font(.headline)
                    Text("Two of the resource shown")
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("uls.setupHelp.portSpecific")
            }
        }
        .font(.subheadline)
    }
}
#endif
