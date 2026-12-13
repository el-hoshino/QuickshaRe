import Foundation
import SwiftUI
import XCTest
@testable import AppPackage

@MainActor
final class HistoryManagerTests: XCTestCase {
    func testShareActionPreservesChangesMadeWhileLoadingAndSwitchingItems() throws {
        let suite = "HistoryManagerTests.\(UUID())"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let app = HistoryManager(userDefaults: defaults)
        let share = HistoryManager(userDefaults: defaults)
        var environment = EnvironmentValues()
        environment._historyManager = share
        let addSharedCode = try XCTUnwrap(environment.addHistory)

        app.addHistory("App draft")
        addSharedCode("https://example.com")
        XCTAssertEqual(share.getHistories(), ["https://example.com", "App draft"])

        app.deleteHistory("App draft")
        XCTAssertEqual(app.getHistories(), ["https://example.com"])

        addSharedCode("Shared text")

        let reopened = HistoryManager(userDefaults: defaults)
        XCTAssertEqual(reopened.getHistories(), ["Shared text", "https://example.com"])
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
