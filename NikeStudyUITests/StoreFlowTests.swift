import XCTest

final class StoreFlowTests: XCTestCase {
    private func openShop(via action: String) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        // В тесте намеренно используем встроенный набор, независимо от запущенного сервера.
        app.launchEnvironment["CATALOG_URL"] = ""
        app.launch()
        let join = app.buttons[action]
        XCTAssertTrue(join.waitForExistence(timeout: 10))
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
        let proceed = app.buttons["Next"]
        XCTAssertLessThanOrEqual(app.tables.firstMatch.frame.maxY, proceed.frame.minY)
        proceed.tap()
        XCTAssertTrue(app.tabBars.buttons["Shop"].waitForExistence(timeout: 8))
        return app
    }

    func testOnboardingCatalogAndFavorites() {
        let app = openShop(via: "Join Us")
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
        app.navigationBars["Nike Elite Pro"].buttons.firstMatch.tap()
        if !wasSaved {
            remove.tap()
            app.tabBars.buttons["Home"].tap()
            XCTAssertTrue(add.waitForExistence(timeout: 3))
        }
    }

    func testShoesAndPhotoGallery() {
        let app = openShop(via: "Sign In")
        app.buttons["Kids"].tap()
        XCTAssertTrue(app.buttons["Everyday Essentials"].waitForExistence(timeout: 5))
        app.buttons["Women"].tap()
        XCTAssertTrue(app.buttons["Nike Air"].waitForExistence(timeout: 5))
        app.buttons["Nike Air"].tap()
        XCTAssertTrue(app.buttons["Shoes"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Shoes"].isSelected)
        XCTAssertTrue(app.tabBars.buttons["Home"].isSelected)
        let shoe = app.staticTexts["Nike Air Force 1 ’07"]
        if !shoe.isHittable { app.collectionViews.firstMatch.swipeUp() }
        XCTAssertTrue(shoe.waitForExistence(timeout: 5))
        shoe.tap()
        let white = app.buttons["Photo 1"]
        let black = app.buttons["Photo 2"]
        XCTAssertTrue(black.waitForExistence(timeout: 5))
        XCTAssertTrue(black.isSelected)
        white.tap()
        XCTAssertTrue(white.isSelected)
        XCTAssertFalse(black.isSelected)
        black.tap()
        XCTAssertTrue(black.isSelected)
    }
}
