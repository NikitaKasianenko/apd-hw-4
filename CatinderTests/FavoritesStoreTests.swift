import XCTest
@testable import Catinder

final class FavoritesStoreTests: XCTestCase {
    @MainActor func testDuplicateIDKeepsOriginalCatAndOrder() async throws {
        let suite = "FavoritesStoreTests.\(UUID())"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = FavoritesStore(defaults: defaults)
        let milo = FixtureCatService.cats[0]
        let luna = FixtureCatService.cats[1]
        let duplicate = Cat(id: milo.id, breedID: "other", breedName: "Other", imageName: "pawprint")

        store.add(milo)
        store.add(luna)
        store.add(duplicate)

        XCTAssertEqual(store.cats, [milo, luna])
        XCTAssertEqual(FavoritesStore(defaults: defaults).cats, [milo, luna])
    }

    @MainActor func testRemovedCatStaysRemovedAndReaddingAppends() async throws {
        let suite = "FavoritesStoreTests.\(UUID())"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = FavoritesStore(defaults: defaults)
        let milo = FixtureCatService.cats[0]
        let luna = FixtureCatService.cats[1]

        store.add(milo)
        store.add(luna)
        store.remove(id: milo.id)
        XCTAssertEqual(FavoritesStore(defaults: defaults).cats, [luna])

        store.add(milo)
        XCTAssertEqual(FavoritesStore(defaults: defaults).cats, [luna, milo])

        store.reset()
        XCTAssertTrue(store.cats.isEmpty)
        XCTAssertTrue(FavoritesStore(defaults: defaults).cats.isEmpty)
    }
}
