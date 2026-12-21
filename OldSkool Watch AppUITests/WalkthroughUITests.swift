import XCTest

/// Drives the README walkthrough with sample data. Run it through
/// Tools/record_walkthrough.sh, which records the simulator meanwhile.
/// The pauses are for whoever watches the recording.
final class WalkthroughUITests: XCTestCase {
    @MainActor
    func testWalkthrough() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--demo"]
        app.launch()

        // Main screen
        XCTAssertTrue(app.staticTexts["BEAT"].waitForExistence(timeout: 10))
        pause(4)

        // A long press opens Settings
        app.press(forDuration: 1.2)
        let closeButton = app.buttons["Close"].firstMatch
        XCTAssertTrue(closeButton.waitForExistence(timeout: 5))
        pause(2)

        // Open the heart rate row and move it up twice
        let heartRate = row(containing: "Heart rate", in: app)
        scroll(app, toReveal: heartRate)
        pause(1)
        heartRate.tap()
        let moveUp = app.buttons["Move up"].firstMatch
        XCTAssertTrue(moveUp.waitForExistence(timeout: 5))
        pause(1.5)
        moveUp.tap()
        pause(1)
        moveUp.tap()
        pause(1.5)
        app.navigationBars.buttons.firstMatch.tap()
        pause(1.5)

        // Add a row: picking a type adds it at the bottom
        let addRow = app.buttons["Add row"].firstMatch
        scroll(app, toReveal: addRow)
        pause(1)
        addRow.tap()
        let system = row(containing: "System", in: app)
        XCTAssertTrue(system.waitForExistence(timeout: 5))
        pause(1.5)
        system.tap()
        pause(1.5)

        // Back to the main screen with the new order
        closeButton.tap()
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'SYS'")).firstMatch.waitForExistence(timeout: 5))
        pause(4)
    }

    private func row(containing text: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
    }

    private func scroll(_ app: XCUIApplication, toReveal element: XCUIElement) {
        for _ in 0..<8 where !(element.exists && element.isHittable) {
            XCUIDevice.shared.rotateDigitalCrown(delta: 0.3)
        }
    }

    private func pause(_ seconds: TimeInterval) {
        Thread.sleep(forTimeInterval: seconds)
    }
}
