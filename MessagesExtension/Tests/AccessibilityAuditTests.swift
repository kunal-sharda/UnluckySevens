import SwiftUI
import XCTest
@testable import MessagesExtensionSupport

@MainActor
final class AccessibilityAuditTests: XCTestCase {
    func testEssentialContrast() throws {
        func luminance(_ color: Color) throws -> CGFloat {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            XCTAssertTrue(UIColor(color).getRed(&r, green: &g, blue: &b, alpha: &a))
            XCTAssertEqual(a, 1)
            func linear(_ c: CGFloat) -> CGFloat {
                c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
        }
        typealias P = GamePhysicalTurnPalette
        for (name, ink, background) in [
            ("settings", UtilityStyle.ink, UtilityStyle.paper),
            ("secondary", UtilityStyle.secondaryInk, UtilityStyle.paper),
            ("accent", UtilityStyle.accent, UtilityStyle.paper),
            ("name", P.nameTileInk, P.nameTileFill),
            ("table", P.primaryText, GameTheme.felt),
            ("dev", P.devCardInk, P.devCardFill),
            ("targets", Color.white, Color.black)
        ] {
            let l = try luminance(ink), bg = try luminance(background)
            let ratio = (max(l, bg) + 0.05) / (min(l, bg) + 0.05)
            print("Contrast", name, ratio)
            XCTAssertGreaterThanOrEqual(ratio, name == "targets" ? 3 : 4.5, name)
        }
    }
}
