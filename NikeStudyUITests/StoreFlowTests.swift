import XCTest

final class StoreFlowTests: XCTestCase {
    func testOnboardingCatalogAndFavorites() {
        continueAfterFailure = false
        let app = XCUIApplication()
        // В тесте намеренно используем встроенный набор, независимо от запущенного сервера.
        app.launchEnvironment["CATALOG_URL"] = ""
        app.launch()
        let join = app.buttons["Join Us"]
        XCTAssertTrue(join.waitForExistence(timeout: 5))
        join.tap()
        let next = app.buttons["Continue"]
        XCTAssertTrue(next.waitForExistence(timeout: 3))
        if !next.isHittable { app.swipeUp() }
        next.tap()
        app.buttons["Get Started"].tap()
        let first = app.tables.cells.firstMatch
        XCTAssertTrue(first.waitForExistence(timeout: 3))
        first.tap()
        XCTAssertEqual(first.value as? String, "On")
        first.tap()
        XCTAssertEqual(first.value as? String, "Off")
        app.buttons["Next"].tap()
        XCTAssertTrue(app.tabBars.buttons["Shop"].waitForExistence(timeout: 4))
        app.buttons["Women"].tap()
        app.buttons["Men"].tap()
        app.tabBars.buttons["Home"].tap()
        app.buttons["Hoodies & Pullovers"].tap()
        XCTAssertTrue(app.staticTexts["Jordan Essentials"].firstMatch.waitForExistence(timeout: 3))
        app.buttons["All"].tap()
        let add = app.buttons["Add to Favorites: Nike Elite Pro"]
        let remove = app.buttons["Remove from Favorites: Nike Elite Pro"]
        XCTAssertTrue(app.staticTexts["Nike Elite Pro"].waitForExistence(timeout: 3))
        let wasSaved = remove.exists
        if !wasSaved { add.tap() }
        app.tabBars.buttons["Favorites"].tap()
        XCTAssertTrue(remove.waitForExistence(timeout: 3))
        app.staticTexts["Nike Elite Pro"].tap()
        XCTAssertTrue(app.navigationBars["Nike Elite Pro"].waitForExistence(timeout: 3))
        app.navigationBars.buttons.firstMatch.tap()
        if !wasSaved {
            remove.tap()
            app.tabBars.buttons["Home"].tap()
            XCTAssertTrue(add.waitForExistence(timeout: 3))
        }
    }
}
