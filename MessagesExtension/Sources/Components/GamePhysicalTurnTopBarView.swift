import SwiftUI

private enum TurnHeadingCenter: AlignmentID {
    static func defaultValue(in context: ViewDimensions) -> CGFloat { context[VerticalAlignment.center] }
}

struct GamePhysicalTurnTopBarView: View {
    let title: String
    let subtitle: String
    let discardInstruction: String?
    let promptText: String?
    let onSettingsTap: () -> Void
    let onEndTurn: (() -> Void)?
    let emphasizesEndTurn: Bool
    let reminder: EndTurnReminder
    let animatesReminder: Bool
    @State private var elapsedReminder: EndTurnReminder = .off
    private var highlightsEndTurn: Bool {
        reminder == .immediate || (reminder != .off && elapsedReminder == reminder)
    }
    let limitsPromptSize: Bool
    let help: GameHelpButton?

    init(
        title: String,
        subtitle: String,
        discardInstruction: String? = nil,
        promptText: String? = nil,
        onSettingsTap: @escaping () -> Void,
        onEndTurn: (() -> Void)? = nil,
        emphasizesEndTurn: Bool = false,
        reminder: EndTurnReminder = .off,
        animatesReminder: Bool = true,
        limitsPromptSize: Bool = false,
        help: GameHelpButton? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.discardInstruction = discardInstruction
        self.promptText = promptText
        self.onSettingsTap = onSettingsTap
        self.onEndTurn = onEndTurn
        self.emphasizesEndTurn = emphasizesEndTurn
        self.reminder = reminder
        self.animatesReminder = animatesReminder
        self.limitsPromptSize = limitsPromptSize
        self.help = help
    }

    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 4) {
                iconButton(title: "Settings", systemImage: "gearshape.fill",
                           action: onSettingsTap)
                    .accessibilityIdentifier("uls.tabletop.settings")
            }
            // Help already occupies trailing space beside the heading.
            // Keep the leading reserve and let End Turn use its intrinsic width there.
            .frame(width: emphasizesEndTurn ? 92 : nil, alignment: .leading)

            HStack(alignment: VerticalAlignment(TurnHeadingCenter.self), spacing: 5) {
                status
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(promptText ?? "\(title), \(discardInstruction ?? subtitle)")
                    .accessibilityIdentifier("uls.turn.status")
                if let help {
                    help.id(help.topic).buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 44)

            if let onEndTurn {
                Button(action: onEndTurn) {
                    Text("End Turn")
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                        .padding(.horizontal, emphasizesEndTurn ? 6 : 0)
                        .frame(minWidth: 58, minHeight: 34)
                        .background {
                            if emphasizesEndTurn {
                                RoundedRectangle(cornerRadius: 9)
                                    .fill(Color(red: 0.57, green: 0.24, blue: 0.22))
                            }
                        }
                        .overlay {
                            if highlightsEndTurn {
                                let ring = RoundedRectangle(cornerRadius: 9)
                                    .strokeBorder(GamePhysicalTurnPalette.primaryText, lineWidth: 2)
                                if animatesReminder {
                                    ring.phaseAnimator([false, true]) { shape, bright in
                                        shape.opacity(bright ? 1 : 0.22)
                                    } animation: { _ in .easeInOut(duration: 1.15) }
                                } else {
                                    ring
                                }
                            }
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint("Opens end-turn confirmation")
                .accessibilityValue(highlightsEndTurn ? "Ready to end turn" : "")
                .task(id: reminder) {
                    elapsedReminder = .off
                    guard case .afterIdle = reminder else { return }
                    do {
                        try await Task.sleep(for: EndTurnReminder.delay)
                        try Task.checkCancellation()
                        elapsedReminder = reminder
                    } catch { return }
                }
                .accessibilityIdentifier("uls.turnObject.endTurn")
                .frame(minWidth: emphasizesEndTurn && help == nil ? 92 : nil, alignment: .trailing)
                .layoutPriority(1)
            } else if help == nil {
                Color.clear.frame(width: 44, height: 44)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, 4)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.turn.topBar")
    }

    @ViewBuilder
    private var status: some View {
        if let promptText {
            GamePhysicalTurnPromptView(text: promptText)
                .dynamicTypeSize(...(limitsPromptSize ? DynamicTypeSize.large : .accessibility5))
        } else if title != "Your turn" {
            VStack(spacing: 1) {
                Text(title)
                    .alignmentGuide(VerticalAlignment(TurnHeadingCenter.self)) { $0[VerticalAlignment.center] }
                if let discardInstruction {
                    Text(discardInstruction).font(.caption.bold())
                } else if subtitle.hasPrefix("Roll: ") {
                    Text(subtitle).font(.caption.bold()).monospacedDigit()
                }
            }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
                .multilineTextAlignment(.center)
                .dynamicTypeSize(...(discardInstruction == nil ? DynamicTypeSize.accessibility5 : .xLarge))
        } else if rollValues.count >= 2 {
            HStack(spacing: 3) {
                die(rollValues[0])
                die(rollValues[1])
            }
        } else {
            Text(subtitle)
                .font(.footnote)
                .foregroundStyle(GamePhysicalTurnPalette.secondaryText)
        }
    }

    private func iconButton(
        title: String,
        systemImage: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(title, systemImage: systemImage, action: action)
            .labelStyle(.iconOnly)
            .font(.system(size: 20, weight: .semibold))
            .foregroundStyle(GamePhysicalTurnPalette.primaryText)
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
            .buttonStyle(.plain)

    }

    private var rollValues: [Int] {
        subtitle
            .split(whereSeparator: { !$0.isNumber })
            .compactMap { Int($0) }
    }

    private func die(_ value: Int) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5)
                .fill(GamePhysicalTurnPalette.primaryText)

            ForEach(Array(GameDiePipLayout.positions(for: value).enumerated()), id: \.offset) { _, position in
                Circle()
                    .fill(GamePhysicalTurnPalette.cardCountInk)
                    .frame(width: 3.5, height: 3.5)
                    .position(x: position.x * 23, y: position.y * 23)
            }
        }
        .frame(width: 23, height: 23)
        .overlay {
            RoundedRectangle(cornerRadius: 5)
                .stroke(.black.opacity(0.30), lineWidth: 1)
        }
        .accessibilityHidden(true)
    }
}

struct GamePhysicalTurnPromptView: View {
    let text: String

    var body: some View {
        VStack(spacing: 4) {
            Text(text)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                .lineLimit(2)
                .minimumScaleFactor(0.74)
                .multilineTextAlignment(.center)

            Capsule()
                .fill(GamePhysicalTurnPalette.selectedKeyline)
                .frame(width: 22, height: 2)
                .accessibilityHidden(true)
        }
    }
}
