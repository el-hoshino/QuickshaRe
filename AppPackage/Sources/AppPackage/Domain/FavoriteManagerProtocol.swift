import Observation

@MainActor
public protocol FavoriteManagerProtocol: Sendable, Observable {
    func reloadFavorites()
    func getFavorites() -> [Favorite]
    func addFavorite(_ favorite: Favorite)
    func deleteFavorite(_ favorite: Favorite)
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
    @Entry var favoriteManager: (any FavoriteManagerProtocol)?
}

extension EnvironmentValues {
    @MainActor var favorites: [Favorite]? {
        favoriteManager?.getFavorites()
    }

    @MainActor var addFavorite: AddFavoriteAction? {
        favoriteManager?.addFavoriteAction
    }

    @MainActor var deleteFavorite: DeleteFavoriteAction? {
        favoriteManager?.deleteFavoriteAction
    }
}
