import Foundation
import XCTest
@testable import AppPackage

@MainActor
final class HistoryManagerTests: XCTestCase {
    func testLoadingHistoryUsesTheStoredVersion() throws {
        let suite = "HistoryManagerTests.\(UUID())"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let versionKey = "HistoryManagerDefaultsVersion"
        let manager = HistoryManager(userDefaults: defaults)
        manager.addHistory("Saved with v1")
        let version = try XCTUnwrap(defaults.data(forKey: versionKey))

        defaults.removeObject(forKey: versionKey)
        manager.reloadHistories()
        XCTAssertTrue(manager.getHistories().isEmpty)

        defaults.set(Data(#"{"unknown":{}}"#.utf8), forKey: versionKey)
        manager.reloadHistories()
        XCTAssertTrue(manager.getHistories().isEmpty)

        defaults.set(version, forKey: versionKey)
        manager.reloadHistories()
        XCTAssertEqual(manager.getHistories(), ["Saved with v1"])
    }

    func testRegeneratingEquivalentTextPersistsTheLatestUTF8() throws {
        let suite = "HistoryManagerTests.\(UUID())"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let manager = HistoryManager(userDefaults: defaults)
        let latest = "\u{e9}"
        manager.addHistory("e\u{301}")
        manager.addHistory(latest)

        let saved = HistoryManager(userDefaults: defaults).getHistories()
        XCTAssertEqual(saved.count, 1)
        let text = try XCTUnwrap(saved.first)
        XCTAssertEqual(Array(text.utf8), Array(latest.utf8))
    }
}
