enum GamePhysicalDiceRollPhase: Equatable {
    case rolling
    case settled

    init(motionPolicy: GameMotionPolicy, hasSettled: Bool) {
        self = motionPolicy.animatesSpatialMotion && !hasSettled ? .rolling : .settled
    }

    func handleTap(settle: () -> Void, dismiss: () -> Void) {
        switch self {
        case .rolling: settle()
        case .settled: dismiss()
        }
    }

    var accessibilityHint: String {
        switch self {
        case .rolling:
            "Skips the remaining dice animation"
        case .settled:
            "Continues to your turn"
        }
    }
}
