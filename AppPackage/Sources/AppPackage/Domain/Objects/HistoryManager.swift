//
//  HistoryManager.swift
//
//
//  Created by 史 翔新 on 2023/03/24.
//

import Foundation
import Observation

private let defaultSuiteName: String = "group.net.crazism.QuickshaRe"

@Observable
public final class HistoryManager {

    private enum SaveDataVersion: Codable {
        // swiftlint:disable:next identifier_name
        case v1
    }

    private let userDefaults: UserDefaults
    private let defaultsVersionKey: String = "HistoryManagerDefaultsVersion"
    private let defaultsHistoryKey: String = "HistoryManagerGenerationHistory"
    private let maxHistoryCount: Int = 50
    private var histories: [History] = []

    /// Opens the history shared by the app and its share extension.
    public convenience init() {
        guard let defaults = UserDefaults(suiteName: defaultSuiteName) else {
            assertionFailure("Failed to initialize UserDefaults with suite name \(defaultSuiteName)")
            self.init(userDefaults: .standard)
            return
        }
        self.init(userDefaults: defaults)
    }

    init(userDefaults: UserDefaults) {
        self.userDefaults = userDefaults
        reloadHistories()
    }

    // No cleanup needs the main actor. In iOS 26.0, Swift can crash when it
    // runs an isolated deinitializer outside a task (swiftlang/swift#88036).
    nonisolated deinit {}

    private func storedHistories() -> [History] {
        guard let version: SaveDataVersion = userDefaults.loadCodable(forKey: defaultsVersionKey) else {
            return []
        }
        switch version {
        case .v1:
            return userDefaults.loadCodable(forKey: defaultsHistoryKey) ?? []
        }
    }

    private func updateHistories(_ update: (inout [History]) -> Void) {
        // The app can edit history while the extension waits for a provider or a new selection.
        var updated = storedHistories()
        update(&updated)
        histories = updated

        userDefaults.saveCodable(SaveDataVersion.v1, forKey: defaultsVersionKey)
        userDefaults.saveCodable(updated, forKey: defaultsHistoryKey)
        userDefaults.synchronize()
    }
}

extension HistoryManager: HistoryManagerProtocol {
    public func reloadHistories() {
        histories = storedHistories()
    }

    public func addHistory(_ history: History) {
        updateHistories { entries in
            entries.removeAll { $0 == history }
            entries.append(history)
            while entries.count >= maxHistoryCount {
                entries.removeFirst()
            }
        }
    }

    public func deleteHistory(_ history: History) {
        updateHistories { entries in
            entries.removeAll { $0 == history }
        }
    }

    public func deleteAllHistories() {
        updateHistories { entries in
            entries.removeAll()
        }
    }

    public func getHistories() -> [History] {
        histories.reversed()
    }
}

private extension UserDefaults {
    func saveCodable<Element: Codable>(_ value: Element, forKey key: String) {
        let data = try? JSONEncoder().encode(value)
        setValue(data, forKey: key)
    }

    func loadCodable<Element: Codable>(forKey key: String) -> Element? {
        guard let data = data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(Element.self, from: data)
    }
}
