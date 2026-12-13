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

    #if DEBUG
    static func preview(_ execution: @escaping @MainActor @Sendable () -> Void = {}) -> Self {
        Self(execution: execution)
    }
    #endif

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

    #if DEBUG
    static func preview(_ execution: @escaping @MainActor @Sendable (Favorite) -> Void = { _ in }) -> Self {
        Self(execution: execution)
    }
    #endif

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

    #if DEBUG
    static func preview(_ execution: @escaping @MainActor @Sendable (Favorite) -> Void = { _ in }) -> Self {
        Self(execution: execution)
    }
    #endif

    @MainActor
    func callAsFunction(of favorite: Favorite) {
        execution(favorite)
    }
}

extension FavoriteManagerProtocol {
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
