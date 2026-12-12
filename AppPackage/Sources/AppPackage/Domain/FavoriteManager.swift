import Foundation
import Observation

@MainActor
@Observable
public final class FavoriteManager: FavoriteManagerProtocol {
    private let userDefaults: UserDefaults
    private let favoritesKey: String
    private var favorites: [Favorite] {
        didSet {
            guard favorites != oldValue else { return }
            let savedFavorites = userDefaults.stringArray(forKey: favoritesKey) ?? []
            guard favorites != savedFavorites else { return }
            userDefaults.set(favorites, forKey: favoritesKey)
        }
    }

    public init(userDefaults: UserDefaults, favoritesKey: String) {
        self.userDefaults = userDefaults
        self.favoritesKey = favoritesKey
        self.favorites = userDefaults.stringArray(forKey: favoritesKey) ?? []
    }

    public func reloadFavorites() {
        favorites = userDefaults.stringArray(forKey: favoritesKey) ?? []
    }

    public func getFavorites() -> [Favorite] {
        favorites
    }

    public func addFavorite(_ favorite: Favorite) {
        reloadFavorites()
        guard !favorites.contains(favorite) else { return }
        favorites.insert(favorite, at: 0)
    }

    public func deleteFavorite(_ favorite: Favorite) {
        reloadFavorites()
        guard let index = favorites.firstIndex(of: favorite) else { return }
        favorites.remove(at: index)
    }
}
