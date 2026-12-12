import Foundation
import Observation
import SwiftUI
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

    func testReloadDoesNotWriteBackARemovedKey() throws {
        let suiteName = "FavoriteManagerTests.\(UUID())"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let key = "favorites"
        let manager = FavoriteManager(userDefaults: defaults, favoritesKey: key)
        manager.addFavorite("お気に入り")
        var environment = EnvironmentValues()
        XCTAssertFalse(environment.isFavoritesAvailable)
        XCTAssertNil(environment.reloadFavorites)
        environment._favoriteManager = manager
        XCTAssertTrue(environment.isFavoritesAvailable)

        defaults.removeObject(forKey: key)
        try XCTUnwrap(environment.reloadFavorites)()

        XCTAssertTrue(manager.getFavorites().isEmpty)
        XCTAssertNil(defaults.object(forKey: key))
    }

    func testFavoriteActionsInvalidateOtherWindowWithoutReloading() throws {
        let suiteName = "FavoriteManagerTests.\(UUID())"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let manager = FavoriteManager(userDefaults: defaults, favoritesKey: "favorites")
        var firstWindow = EnvironmentValues()
        firstWindow._favoriteManager = manager
        var secondWindow = EnvironmentValues()
        secondWindow._favoriteManager = manager
        let favorite = "https://example.com"

        let secondWindowChanged = expectation(description: "Adding a favorite invalidates the other window")
        withObservationTracking {
            XCTAssertEqual(secondWindow.favorites, [])
        } onChange: {
            secondWindowChanged.fulfill()
        }
        try XCTUnwrap(firstWindow.addFavorite)(favorite)
        XCTAssertEqual(secondWindow.favorites, [favorite])
        XCTAssertEqual(XCTWaiter.wait(for: [secondWindowChanged], timeout: 0), .completed)

        let firstWindowChanged = expectation(description: "Removing a favorite invalidates the first window")
        withObservationTracking {
            XCTAssertEqual(firstWindow.favorites, [favorite])
        } onChange: {
            firstWindowChanged.fulfill()
        }
        try XCTUnwrap(secondWindow.deleteFavorite)(of: favorite)
        XCTAssertEqual(firstWindow.favorites, [])
        XCTAssertEqual(XCTWaiter.wait(for: [firstWindowChanged], timeout: 0), .completed)
    }
}
