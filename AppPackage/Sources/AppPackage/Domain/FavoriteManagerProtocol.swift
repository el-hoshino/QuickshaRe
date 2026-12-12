import Observation

@MainActor
public protocol FavoriteManagerProtocol: Sendable, Observable {
    func reloadFavorites()
    func getFavorites() -> [Favorite]
    func addFavorite(_ favorite: Favorite)
    func deleteFavorite(_ favorite: Favorite)
}

struct ReloadFavoritesAction: Sendable {
    private var execution: @MainActor @Sendable () -> Void

    fileprivate init(execution: @escaping @MainActor @Sendable () -> Void) {
        self.execution = execution
    }

    @MainActor
    func callAsFunction() {
        execution()
    }
}

struct AddFavoriteAction: Sendable {
    private var execution: @MainActor @Sendable (Favorite) -> Void

    fileprivate init(execution: @escaping @MainActor @Sendable (Favorite) -> Void) {
        self.execution = execution
    }

    static func preview(with execution: @escaping @MainActor @Sendable (Favorite) -> Void = { _ in }) -> Self {
        Self(execution: execution)
    }

    @MainActor
    func callAsFunction(_ favorite: Favorite) {
        execution(favorite)
    }
}

struct DeleteFavoriteAction: Sendable {
    private var execution: @MainActor @Sendable (Favorite) -> Void

    fileprivate init(execution: @escaping @MainActor @Sendable (Favorite) -> Void) {
        self.execution = execution
    }

    static func preview(with execution: @escaping @MainActor @Sendable (Favorite) -> Void = { _ in }) -> Self {
        Self(execution: execution)
    }

    @MainActor
    func callAsFunction(of favorite: Favorite) {
        execution(favorite)
    }
}

private extension FavoriteManagerProtocol {
    var reloadFavoritesAction: ReloadFavoritesAction {
        .init(execution: {
            reloadFavorites()
        })
    }

    var addFavoriteAction: AddFavoriteAction {
        .init(execution: { favorite in
            addFavorite(favorite)
        })
    }

    var deleteFavoriteAction: DeleteFavoriteAction {
        .init(execution: { favorite in
            deleteFavorite(favorite)
        })
    }
}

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
