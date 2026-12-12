//
//  HistoryManagerProtocol.swift
//
//
//  Created by 史 翔新 on 2023/03/24.
//

import Foundation
import Observation

// A history manager protocol
@MainActor
public protocol HistoryManagerProtocol: Sendable, Observable {
    func reloadHistories()
    func addHistory(_ history: History)
    func deleteHistory(_ history: History)
    func deleteAllHistories()
    func getHistories() -> [History]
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

import SwiftUI

public extension EnvironmentValues {
    @Entry var historyManager: HistoryManagerProtocol?
    @MainActor var histories: [History]? {
        historyManager?.getHistories()
    }
    @MainActor var addHistory: AddHistoryAction? {
        historyManager?.addHistoryAction
    }
    @MainActor var deleteHistory: DeleteHistoryAction? {
        historyManager?.deleteHistoryAction
    }
    @MainActor var deleteAllHistories: DeleteAllHistoriesAction? {
        historyManager?.deleteAllHistoriesAction
    }
}
