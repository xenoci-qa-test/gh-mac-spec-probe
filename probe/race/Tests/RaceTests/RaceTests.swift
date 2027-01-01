import Foundation
import Race
import XCTest

final class RaceTests: XCTestCase {
    func testTwoThreadsAdd() {
        let counter = Counter()
        let done = DispatchGroup()
        for _ in 0..<2 {
            done.enter()
            Thread.detachNewThread {
                for _ in 0..<10_000 { counter.add() }
                done.leave()
            }
        }
        done.wait()
        XCTAssertGreaterThan(counter.total, 0)
    }
}
