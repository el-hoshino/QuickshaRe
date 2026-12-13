import SwiftUI

public extension EnvironmentValues {
    @Entry var _historyManager: HistoryManagerProtocol?
}

extension EnvironmentValues {
    var isHistoryAvailable: Bool {
        _historyManager != nil
    }
}

@MainActor
extension EnvironmentValues {
    public var histories: [History]? {
        _historyManager?.getHistories()
    }

    public var addHistory: AddHistoryAction? {
        _historyManager?.addHistoryAction
    }

    public var deleteHistory: DeleteHistoryAction? {
        _historyManager?.deleteHistoryAction
    }

    public var deleteAllHistories: DeleteAllHistoriesAction? {
        _historyManager?.deleteAllHistoriesAction
    }

    var reloadHistories: ReloadHistoriesAction? {
        _historyManager?.reloadHistoriesAction
    }
}
