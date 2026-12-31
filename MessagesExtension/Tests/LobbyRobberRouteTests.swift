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
                let half = occupied ? 6 : 5
                XCTAssertEqual(route.hops.count, half * 2)
                for (i, start) in [(0, left), (half, right)] {
                    let first = route.hops[i]
                    let second = route.hops[i + 1]
                    let crossing = route.hops[i + 2]
                    XCTAssertEqual(first.from.x, start.x, accuracy: 0.001)
                    for hop in [first, second] {
                        XCTAssertEqual(hop.to.y, woodY)
                        XCTAssertLessThan(abs(hop.to.x - board.midX), abs(hop.from.x - board.midX))
                        XCTAssertLessThan(hop.rise, crossing.rise / 2)
                        XCTAssertLessThan(hop.duration, crossing.duration)
                    }
                    XCTAssertEqual(crossing.to.y, occupied ? tag.y : woodY)
                    if occupied { XCTAssertEqual(crossing.to, tag) }
                }
                let radius = route.height * 0.23
                var time = 0.0
                for hop in route.hops {
                    XCTAssertEqual(route.pose(at: time + 0.1).feet, hop.from)
                    for sample in 0..<200 {
                        let feet = route.pose(at: time + Double(sample) / 200 * hop.duration).feet
                        XCTAssertGreaterThan(feet.x - radius, board.minX + 0.13 * side)
                        XCTAssertLessThan(feet.x + radius, board.maxX - 0.13 * side)
                        XCTAssertLessThanOrEqual(feet.y, woodY)
                        if abs(feet.x - seat.midX) < width / 2 + radius {
                            XCTAssertLessThanOrEqual(feet.y, seat.minY + 0.001)
                        }
                    }
                    time += hop.duration
                }
                XCTAssertEqual(route.pose(at: time).feet, route.hops[0].from)
            }
        }
    }
}
