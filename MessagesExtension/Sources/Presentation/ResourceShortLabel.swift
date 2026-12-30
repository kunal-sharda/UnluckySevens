import ULS_CoreGame

extension ResourceV1 {
    var shortLabel: String {
        switch self {
        case .wood:
            return "Wood"
        case .brick:
            return "Brick"
        case .sheep:
            return "Sheep"
        case .wheat:
            return "Wheat"
        case .ore:
            return "Ore"
        case .desert:
            return "Desert"
        }
    }
}
