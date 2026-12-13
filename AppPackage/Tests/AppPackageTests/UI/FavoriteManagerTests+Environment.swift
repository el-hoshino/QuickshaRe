import Foundation
import Observation
import SwiftUI
import XCTest
@testable import AppPackage

extension FavoriteManagerTests {
    func testFavoriteActionsDoNothingAfterRemovingTheManager() throws {
        let suite = "FavoriteManagerTests.\(UUID())"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let manager = FavoriteManager(userDefaults: defaults, favoritesKey: "favorites")
        var environment = EnvironmentValues()
        environment._favoriteManager = manager
        environment.addFavorite("Keep")

        environment._favoriteManager = nil
        environment.addFavorite("Ignore")
        environment.deleteFavorite(of: "Keep")
        environment.reloadFavorites()

        XCTAssertFalse(environment.isFavoritesAvailable)
        XCTAssertNil(environment.favorites)
        XCTAssertEqual(manager.getFavorites(), ["Keep"])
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
        environment._favoriteManager = manager
        XCTAssertTrue(environment.isFavoritesAvailable)

        defaults.removeObject(forKey: key)
        environment.reloadFavorites()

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
        firstWindow.addFavorite(favorite)
        XCTAssertEqual(secondWindow.favorites, [favorite])
        XCTAssertEqual(XCTWaiter.wait(for: [secondWindowChanged], timeout: 0), .completed)

        let firstWindowChanged = expectation(description: "Removing a favorite invalidates the first window")
        withObservationTracking {
            XCTAssertEqual(firstWindow.favorites, [favorite])
        } onChange: {
            firstWindowChanged.fulfill()
        }
        secondWindow.deleteFavorite(of: favorite)
        XCTAssertEqual(firstWindow.favorites, [])
        XCTAssertEqual(XCTWaiter.wait(for: [firstWindowChanged], timeout: 0), .completed)
    }
}
