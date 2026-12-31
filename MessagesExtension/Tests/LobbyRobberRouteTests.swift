@testable import MessagesExtensionSupport
import XCTest

final class LobbyRobberRouteTests: XCTestCase {
    func testTopEdgeTurnaroundsAndSeatClearanceInBothDirections() {
        for side in [120.0, 192.0, 214.0, 322.0, 352.0] {
            let board = CGRect(x: 24, y: 34, width: side, height: side)
            let woodY = board.minY + 5
            let left = CGPoint(x: board.minX + 0.18 * side, y: woodY)
            let right = CGPoint(x: board.maxX - 0.18 * side, y: woodY)
            let maxWidth = min(112, 0.52 * side)
            for (width, height) in [(44.0, 44.0), (56, 34), (maxWidth, 34), (maxWidth, 42)] {
                let occupied = width != 44
                let seat = CGRect(x: board.midX - width / 2, y: board.minY - height / 2,
                                  width: width, height: height)
                let route = LobbyRobberRoute(board: board, topName: occupied ? seat : nil)
                let tag = CGPoint(x: seat.midX, y: seat.minY)
                let landings = occupied ? [true, true, false, true, true, false] : [false, false]
                var i = 0
                for (pass, shouldLand) in landings.enumerated() {
                    let start = pass.isMultiple(of: 2) ? left : right
                    let crossing = route.hops[i + 2]
                    XCTAssertEqual(route.hops[i].from.x, start.x, accuracy: 0.001)
                    for hop in route.hops[i...i + 1] {
                        XCTAssertEqual(hop.to.y, woodY)
                        XCTAssertLessThan(abs(hop.to.x - board.midX), abs(hop.from.x - board.midX))
                        XCTAssertLessThan(hop.rise, crossing.rise / 2)
                        XCTAssertLessThan(hop.duration, crossing.duration)
                    }
                    if shouldLand {
                        XCTAssertEqual(crossing.to, tag)
                    } else {
                        XCTAssertEqual(crossing.to.y, woodY)
                        XCTAssertLessThan((crossing.from.x - board.midX) * (crossing.to.x - board.midX), 0)
                    }
                    i += shouldLand ? 6 : 5
                }
                XCTAssertEqual(route.hops.count, i)
                let radius = route.height * 0.23
                var time = 0.0
                for (index, hop) in route.hops.enumerated() {
                    XCTAssertEqual(hop.to, route.hops[(index + 1) % route.hops.count].from)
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

    func testSlowerPaceForWoodLandingsAndClearances() {
        let board = CGRect(x: 0, y: 0, width: 322, height: 322)
        let tag = CGRect(x: 133, y: -17, width: 56, height: 34)
        let route = LobbyRobberRoute(board: board, topName: tag)
        let approach = route.hops[2]
        let distance = board.midX - approach.from.x
        XCTAssertEqual(route.hops[0].duration, 0.55 / 0.75, accuracy: 0.001)
        XCTAssertEqual(approach.duration, (0.75 + distance / 360) / 0.75, accuracy: 0.001)
        let leap = route.hops.first { $0.from.x < board.midX && $0.to.x > board.midX }
        XCTAssertEqual(leap?.duration ?? 0, (0.9 + distance / 180) / 0.75, accuracy: 0.001)
        let empty = LobbyRobberRoute(board: board, topName: nil)
        XCTAssertEqual(empty.hops[2].duration, 1.15 / 0.75, accuracy: 0.001)
    }

    func testWiderAndTallerNamesChangeTheJump() {
        let board = CGRect(x: 0, y: 0, width: 322, height: 322)
        func jump(_ width: CGFloat, _ height: CGFloat) -> LobbyRobberRoute.Hop {
            let tag = CGRect(x: board.midX - width / 2, y: -height / 2, width: width, height: height)
            return LobbyRobberRoute(board: board, topName: tag).hops.first {
                $0.from.x < board.midX && $0.to.x > board.midX
            }!
        }
        let short = jump(56, 34)
        let wide = jump(112, 34)
        XCTAssertGreaterThan(wide.to.x - wide.from.x, short.to.x - short.from.x)
        XCTAssertGreaterThan(wide.duration, short.duration)
        XCTAssertGreaterThan(jump(112, 42).rise, wide.rise)
    }
}
