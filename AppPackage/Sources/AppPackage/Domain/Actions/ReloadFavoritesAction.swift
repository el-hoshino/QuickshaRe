struct ReloadFavoritesAction: Sendable {
    private var execution: @MainActor @Sendable () -> Void

    private init(execution: @escaping @MainActor @Sendable () -> Void) {
        self.execution = execution
    }

    init(favoriteManager: any FavoriteManagerProtocol) {
        self.init(execution: favoriteManager.reloadFavorites)
    }

    static func emptyAction() -> Self {
        Self {}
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
