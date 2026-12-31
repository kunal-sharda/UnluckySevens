import ULS_CoreGame

struct GameSettingsSummary: Equatable {
    static let houseRule = "Settle on the desert to earn 1 matching resource whenever the robber moves to a resource tile. Cities and additional settlements don't increase the bonus."
    let is5896: Bool
    let rules: String
    let board: String
    let victory: String

    init(boardStrategy: BoardGenStrategyV1? = nil, is5896: Bool = false) {
        self.is5896 = is5896
        rules = is5896 ? "5896 Edition" : "Standard"
        victory = "10 points"
        switch boardStrategy ?? BoardStrategyDefaults.newGame {
        case .noRedAdjacentV1:
            board = "Balanced"
        case .randomV1:
            board = "Classic random"
        }
    }
}

extension DesertBonusV1 {
    var publicDescription: String {
        if bankShortage { return "Desert bonus skipped. Not enough \(resource.rawValue) in the bank." }
        let count = recipients.count
        return count == 1 ? "Desert bonus · 1 player gets 1 \(resource.rawValue)"
            : "Desert bonus · \(count) players get 1 \(resource.rawValue) each"
    }
}
