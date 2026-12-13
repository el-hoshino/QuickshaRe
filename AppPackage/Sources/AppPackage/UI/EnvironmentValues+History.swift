import SwiftUI

struct ReloadHistoriesAction: Sendable {
    private var execution: @MainActor @Sendable () -> Void

    fileprivate init(execution: @escaping @MainActor @Sendable () -> Void) {
        self.execution = execution
    }

    @MainActor
    func callAsFunction() {
        execution()
    }
}

public struct AddHistoryAction: Sendable {
    private var execution: @MainActor @Sendable (_ history: History) -> Void
    fileprivate init(execution: @escaping @MainActor @Sendable (History) -> Void) {
        self.execution = execution
    }
    public static func preview(with execution: @escaping @MainActor @Sendable (History) -> Void = { _ in }) -> Self {
        return self.init(execution: {
            print(#file, #line, #function)
            execution($0)
        })
    }
    @MainActor
    public func callAsFunction(_ history: History) {
        execution(history)
    }
}

public struct DeleteHistoryAction: Sendable {
    private var execution: @MainActor @Sendable (_ history: History) -> Void
    fileprivate init(execution: @escaping @MainActor @Sendable (History) -> Void) {
        self.execution = execution
    }
    public static func preview(with execution: @escaping @MainActor @Sendable (History) -> Void = { _ in }) -> Self {
        return self.init(execution: {
            print(#file, #line, #function)
            execution($0)
        })
    }
    @MainActor
    public func callAsFunction(of history: History) {
        execution(history)
    }
}

public struct DeleteAllHistoriesAction: Sendable {
    private var execution: @MainActor @Sendable () -> Void
    fileprivate init(execution: @escaping @MainActor @Sendable () -> Void) {
        self.execution = execution
    }
    public static func preview(with execution: @escaping @MainActor @Sendable () -> Void = {}) -> Self {
        return self.init(execution: {
            print(#file, #line, #function)
            execution()
        })
    }
    @MainActor
    public func callAsFunction() {
        execution()
    }
}

private extension HistoryManagerProtocol {
    var reloadHistoriesAction: ReloadHistoriesAction {
        .init(execution: {
            reloadHistories()
        })
    }

    var addHistoryAction: AddHistoryAction {
        .init(execution: { history in
            addHistory(history)
        })
    }
    var deleteHistoryAction: DeleteHistoryAction {
        .init(execution: { history in
            deleteHistory(history)
        })
    }
    var deleteAllHistoriesAction: DeleteAllHistoriesAction {
        .init(execution: {
            deleteAllHistories()
        })
    }
}

public extension EnvironmentValues {
    @Entry var _historyManager: HistoryManagerProtocol?
    @MainActor var histories: [History]? {
        _historyManager?.getHistories()
    }
    @MainActor var addHistory: AddHistoryAction? {
        _historyManager?.addHistoryAction
    }
    @MainActor var deleteHistory: DeleteHistoryAction? {
        _historyManager?.deleteHistoryAction
    }
    @MainActor var deleteAllHistories: DeleteAllHistoriesAction? {
        _historyManager?.deleteAllHistoriesAction
    }
}

extension EnvironmentValues {
    var isHistoryAvailable: Bool {
        _historyManager != nil
    }

    @MainActor var reloadHistories: ReloadHistoriesAction? {
        _historyManager?.reloadHistoriesAction
    }
}
