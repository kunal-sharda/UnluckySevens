struct TranscriptGameOverVisual: Equatable {
    let renderModel: GameBoardRenderModel
    let scores: [TranscriptGameOverScore]
    let winnerIDs: [String]
    let isDraw: Bool

    // Keep neutral endings in seat order. Only an explicit winner gets emphasis.
    var standings: [TranscriptGameOverScore] {
        guard !winnerIDs.isEmpty else { return scores }
        return scores.sorted {
            let leftWon = winnerIDs.contains($0.id)
            let rightWon = winnerIDs.contains($1.id)
            return leftWon == rightWon ? $0.points > $1.points : leftWon
        }
    }

    var scoreLine: String {
        scores.map { "\($0.displayName) \($0.points)" }.joined(separator: " · ")
    }
}
