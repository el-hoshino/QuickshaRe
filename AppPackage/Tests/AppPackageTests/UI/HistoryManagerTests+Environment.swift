import Foundation
import SwiftUI
import XCTest
@testable import AppPackage

extension HistoryManagerTests {
    func testHistoryActionsDoNothingAfterRemovingTheManager() throws {
        let suite = "HistoryManagerTests.\(UUID())"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let manager = HistoryManager(userDefaults: defaults)
        var environment = EnvironmentValues()
        environment._historyManager = manager
        environment.addHistory("Keep")

        environment._historyManager = nil
        environment.addHistory("Ignore")
        environment.deleteHistory(of: "Keep")
        environment.deleteAllHistories()
        environment.reloadHistories()

        XCTAssertFalse(environment.isHistoryAvailable)
        XCTAssertNil(environment.histories)
        XCTAssertEqual(manager.getHistories(), ["Keep"])
    }

    func testShareActionPreservesChangesMadeWhileLoadingAndSwitchingItems() throws {
        let suite = "HistoryManagerTests.\(UUID())"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let app = HistoryManager(userDefaults: defaults)
        let share = HistoryManager(userDefaults: defaults)
        var environment = EnvironmentValues()
        environment._historyManager = share
        let addSharedCode = environment.addHistory

        app.addHistory("App draft")
        addSharedCode("https://example.com")
        XCTAssertEqual(share.getHistories(), ["https://example.com", "App draft"])

        app.deleteHistory("App draft")
        XCTAssertEqual(app.getHistories(), ["https://example.com"])

        addSharedCode("Shared text")

        let reopened = HistoryManager(userDefaults: defaults)
        XCTAssertEqual(reopened.getHistories(), ["Shared text", "https://example.com"])
    }
}
