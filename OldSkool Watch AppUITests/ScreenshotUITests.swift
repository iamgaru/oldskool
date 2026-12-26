import XCTest

/// Takes the App Store screenshots with sample data. Run it through
/// Tools/take_screenshots.sh, which passes SCREENSHOT_DIR and collects the files.
final class ScreenshotUITests: XCTestCase {
    @MainActor
    func testScreenshots() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--demo", "--demo-full"]
        app.launch()

        // 1. Main screen with all 10 rows
        XCTAssertTrue(app.staticTexts["BEAT"].waitForExistence(timeout: 10))
        pause(2)
        save("1-main")

        // 2. Settings: the row list
        app.press(forDuration: 1.2)
        XCTAssertTrue(app.buttons["Close"].firstMatch.waitForExistence(timeout: 5))
        pause(1.5)
        save("2-rows")

        // 3. A stock row: ticker and order
        let stock = row(containing: "AXQ.AX", in: app)
        scroll(app, toReveal: stock)
        stock.tap()
        XCTAssertTrue(app.buttons["Move up"].firstMatch.waitForExistence(timeout: 5))
        pause(1.5)
        save("3-stock")
        app.navigationBars.buttons.firstMatch.tap()
        pause(1)

        // 4. Data sources: Apple Weather and Yahoo Finance
        let weatherLink = app.buttons["Weather data sources"].firstMatch
        scroll(app, toReveal: weatherLink)
        XCUIDevice.shared.rotateDigitalCrown(delta: 0.3)
        pause(3) // the Apple Weather mark loads from the network
        save("4-data")

        // 5. Add row, starting again from 8 rows so it is enabled
        app.terminate()
        app.launchArguments = ["--demo"]
        app.launch()
        XCTAssertTrue(app.staticTexts["BEAT"].waitForExistence(timeout: 10))
        app.press(forDuration: 1.2)
        XCTAssertTrue(app.buttons["Close"].firstMatch.waitForExistence(timeout: 5))
        let addRow = app.buttons["Add row"].firstMatch
        scroll(app, toReveal: addRow)
        addRow.tap()
        XCTAssertTrue(row(containing: "System", in: app).waitForExistence(timeout: 5))
        pause(1.5)
        save("5-add-row")
    }

    private func save(_ name: String) {
        guard let dir = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"] else {
            XCTFail("Set SCREENSHOT_DIR (Tools/take_screenshots.sh does)")
            return
        }
        let url = URL(fileURLWithPath: dir).appendingPathComponent("\(name).png")
        XCTAssertNoThrow(try XCUIScreen.main.screenshot().pngRepresentation.write(to: url))
    }

    private func row(containing text: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
    }

    private func scroll(_ app: XCUIApplication, toReveal element: XCUIElement) {
        for _ in 0..<12 where !(element.exists && element.isHittable) {
            XCUIDevice.shared.rotateDigitalCrown(delta: 0.3)
        }
    }

    private func pause(_ seconds: TimeInterval) {
        Thread.sleep(forTimeInterval: seconds)
    }
}
