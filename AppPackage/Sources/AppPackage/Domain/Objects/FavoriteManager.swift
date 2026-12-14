import Foundation
import Observation

@Observable
public final class FavoriteManager {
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

    // Remove this deinit when dropping iOS 26 support.
    // An implicit isolated deinitializer can crash outside a task (swiftlang/swift#88036).
    deinit {}
}

public extension FavoriteManager {
    func reloadFavorites() {
        favorites = userDefaults.stringArray(forKey: favoritesKey) ?? []
    }

    func getFavorites() -> [Favorite] {
        favorites
    }

    func addFavorite(_ favorite: Favorite) {
        reloadFavorites()
        guard !favorites.contains(favorite) else { return }
        favorites.insert(favorite, at: 0)
    }

    func deleteFavorite(_ favorite: Favorite) {
        reloadFavorites()
        guard let index = favorites.firstIndex(of: favorite) else { return }
        favorites.remove(at: index)
    }
}
