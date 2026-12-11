import XCTest

final class DiscoveryUITests: XCTestCase {
    func testShowsLoadingBeforeFirstCat() {
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = "loading"
        app.launch()

        XCTAssertTrue(app.staticTexts["cat.loading"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["cat.name"].exists)
        XCTAssertFalse(app.images["cat.image"].exists)
        XCTAssertFalse(app.buttons["cat.next"].isHittable)
    }

    func testNextCyclesThroughFixtureCats() {
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = "success"
        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()

        assertCat("milo", in: app)
        XCTAssertTrue(app.images["cat.image"].exists)

        for id in ["luna", "leo", "milo"] {
            app.buttons["cat.next"].tap()
            assertCat(id, in: app)
        }
    }

    func testRetryRecoversFromFirstFailure() {
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = "fail-first"
        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()

        XCTAssertTrue(app.staticTexts["cat.error"].waitForExistence(timeout: 5))
        app.buttons["cat.retry"].tap()
        assertCat("milo", in: app)
        XCTAssertFalse(app.staticTexts["cat.error"].exists)
    }

    func testBreedSequencesKeepIndependentPositionsAndPreserveFavorites() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = "success"
        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()

        assertCat("milo", in: app)
        let selection = app.staticTexts["breed.selection"]
        XCTAssertEqual(selection.value as? String, "all")
        app.buttons["cat.favorite"].tap()

        app.buttons["breed.tabby"].tap()
        XCTAssertEqual(selection.value as? String, "tabby")
        assertCat("milo", in: app)
        app.buttons["cat.next"].tap()
        assertCat("leo", in: app)
        app.buttons["cat.favorite"].tap()
        app.buttons["cat.next"].tap()
        assertCat("milo", in: app)

        app.buttons["breed.siamese"].tap()
        XCTAssertEqual(selection.value as? String, "siamese")
        assertCat("luna", in: app)
        app.buttons["cat.next"].tap()
        assertCat("luna", in: app)

        app.buttons["breed.all"].tap()
        XCTAssertEqual(selection.value as? String, "all")
        assertCat("luna", in: app)
        app.buttons["breed.tabby"].tap()
        assertCat("leo", in: app)

        app.buttons["nav.favorites"].tap()
        XCTAssertTrue(app.staticTexts["favorite.milo"].exists)
        XCTAssertTrue(app.staticTexts["favorite.leo"].exists)
        app.buttons["favorite.remove.leo"].tap()
        XCTAssertFalse(app.staticTexts["favorite.leo"].exists)
        app.buttons["favorite.remove.milo"].tap()
        app.buttons["nav.discovery"].tap()
        app.buttons["breed.all"].tap()
        assertCat("leo", in: app)
    }

    func testBreedPersistsAcrossRelaunchAndRetryThenResetRestoresAll() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = "success"
        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()

        assertCat("milo", in: app)
        app.buttons["breed.siamese"].tap()
        assertCat("luna", in: app)

        app.terminate()
        app.launchEnvironment["CATINDER_SCENARIO"] = "fail-first"
        app.launchEnvironment.removeValue(forKey: "CATINDER_RESET")
        app.launch()

        XCTAssertTrue(app.staticTexts["cat.error"].waitForExistence(timeout: 5))
        let selection = app.staticTexts["breed.selection"]
        XCTAssertEqual(selection.value as? String, "siamese")
        app.buttons["cat.retry"].tap()
        assertCat("luna", in: app)

        app.terminate()
        app.launchEnvironment["CATINDER_SCENARIO"] = "success"
        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()
        assertCat("milo", in: app)
        XCTAssertEqual(selection.value as? String, "all")
    }

    private func assertCat(_ id: String, in app: XCUIApplication) {
        let name = app.staticTexts["cat.name"]
        let expectedName = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "exists == true AND value == %@", id),
            object: name
        )
        XCTAssertEqual(XCTWaiter.wait(for: [expectedName], timeout: 5), .completed)
    }
}
