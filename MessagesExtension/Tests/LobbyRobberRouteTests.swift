@testable import MessagesExtensionSupport
import XCTest

final class LobbyRobberRouteTests: XCTestCase {
    func testTopEdgeTurnaroundsAndSeatClearanceInBothDirections() {
        for side in [120.0, 192.0, 214.0, 322.0, 352.0] {
            let board = CGRect(x: 24, y: 34, width: side, height: side)
            let woodY = board.minY + 5
            let left = CGPoint(x: board.minX + 0.18 * side, y: woodY)
            let right = CGPoint(x: board.maxX - 0.18 * side, y: woodY)
            for occupied in [false, true] {
                let width = occupied ? min(112, 0.52 * side) : 44
                let height = occupied ? 34.0 : 44.0
                let seat = CGRect(x: board.midX - width / 2, y: board.minY - height / 2,
                                  width: width, height: height)
                let route = LobbyRobberRoute(board: board, topName: occupied ? seat : nil)
                let tag = CGPoint(x: seat.midX, y: seat.minY)
                let expected = occupied ? [left, tag, right, tag] : [left, right]
                XCTAssertEqual(route.stops, expected)
                let radius = route.height * 0.23
                for (i, landing) in expected.enumerated() {
                    let time = Double(i) * route.stepDuration
                    XCTAssertEqual(route.pose(at: time + 0.2).feet, landing)
                    for sample in 0..<200 {
                        let feet = route.pose(at: time + Double(sample) / 200 * route.stepDuration).feet
                        XCTAssertGreaterThan(feet.x - radius, board.minX + 0.13 * side)
                        XCTAssertLessThan(feet.x + radius, board.maxX - 0.13 * side)
                        XCTAssertLessThanOrEqual(feet.y, woodY)
                        if abs(feet.x - seat.midX) < width / 2 + radius {
                            XCTAssertLessThanOrEqual(feet.y, seat.minY + 0.001)
                        }
                    }
                }
                XCTAssertEqual(route.pose(at: Double(expected.count) * route.stepDuration).feet, left)
            }
        }
    }
}
