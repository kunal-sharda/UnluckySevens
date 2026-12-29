import SwiftUI

enum GamePhysicalTurnPalette {
    static let focusVeil = Color(red: 0.115, green: 0.122, blue: 0.128).opacity(0.84)
    static let primaryText = Color(red: 0.945, green: 0.929, blue: 0.890)
    static let secondaryText = primaryText.opacity(0.70)
    static let tertiaryText = primaryText.opacity(0.56)
    static let selectedKeyline = Color(red: 0.88, green: 0.62, blue: 0.22)
    static let cardCountInk = Color(red: 0.12, green: 0.13, blue: 0.12)
    static let publicPileRevealInk = primaryText
    static let devCardFill = Color(red: 0.19, green: 0.40, blue: 0.50)
    static let devCardEdge = Color(red: 0.055, green: 0.20, blue: 0.27)
    static let devCardInk = Color(red: 0.961, green: 0.945, blue: 0.910)
    static let nameTileFill = Color(red: 0.28, green: 0.19, blue: 0.11)
    static let nameTileEdge = Color.black.opacity(0.48)
    static let nameTileInk = primaryText
    static let detailInk = Color(red: 0.955, green: 0.925, blue: 0.855)
}
