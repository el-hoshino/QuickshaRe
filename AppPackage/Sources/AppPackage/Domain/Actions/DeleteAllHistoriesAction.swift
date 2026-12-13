public struct DeleteAllHistoriesAction: Sendable {
    private var execution: @MainActor @Sendable () -> Void

    private init(execution: @escaping @MainActor @Sendable () -> Void) {
        self.execution = execution
    }

    init(historyManager: any HistoryManagerProtocol) {
        self.init(execution: historyManager.deleteAllHistories)
    }

    static func emptyAction() -> Self {
        Self {}
    }

    #if DEBUG
    public static func preview(_ execution: @escaping @MainActor @Sendable () -> Void = {}) -> Self {
        Self(execution: execution)
    }
    #endif

    @MainActor
    public func callAsFunction() {
        execution()
    }
}
