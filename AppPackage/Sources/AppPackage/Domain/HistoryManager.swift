//
//  HistoryManager.swift
//
//
//  Created by 史 翔新 on 2023/03/24.
//

import Foundation
import Observation

private let defaultSuiteName = "group.net.crazism.QuickshaRe"

@MainActor
@Observable
public final class HistoryManager {

    private enum SaveDataVersion: Codable {
        // swiftlint:disable:next identifier_name
        case v1
    }

    private let userDefaults: UserDefaults
    private let defaultsVersionKey = "HistoryManagerDefaultsVersion"
    private let defaultsHistoryKey = "HistoryManagerGenerationHistory"
    private let maxHistoryCount = 50
    private var histories: [History] = []

    /// Opens the history shared by the app and its share extension.
    public convenience init() {
        if let defaults = UserDefaults(suiteName: defaultSuiteName) {
            self.init(userDefaults: defaults)
        } else {
            assertionFailure("Failed to initialize UserDefaults with suite name \(defaultSuiteName)")
            self.init(userDefaults: .standard)
        }
    }

    init(userDefaults: UserDefaults) {
        self.userDefaults = userDefaults
        reloadHistories()
    }

    private func storedHistories() -> [History] {
        let version: SaveDataVersion? = userDefaults.loadCodable(forKey: defaultsVersionKey)
        if version == .v1, let saved: [History] = userDefaults.loadCodable(forKey: defaultsHistoryKey) {
            return saved
        } else {
            return []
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
        if let data = data(forKey: key) {
            return try? JSONDecoder().decode(Element.self, from: data)
        } else {
            return nil
        }
    }
}
