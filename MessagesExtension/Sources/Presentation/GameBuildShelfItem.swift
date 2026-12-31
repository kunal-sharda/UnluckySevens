import ULS_CoreGame

struct GameBuildShelfItem: Identifiable, Equatable {
    enum Kind: String, Identifiable {
        case buildRoad
        case buildSettlement
        case buildCity

        var id: String { rawValue }
    }

    let kind: Kind
    let title: String
    let systemImage: String
    let cost: ResourceHandV1
    let placementInstruction: String
    let isEnabled: Bool
    let remainingCount: Int?
    let blocker: CorePurchaseBlockerV1?

    var unavailableReason: String? {
        let purchase: CorePurchaseKindV1 = switch kind {
        case .buildRoad: .road
        case .buildSettlement: .settlement
        case .buildCity: .city
        }
        return GamePurchaseBlockerCopy.message(blocker, kind: purchase)
    }

    var planningNote: String? {
        switch blocker {
        case .noPieces, .noLegalPlacement: unavailableReason
        default: nil
        }
    }

    var id: Kind { kind }
}
