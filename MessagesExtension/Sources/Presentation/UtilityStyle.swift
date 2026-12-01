import SwiftUI

/// Shared paper palette for Settings, Rules and Help.
enum UtilityStyle {
    static let paper = Color(red: 0.95, green: 0.94, blue: 0.90)
    static let ink = GameTheme.felt
    static let secondaryInk = Color(red: 0.31, green: 0.37, blue: 0.33)
    static let accent = Color(red: 0.19, green: 0.36, blue: 0.28)
    static let divider = GameTheme.felt.opacity(0.16)
}
