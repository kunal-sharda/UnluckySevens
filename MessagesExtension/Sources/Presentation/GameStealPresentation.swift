import Foundation
import ULS_CoreGame

/// Ephemeral local presentation. Face-down positions carry no resource identity.
struct GameStealPresentation: Equatable, Identifiable {
    enum Phase: Equatable {
        case choosing
        case sending
        case revealed(ResourceV1)
        case failed(String)
    }

    let id: UUID
    let victimName: String
    let cardCount: Int
    var phase: Phase

    /// Only the actor's own hand is needed to identify an accepted one-card steal.
    static func stolenResource(before: ResourceHandV1, after: ResourceHandV1) -> ResourceV1? {
        let resources: [ResourceV1] = [.wood, .brick, .sheep, .wheat, .ore]
        let changed = resources.filter { before.count(for: $0) != after.count(for: $0) }
        guard changed.count == 1, let resource = changed.first,
              after.count(for: resource) == before.count(for: resource) + 1 else { return nil }
        return resource
    }
}
