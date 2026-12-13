import SwiftUI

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
