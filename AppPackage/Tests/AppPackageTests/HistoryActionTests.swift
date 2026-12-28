import Foundation
import Testing
@testable import AppPackage

@MainActor
struct HistoryActionTests {
    #if DEBUG
    @Test
    func `Preview actions call the supplied history handlers`() {
        var calls: [String] = []
        let reload = ReloadHistoriesAction.preview { calls.append("reload") }
        let add = AddHistoryAction.preview { calls.append("add \($0)") }
        let delete = DeleteHistoryAction.preview { calls.append("delete \($0)") }
        let clear = DeleteAllHistoriesAction.preview { calls.append("clear") }

        reload()
        add("Draft")
        delete(of: "Link")
        clear()

        #expect(calls == ["reload", "add Draft", "delete Link", "clear"])
    }
    #endif

    @Test
    func `History actions update the shared store`() throws {
        let suiteName = "HistoryActionTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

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
        #expect(app.getHistories() == ["Link", "Draft"])

        delete(of: "Draft")
        reloadShare()
        #expect(share.getHistories() == ["Link"])

        clear()
        reloadApp()
        #expect(app.getHistories().isEmpty)
    }
}
