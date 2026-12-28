import Foundation
import Observation
import SwiftUI
import Testing
@testable import AppPackage

extension FavoriteManagerTests {
    @Test
    func `Favorite actions do nothing after manager removal`() throws {
        let suiteName = "FavoriteManagerTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let manager = FavoriteManager(userDefaults: defaults, favoritesKey: "favorites")
        var environment = EnvironmentValues()
        environment._favoriteManager = manager
        environment.addFavorite("Keep")

        environment._favoriteManager = nil
        environment.addFavorite("Ignore")
        environment.deleteFavorite(of: "Keep")
        environment.reloadFavorites()

        #expect(!environment.isFavoritesAvailable)
        #expect(environment.favorites == nil)
        #expect(manager.getFavorites() == ["Keep"])
    }

    @Test
    func `Reloading leaves a removed key absent`() throws {
        let suiteName = "FavoriteManagerTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let key = "favorites"
        let manager = FavoriteManager(userDefaults: defaults, favoritesKey: key)
        manager.addFavorite("お気に入り")
        var environment = EnvironmentValues()
        #expect(!environment.isFavoritesAvailable)
        environment._favoriteManager = manager
        #expect(environment.isFavoritesAvailable)

        defaults.removeObject(forKey: key)
        environment.reloadFavorites()

        #expect(manager.getFavorites().isEmpty)
        #expect(defaults.object(forKey: key) == nil)
    }

    @Test
    func `Favorite changes invalidate the other window without reloading`() async throws {
        let suiteName = "FavoriteManagerTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let manager = FavoriteManager(userDefaults: defaults, favoritesKey: "favorites")
        var firstWindow = EnvironmentValues()
        firstWindow._favoriteManager = manager
        var secondWindow = EnvironmentValues()
        secondWindow._favoriteManager = manager
        let favorite = "https://example.com"

        await confirmation("Adding a favorite invalidates the other window") { changed in
            withObservationTracking {
                #expect(secondWindow.favorites == [])
            } onChange: {
                changed()
            }
            firstWindow.addFavorite(favorite)
            #expect(secondWindow.favorites == [favorite])
        }

        await confirmation("Removing a favorite invalidates the first window") { changed in
            withObservationTracking {
                #expect(firstWindow.favorites == [favorite])
            } onChange: {
                changed()
            }
            secondWindow.deleteFavorite(of: favorite)
            #expect(firstWindow.favorites == [])
        }
    }
}
