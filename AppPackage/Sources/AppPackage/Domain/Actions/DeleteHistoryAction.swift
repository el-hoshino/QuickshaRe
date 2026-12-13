public struct DeleteHistoryAction: Sendable {
    private var execution: @MainActor @Sendable (History) -> Void

    private init(execution: @escaping @MainActor @Sendable (History) -> Void) {
        self.execution = execution
    }

    init(historyManager: any HistoryManagerProtocol) {
        self.init(execution: historyManager.deleteHistory)
    }

    static func emptyAction() -> Self {
        Self { _ in }
    }

    #if DEBUG
    public static func preview(_ execution: @escaping @MainActor @Sendable (History) -> Void = { _ in }) -> Self {
        Self(execution: execution)
    }
    #endif

    @MainActor
    public func callAsFunction(of history: History) {
        execution(history)
    }
}
