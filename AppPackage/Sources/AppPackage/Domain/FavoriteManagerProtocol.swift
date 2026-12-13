import Observation

@MainActor
public protocol FavoriteManagerProtocol: Sendable, Observable {
    func reloadFavorites()
    func getFavorites() -> [Favorite]
    func addFavorite(_ favorite: Favorite)
    func deleteFavorite(_ favorite: Favorite)
}
