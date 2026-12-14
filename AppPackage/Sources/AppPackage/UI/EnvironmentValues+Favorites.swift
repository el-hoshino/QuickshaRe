import SwiftUI

public extension EnvironmentValues {
    @Entry var _favoriteManager: FavoriteManager?
}

extension EnvironmentValues {
    var isFavoritesAvailable: Bool {
        _favoriteManager != nil
    }

    var reloadFavorites: ReloadFavoritesAction {
        guard let favoriteManager = _favoriteManager else { return .emptyAction() }
        return ReloadFavoritesAction(favoriteManager: favoriteManager)
    }

    var favorites: [Favorite]? {
        _favoriteManager?.getFavorites()
    }

    var addFavorite: AddFavoriteAction {
        guard let favoriteManager = _favoriteManager else { return .emptyAction() }
        return AddFavoriteAction(favoriteManager: favoriteManager)
    }

    var deleteFavorite: DeleteFavoriteAction {
        guard let favoriteManager = _favoriteManager else { return .emptyAction() }
        return DeleteFavoriteAction(favoriteManager: favoriteManager)
    }
}
