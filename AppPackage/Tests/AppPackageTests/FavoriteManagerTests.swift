import Foundation
import Testing
@testable import AppPackage

@MainActor
struct FavoriteManagerTests {
    @Test
    func `Managers persist favorites under the injected key`() throws {
        let suiteName = "FavoriteManagerTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let key = "favorites"
        let manager = FavoriteManager(userDefaults: defaults, favoritesKey: key)
        let secondManager = FavoriteManager(userDefaults: defaults, favoritesKey: key)
        let otherKey = FavoriteManager(userDefaults: defaults, favoritesKey: "other-favorites")

        manager.addFavorite("https://example.com")
        secondManager.addFavorite("お気に入り")
        manager.addFavorite("https://example.com")

        let expected = ["お気に入り", "https://example.com"]
        #expect(manager.getFavorites() == expected)
        #expect(defaults.stringArray(forKey: key) == expected)
        #expect(otherKey.getFavorites().isEmpty)

        secondManager.deleteFavorite("https://example.com")
        manager.reloadFavorites()
        #expect(manager.getFavorites() == ["お気に入り"])
        let reopened = FavoriteManager(userDefaults: defaults, favoritesKey: key)
        #expect(reopened.getFavorites() == ["お気に入り"])
    }
}
