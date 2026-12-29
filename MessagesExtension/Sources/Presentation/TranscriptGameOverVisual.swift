struct TranscriptGameOverVisual: Equatable {
    let renderModel: GameBoardRenderModel
    let scores: [TranscriptGameOverScore]
    let winnerIDs: [String]

    var scoreLine: String {
        scores.map { "\($0.displayName) \($0.points)" }.joined(separator: " · ")
    }
}
