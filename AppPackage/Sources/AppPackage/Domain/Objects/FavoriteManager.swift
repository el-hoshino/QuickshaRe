import Foundation
import Observation

// Isolate state and operations so the class can be released outside a task.
// On iOS 26.0, Swift can crash in an isolated deinitializer (swiftlang/swift#88036).
@Observable
public nonisolated final class FavoriteManager: Sendable {
    @MainActor private let userDefaults: UserDefaults
    private let favoritesKey: String
    @MainActor private var favorites: [Favorite] {
        didSet {
            guard favorites != oldValue else { return }
            let savedFavorites = userDefaults.stringArray(forKey: favoritesKey) ?? []
            guard favorites != savedFavorites else { return }
            userDefaults.set(favorites, forKey: favoritesKey)
        }
    }

    @MainActor
    public init(userDefaults: UserDefaults, favoritesKey: String) {
        self.userDefaults = userDefaults
        self.favoritesKey = favoritesKey
        self.favorites = userDefaults.stringArray(forKey: favoritesKey) ?? []
    }
}

@MainActor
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
