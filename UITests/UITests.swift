import XCTest

final class ProbeUITests: XCTestCase {
    func testTapChangesTheScreen() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.staticTexts["taps-0"].waitForExistence(timeout: 60))
        app.buttons["add"].tap()
        XCTAssertTrue(app.staticTexts["taps-1"].waitForExistence(timeout: 30))
    }
}
