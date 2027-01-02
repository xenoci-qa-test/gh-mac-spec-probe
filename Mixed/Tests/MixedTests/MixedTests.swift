import Foundation
import Testing
import XCTest
@testable import Mixed

private func say(_ text: String) { FileHandle.standardOutput.write(Data(text.utf8)) }
private func sayError(_ text: String) { FileHandle.standardError.write(Data(text.utf8)) }

private let hard = ProcessInfo.processInfo.environment["NOISE"] == "hard"
private let crashes = ProcessInfo.processInfo.environment["CRASH"] == "yes"

private let chatter: Void = {
    Thread.detachNewThread {
        for n in 0..<20000 {
            say("[sync \(n)] GET /items ")
            if n % 7 == 0 { sayError("warning: slow ") }
            if n % 5 == 0 { say("\n") }
            if hard && n % 3 == 0 { say("Test Case '-[MixedTests.CartTests testS") }
            if hard && n % 11 == 0 { say("-[OrderTests testT") }
            usleep(300)
        }
    }
}()

final class CartTests: XCTestCase {
    override class func setUp() { _ = chatter }
    func testAdd() { say("adding"); XCTAssertEqual(sumOf(1, 2), 3) }
    func testAddZero() { sayError("zero"); XCTAssertEqual(sumOf(0, 0), 0) }
    func testAddNegative() { say("negative "); usleep(20000); XCTAssertEqual(sumOf(-1, -1), -2, "sum of two negatives") }
    func testName() { say("name"); XCTAssertEqual("cart", "cart") }
}

final class OrderTests: XCTestCase {
    override class func setUp() { _ = chatter }
    func testTotal() { say("total"); XCTAssertEqual(sumOf(2, 2), 4) }
    func testTotal2() { sayError("total"); XCTAssertEqual(sumOf(3, 3), 6); XCTAssertEqual(sumOf(4, 4), 8) }
    func testThrows() throws { say("throws"); throw NSError(domain: "Order", code: 7) }
    func testEmpty() { XCTAssertTrue(true) }
    func testStore() { say("store"); if crashes { fatalError("store is closed") } }
}

@Suite struct StoreSuite {
    @Test("adds two items") func addsTwo() { _ = chatter; say("two"); #expect(sumOf(1, 1) == 2) }
    @Test(arguments: [1, 2, 3]) func total(of n: Int) { say("arg"); #expect(sumOf(n, 0) == n) }
    @Test func passes() { #expect(Bool(true)) }
}
