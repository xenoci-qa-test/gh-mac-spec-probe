import Testing
import XCTest
@testable import Cart

final class DiscountTests: XCTestCase {
    func testKnownDiscount() {
        XCTExpectFailure("discount is not written yet")
        XCTAssertEqual(discount(100), 90)
    }
    func testTotal() { XCTAssertEqual(sumOf(2, 2), 5) }
    func testAdd() { XCTAssertEqual(sumOf(1, 2), 3) }
}

@Suite struct ShippingTests {
    @Test func knownCoupon() { withKnownIssue("coupon is not written yet") { #expect(discount(50) == 40) } }
    @Test func shippingFee() { #expect(sumOf(3, 4) == 8) }
    @Test func freeShipping() { #expect(sumOf(3, 4) == 7) }
}
