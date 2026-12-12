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

    private let userDefaults: UserDefaults = .init(suiteName: defaultSuiteName) ?? { // swiftlint:disable:this optional_default_value
        assertionFailure("Failed to initialize UserDefaults with suite name \(defaultSuiteName)")
        return .standard
    }()
    private let defaultsVersionKey = "HistoryManagerDefaultsVersion"
    private let defaultsHistoryKey = "HistoryManagerGenerationHistory"
    private let maxHistoryCount = 50

    private var histories: [History] = [] {
        didSet {
            saveHistories()
        }
    }

    public init() {
        guard let version: SaveDataVersion = userDefaults.loadCodable(forKey: defaultsVersionKey) else {
            return
        }

        switch version {
        case .v1:
            reloadHistories()
        }
    }

    private func saveHistories() {
        userDefaults.saveCodable(SaveDataVersion.v1, forKey: defaultsVersionKey)
        userDefaults.saveCodable(histories, forKey: defaultsHistoryKey)
        userDefaults.synchronize()
    }

}

extension HistoryManager: HistoryManagerProtocol {

    public func reloadHistories() {
        // swiftlint:disable:next optional_default_value
        histories = userDefaults.loadCodable(forKey: defaultsHistoryKey) ?? []
    }

    public func addHistory(_ history: History) {
        var updatedHistories = histories.filter { $0 != history }
        updatedHistories.append(history)
        while updatedHistories.count >= maxHistoryCount {
            updatedHistories.removeFirst()
        }
        histories = updatedHistories
    }

    public func deleteHistory(_ history: History) {
        guard histories.contains(history) else { return }
        histories.removeAll { $0 == history }
    }

    public func deleteAllHistories() {
        histories.removeAll()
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
        let element = try? JSONDecoder().decode(Element.self, from: data)
        return element
    }
}
