import XCTest
import Testing
@testable import App
final class AddTests: XCTestCase {
  func testOne() { XCTAssertEqual(sum(1, 2), 3) }
  func testTwo() { XCTAssertEqual(sum(2, 2), 4) }
  func testLater() throws { throw XCTSkip("later") }
}
@Test func addsWithSwiftTesting() { #expect(sum(3, 4) == 7) }
@Test(.disabled("later")) func laterWithSwiftTesting() {}
