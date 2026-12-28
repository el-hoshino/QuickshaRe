import Foundation
import Testing
@testable import AppPackage

@MainActor
struct FavoriteActionTests {
    #if DEBUG
    @Test
    func `Preview actions call the supplied favorite handlers`() {
        var calls: [String] = []
        let reload = ReloadFavoritesAction.preview { calls.append("reload") }
        let add = AddFavoriteAction.preview { calls.append("add \($0)") }
        let delete = DeleteFavoriteAction.preview { calls.append("delete \($0)") }

        reload()
        add("Link")
        delete(of: "Draft")

        #expect(calls == ["reload", "add Link", "delete Draft"])
    }
    #endif

    @Test
    func `Favorite actions use their manager`() throws {
        let suiteName = "FavoriteActionTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let manager = FavoriteManager(userDefaults: defaults, favoritesKey: "favorites")
        let add = AddFavoriteAction(favoriteManager: manager)
        let reload = ReloadFavoritesAction(favoriteManager: manager)
        let remove = DeleteFavoriteAction(favoriteManager: manager)

        add("Link")
        #expect(defaults.stringArray(forKey: "favorites") == ["Link"])

        defaults.set(["Draft", "Link"], forKey: "favorites")
        reload()
        #expect(manager.getFavorites() == ["Draft", "Link"])

        remove(of: "Link")
        #expect(manager.getFavorites() == ["Draft"])
    }
}
