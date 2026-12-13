import SwiftUI

public extension EnvironmentValues {
    @Entry var _historyManager: HistoryManagerProtocol?

    var histories: [History]? {
        _historyManager?.getHistories()
    }

    var addHistory: AddHistoryAction? {
        _historyManager?.addHistoryAction
    }

    var deleteHistory: DeleteHistoryAction? {
        _historyManager?.deleteHistoryAction
    }

    var deleteAllHistories: DeleteAllHistoriesAction? {
        _historyManager?.deleteAllHistoriesAction
    }
}

extension EnvironmentValues {
    var isHistoryAvailable: Bool {
        _historyManager != nil
    }

    var reloadHistories: ReloadHistoriesAction? {
        _historyManager?.reloadHistoriesAction
    }
}
