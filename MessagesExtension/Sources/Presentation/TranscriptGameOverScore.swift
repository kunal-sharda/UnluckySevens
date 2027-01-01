/// Public-only score data for conversation artwork. Never carries a private hand.
struct TranscriptGameOverScore: Equatable, Identifiable {
    let id: String
    let displayName: String
    let points: Int

    static func shortName(_ name: String, among names: [String]) -> String {
        // A duplicate table name carries a numbered seat prefix. Keep it with the first name.
        var remainder = name[...]
        while let space = remainder.firstIndex(of: " "), Int(remainder[..<space]) != nil,
              remainder[space...].hasPrefix(" · ") {
            remainder = remainder[space...].dropFirst(3)
        }
        let parts = remainder.split(maxSplits: 1, whereSeparator: \.isWhitespace)
        guard parts.count == 2 else { return name }
        let first = String(name[..<parts[0].endIndex])
        let peers = names.filter { $0 != name && ($0 == first || $0.hasPrefix(first + " ")) }
        guard !peers.isEmpty else { return first }
        // Include only enough of the remaining name to distinguish matching first names.
        for length in 1...parts[1].count {
            let candidate = first + " " + String(parts[1].prefix(length))
            if !peers.contains(where: { $0.hasPrefix(candidate) }) { return candidate }
        }
        return name
    }
}
