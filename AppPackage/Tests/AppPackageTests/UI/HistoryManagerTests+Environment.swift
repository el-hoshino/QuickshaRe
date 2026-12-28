import Foundation
import Observation
import SwiftUI
import Testing
@testable import AppPackage

extension HistoryManagerTests {
    @Test
    func `History actions do nothing after manager removal`() throws {
        let suiteName = "HistoryManagerTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let manager = HistoryManager(userDefaults: defaults)
        var environment = EnvironmentValues()
        environment._historyManager = manager
        environment.addHistory("Keep")

        environment._historyManager = nil
        environment.addHistory("Ignore")
        environment.deleteHistory(of: "Keep")
        environment.deleteAllHistories()
        environment.reloadHistories()

        #expect(!environment.isHistoryAvailable)
        #expect(environment.histories == nil)
        #expect(manager.getHistories() == ["Keep"])
    }

    @Test
    func `Reloading history notifies the app of shared codes`() async throws {
        let suiteName = "HistoryManagerTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        var app = EnvironmentValues()
        app._historyManager = HistoryManager(userDefaults: defaults)
        var share = EnvironmentValues()
        share._historyManager = HistoryManager(userDefaults: defaults)

        await confirmation("Reloading invalidates the app's history") { changed in
            withObservationTracking {
                #expect(app.histories == [])
            } onChange: {
                changed()
            }

            share.addHistory("Shared text")
            #expect(app.histories == [])
            app.reloadHistories()

            #expect(app.histories == ["Shared text"])
        }
    }

    @Test
    func `Sharing preserves edits made while loading and switching items`() throws {
        let suiteName = "HistoryManagerTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let app = HistoryManager(userDefaults: defaults)
        let share = HistoryManager(userDefaults: defaults)
        var environment = EnvironmentValues()
        environment._historyManager = share
        let addSharedCode = environment.addHistory

        app.addHistory("App draft")
        addSharedCode("https://example.com")
        #expect(share.getHistories() == ["https://example.com", "App draft"])

        app.deleteHistory("App draft")
        #expect(app.getHistories() == ["https://example.com"])

        addSharedCode("Shared text")

        let reopened = HistoryManager(userDefaults: defaults)
        #expect(reopened.getHistories() == ["Shared text", "https://example.com"])
    }
}
