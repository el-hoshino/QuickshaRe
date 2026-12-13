import Foundation
import XCTest
@testable import AppPackage

@MainActor
final class HistoryActionTests: XCTestCase {
    #if DEBUG
    func testPreviewActionsUseTheSuppliedHistoryHandlers() {
        var calls: [String] = []
        let reload = ReloadHistoriesAction.preview { calls.append("reload") }
        let add = AddHistoryAction.preview { calls.append("add \($0)") }
        let delete = DeleteHistoryAction.preview { calls.append("delete \($0)") }
        let clear = DeleteAllHistoriesAction.preview { calls.append("clear") }

        reload()
        add("Draft")
        delete(of: "Link")
        clear()

        XCTAssertEqual(calls, ["reload", "add Draft", "delete Link", "clear"])
    }
    #endif

    func testHistoryActionsUpdateTheSharedStore() throws {
        let suite = "HistoryActionTests.\(UUID())"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let app = HistoryManager(userDefaults: defaults)
        let share = HistoryManager(userDefaults: defaults)
        let addDraft = AddHistoryAction(historyManager: app)
        let addSharedCode = AddHistoryAction(historyManager: share)
        let reloadApp = ReloadHistoriesAction(historyManager: app)
        let reloadShare = ReloadHistoriesAction(historyManager: share)
        let delete = DeleteHistoryAction(historyManager: app)
        let clear = DeleteAllHistoriesAction(historyManager: share)

        addDraft("Draft")
        addSharedCode("Link")
        reloadApp()
        XCTAssertEqual(app.getHistories(), ["Link", "Draft"])

        delete(of: "Draft")
        reloadShare()
        XCTAssertEqual(share.getHistories(), ["Link"])

        clear()
        reloadApp()
        XCTAssertTrue(app.getHistories().isEmpty)
    }
}
