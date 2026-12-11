import XCTest

final class FavoritesUITests: XCTestCase {
    func testFavoritesPreserveOrderAndRemovalAcrossRelaunches() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = "success"
        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()

        app.buttons["nav.favorites"].tap()
        XCTAssertTrue(app.staticTexts["favorites.empty"].exists)
        app.buttons["nav.discovery"].tap()

        let catName = app.staticTexts["cat.name"]
        XCTAssertTrue(catName.waitForExistence(timeout: 5))
        XCTAssertEqual(catName.value as? String, "milo")
        app.buttons["cat.favorite"].tap()
        app.buttons["cat.favorite"].tap()
        app.buttons["cat.next"].tap()
        XCTAssertTrue(catName.waitForExistence(timeout: 5))
        XCTAssertEqual(catName.value as? String, "luna")
        app.buttons["cat.favorite"].tap()

        app.buttons["nav.favorites"].tap()
        let milo = app.staticTexts.matching(identifier: "favorite.milo")
        let luna = app.staticTexts["favorite.luna"]
        XCTAssertEqual(milo.count, 1)
        XCTAssertEqual(milo.firstMatch.value as? String, "milo")
        XCTAssertEqual(luna.value as? String, "luna")
        XCTAssertLessThan(milo.firstMatch.frame.minY, luna.frame.minY)
        app.buttons["nav.discovery"].tap()
        XCTAssertEqual(catName.value as? String, "luna")

        app.terminate()
        app.launchEnvironment.removeValue(forKey: "CATINDER_RESET")
        app.launch()
        app.buttons["nav.favorites"].tap()
        XCTAssertTrue(milo.firstMatch.exists)
        XCTAssertTrue(luna.exists)
        app.buttons["favorite.remove.milo"].tap()
        XCTAssertFalse(milo.firstMatch.exists)

        app.terminate()
        app.launch()
        app.buttons["nav.favorites"].tap()
        XCTAssertFalse(milo.firstMatch.exists)
        XCTAssertTrue(luna.exists)
        app.buttons["favorite.remove.luna"].tap()
        XCTAssertTrue(app.staticTexts["favorites.empty"].exists)
    }

    func testCanOpenFavoritesDuringLoading() {
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = "loading"
        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()

        let loading = app.staticTexts["cat.loading"]
        XCTAssertTrue(loading.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["cat.favorite"].isHittable)
        app.buttons["nav.favorites"].tap()
        XCTAssertTrue(app.staticTexts["favorites.empty"].exists)
        app.buttons["nav.discovery"].tap()
        XCTAssertTrue(loading.exists)
    }
}
