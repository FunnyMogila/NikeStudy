import XCTest

final class StoreFlowTests: XCTestCase {
    private func launchApp() -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        // В тесте намеренно используем встроенный набор, независимо от запущенного сервера.
        app.launchEnvironment["CATALOG_URL"] = ""
        app.launch()
        XCTAssertTrue(app.buttons["Sign In"].waitForExistence(timeout: 10))
        return app
    }

    private func openInterests(_ app: XCUIApplication) {
        app.buttons["Sign In"].tap()
        let start = app.buttons["Get Started"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        XCTAssertFalse(app.textFields["Code"].exists)
        start.tap()
        XCTAssertTrue(app.tables.firstMatch.waitForExistence(timeout: 5))
    }

    private func openShop(_ app: XCUIApplication) {
        openInterests(app)
        let proceed = app.buttons["Next"]
        XCTAssertLessThanOrEqual(app.tables.firstMatch.frame.maxY, proceed.frame.minY)
        proceed.tap()
        XCTAssertTrue(app.tabBars.buttons["Shop"].waitForExistence(timeout: 8))
        XCTAssertTrue(app.tabBars.buttons["Shop"].isSelected)
        XCTAssertEqual(app.tabBars.buttons.count, 3)
    }

    func testJoinUsCancelAndSignIn() {
        let app = launchApp()
        app.buttons["Join Us"].tap()
        let code = app.textFields["Code"]
        XCTAssertTrue(code.waitForExistence(timeout: 5))
        XCTAssertTrue(app.textFields["First name"].exists)
        XCTAssertTrue(app.textFields["Surname"].exists)
        XCTAssertTrue(app.secureTextFields["Password"].exists)
        XCTAssertFalse(app.buttons["Continue"].exists)
        code.tap()
        code.typeText("123")
        XCTAssertEqual(code.value as? String, "123")
        app.buttons["Cancel"].tap()
        XCTAssertTrue(app.buttons["Join Us"].waitForExistence(timeout: 5))
        XCTAssertFalse(code.exists)
        openInterests(app)
        let first = app.tables.cells.firstMatch
        first.tap()
        XCTAssertEqual(first.value as? String, "On")
        first.tap()
        XCTAssertEqual(first.value as? String, "Off")
        app.tables.firstMatch.swipeUp()
        let last = app.tables.cells["Nike Sportswear"]
        XCTAssertTrue(last.isHittable)
        last.tap()
        XCTAssertEqual(last.value as? String, "On")
        XCTAssertLessThanOrEqual(last.frame.maxY, app.buttons["Next"].frame.minY)
    }

    func testScrollCollageAndSwipeBetweenPages() {
        let app = launchApp()
        app.buttons["Sign In"].tap()
        let collage = app.scrollViews["introCollage"]
        let start = app.buttons["Get Started"]
        let progress = app.descendants(matching: .any)["onboardingProgress"].firstMatch
        XCTAssertTrue(collage.waitForExistence(timeout: 5))
        XCTAssertTrue(progress.waitForExistence(timeout: 5))
        XCTAssertEqual(progress.value as? String, "35%")
        let startFrame = start.frame
        let photo = app.images["collagePhoto"]
        XCTAssertTrue(photo.waitForExistence(timeout: 5))
        let initialY = photo.frame.midY
        collage.swipeUp()
        XCTAssertLessThan(photo.frame.midY, initialY - 30)
        XCTAssertEqual(start.frame, startFrame)
        XCTAssertEqual(progress.value as? String, "35%")

        collage.swipeLeft()
        let airMax = app.tables.cells["Air Max"]
        XCTAssertTrue(airMax.waitForExistence(timeout: 5))
        XCTAssertEqual(progress.value as? String, "45%")
        airMax.tap()
        XCTAssertEqual(airMax.value as? String, "On")
        app.tables.firstMatch.swipeRight()
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        XCTAssertEqual(progress.value as? String, "35%")
        start.tap()
        XCTAssertTrue(airMax.waitForExistence(timeout: 5))
        XCTAssertEqual(airMax.value as? String, "On")
        XCTAssertEqual(progress.value as? String, "45%")
    }

    func testOnboardingCatalogAndFavorites() {
        let app = launchApp()
        openShop(app)
        app.buttons["Women"].tap()
        app.buttons["Men"].tap()
        app.tabBars.buttons["Home"].tap()
        app.buttons["Hoodies & Pullovers"].tap()
        XCTAssertTrue(app.staticTexts["Jordan Essentials"].firstMatch.waitForExistence(timeout: 3))
        XCTAssertFalse(app.staticTexts["Nike Elite Pro"].exists)
        app.buttons["All"].tap()
        let add = app.buttons["Add to Favorites: Nike Elite Pro"]
        let remove = app.buttons["Remove from Favorites: Nike Elite Pro"]
        XCTAssertTrue(app.staticTexts["Nike Elite Pro"].waitForExistence(timeout: 3))
        let wasSaved = remove.exists
        if !wasSaved { add.tap() }
        XCTAssertTrue(remove.waitForExistence(timeout: 3))
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["Sign In"].waitForExistence(timeout: 10))
        openShop(app)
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
        let app = launchApp()
        openShop(app)
        app.buttons["Kids"].tap()
        XCTAssertTrue(app.staticTexts["Everyday Essentials"].waitForExistence(timeout: 5))
        app.buttons["Women"].tap()
        XCTAssertTrue(app.staticTexts["Nike Air"].waitForExistence(timeout: 5))
        app.scrollViews["shopCollections"].swipeLeft()
        XCTAssertTrue(app.staticTexts["Best Sellers"].isHittable)
        app.scrollViews["shopContent"].swipeUp()
        XCTAssertTrue(app.staticTexts["Accessories & Equipment"].isHittable)
        app.tabBars.buttons["Home"].tap()
        app.scrollViews["catalogCategories"].swipeLeft()
        app.buttons["Shoes"].tap()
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
        app.navigationBars["Nike Air Force 1 ’07"].buttons.firstMatch.tap()
        XCTAssertTrue(app.buttons["Shoes"].isSelected)
        XCTAssertTrue(app.tabBars.buttons["Home"].isSelected)
    }
}
