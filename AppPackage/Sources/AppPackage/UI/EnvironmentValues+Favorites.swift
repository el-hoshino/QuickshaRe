import SwiftUI

public extension EnvironmentValues {
    @Entry var _favoriteManager: (any FavoriteManagerProtocol)?
}

extension EnvironmentValues {
    var isFavoritesAvailable: Bool {
        _favoriteManager != nil
    }

    @MainActor var reloadFavorites: ReloadFavoritesAction? {
        _favoriteManager?.reloadFavoritesAction
    }

    @MainActor var favorites: [Favorite]? {
        _favoriteManager?.getFavorites()
    }

    @MainActor var addFavorite: AddFavoriteAction? {
        _favoriteManager?.addFavoriteAction
    }

    @MainActor var deleteFavorite: DeleteFavoriteAction? {
        _favoriteManager?.deleteFavoriteAction
    }
}
