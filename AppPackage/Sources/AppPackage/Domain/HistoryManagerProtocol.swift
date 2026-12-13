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
