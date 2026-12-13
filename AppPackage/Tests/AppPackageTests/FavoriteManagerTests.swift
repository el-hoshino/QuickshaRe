import Foundation
import XCTest
@testable import AppPackage

@MainActor
final class FavoriteManagerTests: XCTestCase {
    #if DEBUG
    func testPreviewActionsUseTheSuppliedFavoriteHandlers() {
        var calls: [String] = []
        let reload = ReloadFavoritesAction.preview { calls.append("reload") }
        let add = AddFavoriteAction.preview { calls.append("add \($0)") }
        let delete = DeleteFavoriteAction.preview { calls.append("delete \($0)") }

        reload()
        add("Link")
        delete(of: "Draft")

        XCTAssertEqual(calls, ["reload", "add Link", "delete Draft"])
    }
    #endif

    func testFavoriteActionsUseTheirManager() throws {
        let suite = "FavoriteManagerTests.\(UUID())"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let manager = FavoriteManager(userDefaults: defaults, favoritesKey: "favorites")
        let add = manager.addFavoriteAction
        let remove = manager.deleteFavoriteAction
        add("Link")
        XCTAssertEqual(defaults.stringArray(forKey: "favorites"), ["Link"])

        defaults.set(["Draft", "Link"], forKey: "favorites")
        manager.reloadFavoritesAction()
        XCTAssertEqual(manager.getFavorites(), ["Draft", "Link"])

        remove(of: "Link")
        XCTAssertEqual(manager.getFavorites(), ["Draft"])
    }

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
