import SwiftUI
import ULS_CoreGame

extension ResourceV1 {
    var tabletopStampAssetName: String {
        switch self {
        case .wood:
            return "stamp_wood"
        case .brick:
            return "stamp_brick"
        case .sheep:
            return "stamp_sheep"
        case .wheat:
            return "stamp_wheat"
        case .ore:
            return "stamp_ore"
        case .desert:
            return "stamp_desert"
        }
    }

    var tabletopMiniStampAssetName: String {
        "mini_\(tabletopStampAssetName)"
    }

    var tabletopCardFill: Color {
        switch self {
        case .wood:
            return GameTheme.wood
        case .brick:
            return GameTheme.brick
        case .sheep:
            return GameTheme.sheep
        case .wheat:
            return GameTheme.wheat
        case .ore:
            return GameTheme.ore
        case .desert:
            return Color(red: 0.68, green: 0.55, blue: 0.34)
        }
    }

    var tabletopInk: Color {
        switch self {
        case .wood:
            return Color(red: 0.059, green: 0.271, blue: 0.090)
        case .brick:
            return Color(red: 0.431, green: 0.122, blue: 0.071)
        case .sheep:
            return Color(red: 0.212, green: 0.333, blue: 0.059)
        case .wheat:
            return Color(red: 0.463, green: 0.314, blue: 0.039)
        case .ore:
            return Color(red: 0.153, green: 0.231, blue: 0.239)
        case .desert:
            return Color(red: 0.290, green: 0.204, blue: 0.110)
        }
    }

    var tabletopEdge: Color {
        tabletopInk
    }
}
