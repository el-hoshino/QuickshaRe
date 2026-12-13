import Foundation
import XCTest
@testable import AppPackage

@MainActor
final class FavoriteActionTests: XCTestCase {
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
        let suite = "FavoriteActionTests.\(UUID())"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let manager = FavoriteManager(userDefaults: defaults, favoritesKey: "favorites")
        let add = AddFavoriteAction(favoriteManager: manager)
        let reload = ReloadFavoritesAction(favoriteManager: manager)
        let remove = DeleteFavoriteAction(favoriteManager: manager)

        add("Link")
        XCTAssertEqual(defaults.stringArray(forKey: "favorites"), ["Link"])

        defaults.set(["Draft", "Link"], forKey: "favorites")
        reload()
        XCTAssertEqual(manager.getFavorites(), ["Draft", "Link"])

        remove(of: "Link")
        XCTAssertEqual(manager.getFavorites(), ["Draft"])
    }
}
