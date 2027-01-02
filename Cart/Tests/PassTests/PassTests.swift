import XCTest
@testable import Cart

final class SumTests: XCTestCase {
    func testAdd() { XCTAssertEqual(sumOf(1, 2), 3) }
    func testZero() { XCTAssertEqual(sumOf(0, 0), 0) }
}
