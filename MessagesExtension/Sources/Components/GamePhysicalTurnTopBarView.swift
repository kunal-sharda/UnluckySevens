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
    let nudgeDriver: LobbyDriverViewModel?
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
        nudgeDriver: LobbyDriverViewModel? = nil,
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
        self.nudgeDriver = nudgeDriver
        self.reminder = reminder
        self.animatesReminder = animatesReminder
        self.limitsPromptSize = limitsPromptSize
        self.help = help
    }

    var body: some View {
        let nudge = nudgeDriver?.waitingNudge
        HStack(spacing: 8) {
            HStack(spacing: 4) {
                iconButton(title: "Settings", systemImage: "gearshape.fill",
                           action: onSettingsTap)
                    .accessibilityIdentifier("uls.tabletop.settings")
            }
            // Help already occupies trailing space beside the heading.
            // Keep the leading reserve and let End Turn use its intrinsic width there.
            .frame(width: emphasizesEndTurn ? 92 : (nudge == nil ? nil : 82), alignment: .leading)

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
                        .foregroundStyle(highlightsEndTurn ? Color.white : GamePhysicalTurnPalette.primaryText)
                        .padding(.horizontal, emphasizesEndTurn ? 6 : 0)
                        .frame(minWidth: 58, minHeight: 34)
                        .modifier(EndTurnHighlight(
                            emphasized: emphasizesEndTurn,
                            reminder: highlightsEndTurn ? reminder : .off,
                            animate: animatesReminder
                        ))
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
            } else if let nudge, let nudgeDriver {
                WaitingNudgeButton(nudge: nudge, driver: nudgeDriver)
                    .id(nudge.text)
                    .frame(width: 82, alignment: .trailing)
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

private struct WaitingNudgeButton: View {
    let nudge: WaitingNudge
    let driver: LobbyDriverViewModel
    @State private var preparing = false
    @State private var failed = false
    @State private var timedOut = false

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            let remaining = driver.nudgeAvailableAt(nudge)?.timeIntervalSince(context.date) ?? 0
            let cooling = remaining > 0
            let minutes = Int(ceil(max(remaining, 0) / 60))
            Button {
                preparing = true
                driver.prepareNudge(nudge) { outcome in
                    preparing = false
                    timedOut = outcome == .timedOut
                    failed = timedOut || outcome == .failed
                }
            } label: {
                Label(cooling ? "\(minutes)m" : "Nudge", systemImage: cooling ? "hourglass" : "bell")
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                    .padding(.horizontal, 8)
                    .frame(minHeight: 32)
                    .background(.white.opacity(0.1), in: Capsule())
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(preparing || cooling)
            .accessibilityIdentifier("uls.turn.nudge")
            .accessibilityLabel("Nudge")
            .accessibilityValue(cooling ? "Available in \(minutes) minutes" : "")
            .accessibilityHint("Prepares an editable reminder in this conversation")
        }
        .alert(timedOut ? "Check your message draft" : "Couldn’t prepare reminder", isPresented: $failed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(timedOut
                ? "Messages hasn’t confirmed the reminder. Check the text field before trying again."
                : "Open the latest game update and try again.")
        }
    }
}

private struct EndTurnHighlight: ViewModifier {
    let emphasized: Bool
    let reminder: EndTurnReminder
    let animate: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if let duration = reminder.pulseHalfDuration, animate {
            content.phaseAnimator([false, true]) { label, bright in
                styled(label, bright: bright)
            } animation: { _ in .easeInOut(duration: duration) }
        } else {
            styled(content, bright: false)
        }
    }

    private func styled(_ label: some View, bright: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 9)
        let fill = reminder == .immediate
            ? Color(red: 0.808, green: 0.224, blue: 0.173)
            : Color(red: 0.714, green: 0.259, blue: 0.208)
        return label
            .background {
                if emphasized {
                    shape.fill(bright ? fill : Color(red: 0.57, green: 0.24, blue: 0.22))
                }
            }
            .overlay {
                if reminder != .off {
                    shape.strokeBorder(Color(red: 1, green: 0.792, blue: 0.322), lineWidth: 2.33)
                        .opacity(reminder.ringOpacity(animate: animate, bright: bright))
                }
            }
            .scaleEffect(reminder.visualScale(animate: animate, bright: bright))
    }
}

extension EndTurnReminder {
    var pulseHalfDuration: Double? {
        switch self {
        case .off: nil
        case .immediate: 0.8
        case .afterIdle: 1
        }
    }

    func visualScale(animate: Bool, bright: Bool) -> CGFloat {
        guard animate, bright, self != .off else { return 1 }
        return self == .immediate ? 1.05 : 1.025
    }

    func ringOpacity(animate: Bool, bright: Bool) -> Double {
        guard self != .off else { return 0 }
        guard animate else { return 1 }
        return bright ? (self == .immediate ? 1 : 0.72) : 0.22
    }
}
