import SwiftUI

struct GamePhysicalTurnTopBarView: View {
    let title: String
    let subtitle: String
    let promptText: String?
    let onSettingsTap: () -> Void
    let onEndTurn: (() -> Void)?
    let emphasizesEndTurn: Bool

    init(
        title: String,
        subtitle: String,
        promptText: String? = nil,
        onSettingsTap: @escaping () -> Void,
        onEndTurn: (() -> Void)? = nil,
        emphasizesEndTurn: Bool = false
    ) {
        self.title = title
        self.subtitle = subtitle
        self.promptText = promptText
        self.onSettingsTap = onSettingsTap
        self.onEndTurn = onEndTurn
        self.emphasizesEndTurn = emphasizesEndTurn
    }

    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 4) {
                iconButton(title: "Settings", systemImage: "gearshape.fill",
                           action: onSettingsTap)
            }
            .frame(width: emphasizesEndTurn ? 92 : nil, alignment: .leading)

            HStack(spacing: 7) {
                if let promptText {
                    GamePhysicalTurnPromptView(text: promptText)
                } else if title != "Your turn" {
                    VStack(spacing: 1) {
                        Text(title)
                        if subtitle.hasPrefix("Roll: ") {
                            Text(subtitle).font(.caption.bold()).monospacedDigit()
                        }
                    }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                        .multilineTextAlignment(.center)
                } else if rollValues.count >= 2 {
                    HStack(spacing: 3) {
                        die(rollValues[0])
                        die(rollValues[1])
                    }

                    if rollValues.count == 3 {
                        Text("= \(rollValues.last ?? 0)")
                            .font(.subheadline.bold())
                            .monospacedDigit()
                            .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                    }
                } else {
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(GamePhysicalTurnPalette.secondaryText)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(promptText ?? "\(title), \(subtitle)")
            .accessibilityIdentifier("uls.turn.status")

            if let onEndTurn {
                Button(action: onEndTurn) {
                    Text("End turn")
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
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint("Opens end-turn confirmation")
                .accessibilityIdentifier("uls.turnObject.endTurn")
                .frame(minWidth: emphasizesEndTurn ? 92 : nil, alignment: .trailing)
                .layoutPriority(1)
            } else {
                Color.clear.frame(width: 44, height: 44)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, 4)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.turn.topBar")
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
                .lineLimit(1)
                .minimumScaleFactor(0.82)
                .multilineTextAlignment(.center)

            Capsule()
                .fill(GamePhysicalTurnPalette.selectedKeyline)
                .frame(width: 22, height: 2)
        }
    }
}
