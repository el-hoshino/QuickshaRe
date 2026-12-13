import Foundation
import XCTest
@testable import AppPackage

@MainActor
final class FavoriteManagerTests: XCTestCase {
    func testManagersPersistFavoritesUnderTheInjectedKey() throws {
        let suiteName = "FavoriteManagerTests.\(UUID())"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let key = "favorites"
        let manager = FavoriteManager(userDefaults: defaults, favoritesKey: key)
        let secondManager = FavoriteManager(userDefaults: defaults, favoritesKey: key)
        let otherKey = FavoriteManager(userDefaults: defaults, favoritesKey: "other-favorites")

        manager.addFavorite("https://example.com")
        secondManager.addFavorite("お気に入り")
        manager.addFavorite("https://example.com")

        let expected = ["お気に入り", "https://example.com"]
        XCTAssertEqual(manager.getFavorites(), expected)
        XCTAssertEqual(defaults.stringArray(forKey: key), expected)
        XCTAssertTrue(otherKey.getFavorites().isEmpty)

        secondManager.deleteFavorite("https://example.com")
        manager.reloadFavorites()
        XCTAssertEqual(manager.getFavorites(), ["お気に入り"])
        let reopened = FavoriteManager(userDefaults: defaults, favoritesKey: key)
        XCTAssertEqual(reopened.getFavorites(), ["お気に入り"])
    }
}
