import Foundation
import Testing
@testable import AppPackage

@MainActor
struct HistoryManagerTests {
    @Test
    func `Loading history uses the stored version`() throws {
        let suiteName = "HistoryManagerTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let versionKey = "HistoryManagerDefaultsVersion"
        let manager = HistoryManager(userDefaults: defaults)
        manager.addHistory("Saved with v1")
        let version = try #require(defaults.data(forKey: versionKey))

        defaults.removeObject(forKey: versionKey)
        manager.reloadHistories()
        #expect(manager.getHistories().isEmpty)

        defaults.set(Data(#"{"unknown":{}}"#.utf8), forKey: versionKey)
        manager.reloadHistories()
        #expect(manager.getHistories().isEmpty)

        defaults.set(version, forKey: versionKey)
        manager.reloadHistories()
        #expect(manager.getHistories() == ["Saved with v1"])
    }

    @Test
    func `Equivalent text keeps the latest UTF-8 bytes`() throws {
        let suiteName = "HistoryManagerTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let manager = HistoryManager(userDefaults: defaults)
        let latest = "\u{e9}"
        manager.addHistory("e\u{301}")
        manager.addHistory(latest)

        let saved = HistoryManager(userDefaults: defaults).getHistories()
        #expect(saved.count == 1)
        let text = try #require(saved.first)
        #expect(Array(text.utf8) == Array(latest.utf8))
    }
}
