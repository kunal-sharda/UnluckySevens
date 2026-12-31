struct GameHandTrayModel: Equatable {
    let title: String
    let chips: [GameHandChip]

    var resourceSummary: String {
        guard !chips.isEmpty else { return "Hand unavailable" }
        return chips.map { "\($0.shortLabel) \($0.count)" }.joined(separator: ", ")
    }

    var totalCount: Int {
        chips.reduce(0) { $0 + $1.count }
    }
}
