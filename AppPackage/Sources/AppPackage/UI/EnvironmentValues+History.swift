import SwiftUI

public extension EnvironmentValues {
    @Entry var _historyManager: (any HistoryManagerProtocol)?

    var histories: [History]? {
        _historyManager?.getHistories()
    }

    var addHistory: AddHistoryAction {
        guard let historyManager = _historyManager else { return .emptyAction() }
        return AddHistoryAction(historyManager: historyManager)
    }

    var deleteHistory: DeleteHistoryAction {
        guard let historyManager = _historyManager else { return .emptyAction() }
        return DeleteHistoryAction(historyManager: historyManager)
    }

    var deleteAllHistories: DeleteAllHistoriesAction {
        guard let historyManager = _historyManager else { return .emptyAction() }
        return DeleteAllHistoriesAction(historyManager: historyManager)
    }
}

extension EnvironmentValues {
    var isHistoryAvailable: Bool {
        _historyManager != nil
    }

    var reloadHistories: ReloadHistoriesAction {
        guard let historyManager = _historyManager else { return .emptyAction() }
        return ReloadHistoriesAction(historyManager: historyManager)
    }
}
