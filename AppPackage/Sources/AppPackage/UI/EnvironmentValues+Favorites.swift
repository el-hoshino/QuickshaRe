import SwiftUI

public extension EnvironmentValues {
    @Entry var _favoriteManager: (any FavoriteManagerProtocol)?
}

extension EnvironmentValues {
    var isFavoritesAvailable: Bool {
        _favoriteManager != nil
    }
}

@MainActor
extension EnvironmentValues {
    var reloadFavorites: ReloadFavoritesAction? {
        _favoriteManager?.reloadFavoritesAction
    }

    var favorites: [Favorite]? {
        _favoriteManager?.getFavorites()
    }

    var addFavorite: AddFavoriteAction? {
        _favoriteManager?.addFavoriteAction
    }

    var deleteFavorite: DeleteFavoriteAction? {
        _favoriteManager?.deleteFavoriteAction
    }
}
