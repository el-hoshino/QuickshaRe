struct AddFavoriteAction: Sendable {
    private var execution: @MainActor @Sendable (Favorite) -> Void

    private init(execution: @escaping @MainActor @Sendable (Favorite) -> Void) {
        self.execution = execution
    }

    init(favoriteManager: any FavoriteManagerProtocol) {
        self.init(execution: favoriteManager.addFavorite)
    }

    static func emptyAction() -> Self {
        Self { _ in }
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
