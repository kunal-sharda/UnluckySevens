import SwiftUI

struct GamePhysicalDiceRollOverlayView: View {
    let result: GameDiceRollResult?
    let motionPolicy: GameMotionPolicy
    let onComplete: () -> Void

    @State private var hasSettled = false

    private var phase: GamePhysicalDiceRollPhase {
        GamePhysicalDiceRollPhase(motionPolicy: motionPolicy, hasSettled: hasSettled)
    }

    private var displayedResult: GameDiceRollResult {
        result ?? GameDiceRollResult(first: 1, second: 1)
    }

    var body: some View {
        Button(action: advanceAnimation) {
            ZStack {
                GamePhysicalTurnPalette.focusVeil
                    .opacity(result == nil ? 0 : 1)
                    .ignoresSafeArea()

                VStack(spacing: 18) {
                    Text("\(displayedResult.first) + \(displayedResult.second) = \(displayedResult.total)")
                        .font(GameTheme.displayFont)
                        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                        .opacity(phase == .settled ? 1 : 0)

                    GameDiceBowlSceneView(
                        result: displayedResult,
                        isActive: result != nil,
                        isSettled: phase == .settled,
                        onAnimationFinished: finishRolling
                    )
                        .frame(maxWidth: 380)
                        .aspectRatio(1, contentMode: .fit)
                }
                .padding(.horizontal, 18)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .ignoresSafeArea()
        .opacity(result == nil ? 0.001 : 1)
        .allowsHitTesting(result != nil)
        .accessibilityHidden(result == nil)
        .accessibilityIdentifier("uls.startTurn.diceRoll")
        .accessibilityLabel(phase == .settled ? "Rolled \(displayedResult.first) and \(displayedResult.second)" : "Rolling dice")
        .accessibilityHint(phase.accessibilityHint)
        .onChange(of: result) { _, newValue in
            if newValue == nil { hasSettled = false }
        }
    }

    private func finishRolling() {
        guard result != nil else { return }
        hasSettled = true
    }

    private func advanceAnimation() {
        guard result != nil else { return }
        phase.handleTap(settle: finishRolling, dismiss: onComplete)
    }
}
