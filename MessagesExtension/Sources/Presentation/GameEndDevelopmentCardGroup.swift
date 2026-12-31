struct GameEndDevelopmentCardGroup: Identifiable, Equatable {
    let kind: GameDevCardVisualKind
    let count: Int

    var id: GameDevCardVisualKind { kind }

    var actionDescription: String {
        "\(kind.title): \(count) \(kind == .victoryPoint ? "revealed" : "played")"
    }

    static func accessibilitySummary(for groups: [Self]) -> String {
        guard !groups.isEmpty else { return "No development cards played or revealed" }
        return "Development cards you played or revealed. " + groups.map(\.actionDescription).joined(separator: ". ")
    }
}
