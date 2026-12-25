import XCTest
import Testing
@testable import App
final class AddTests: XCTestCase {
  func testOne() { XCTAssertEqual(add(1, 2), 3) }
  func testTwo() { XCTAssertEqual(add(2, 2), 4) }
  func testLater() throws { throw XCTSkip("later") }
}
@Test func addsWithSwiftTesting() { #expect(add(3, 4) == 7) }
@Test(.disabled("later")) func laterWithSwiftTesting() {}
