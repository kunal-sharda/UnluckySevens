@testable import MessagesExtensionSupport
import XCTest

final class LobbyRobberRouteTests: XCTestCase {
    func testEveryRosterUsesOnlyWoodAndOccupiedTagTops() {
        for side in [192.0, 322.0, 352.0] {
            let board = CGRect(x: 24, y: 34, width: side, height: side)
            let tags = [
                CGRect(x: board.midX - 56, y: board.minY - 17, width: 112, height: 34),
                CGRect(x: 0, y: board.minY + side * 0.21 - 17, width: 80, height: 34),
                CGRect(x: board.maxX - 56, y: board.minY + side * 0.21 - 17, width: 80, height: 34),
                CGRect(x: board.minX + 28, y: board.maxY - 16, width: side - 56, height: 44)
            ]
            for mask in 0..<16 {
                var occupied: [Int: CGRect] = [:]
                for i in tags.indices where mask & (1 << i) != 0 { occupied[i] = tags[i] }
                let route = LobbyRobberRoute(board: board, tags: occupied)
                XCTAssertEqual(route.stops.compactMap(\.seat), [0, 2, 3, 1].filter { occupied[$0] != nil })
                for (i, stop) in route.stops.enumerated() {
                    let point = stop.feet
                    XCTAssertEqual(route.pose(at: Double(i) * 1.25 + 0.2).feet, point)
                    let next = route.stops[(i + 1) % route.stops.count]
                    let flight = route.pose(at: (Double(i) + 0.695) * 1.25)
                    XCTAssertLessThan(flight.feet.y, (point.y + next.feet.y) / 2)
                    if stop.seat == 2 || next.seat == 1 {
                        let tag = tags[stop.seat == 2 ? 2 : 1]
                        for sample in 1..<100 {
                            let time = (Double(i) + 0.39 + Double(sample) * 0.0061) * 1.25
                            let feet = route.pose(at: time).feet
                            let halfWidth = route.height * 0.22
                            let body = CGRect(x: feet.x - halfWidth, y: feet.y - route.height, width: 2 * halfWidth, height: route.height)
                            XCTAssertFalse(body.intersects(tag), "Side tag at \(time)")
                        }
                    }
                    if let seat = stop.seat {
                        XCTAssertEqual(point.y, tags[seat].minY)
                        XCTAssertTrue((tags[seat].minX...tags[seat].maxX).contains(point.x))
                        XCTAssertNil(next.seat)
                    } else {
                        let x = min(point.x - board.minX, board.maxX - point.x)
                        let y = min(point.y - board.minY, board.maxY - point.y)
                        XCTAssertGreaterThanOrEqual(x + y, 0.13 * side)
                        XCTAssertTrue(min(x, y) < 10 || x + y < 20 + 0.1 * (side - 20))
                        XCTAssertFalse(occupied.values.contains { $0.contains(point) })
                    }
                }
                XCTAssertEqual(route.pose(at: Double(route.stops.count) * 1.25).feet, route.stops[0].feet)
            }
        }
    }
}
