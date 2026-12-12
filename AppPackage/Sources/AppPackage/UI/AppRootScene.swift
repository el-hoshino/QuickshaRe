import SwiftUI

public struct AppRootScene: Scene {
    private var historyManager: any HistoryManagerProtocol
    private var favoriteManager: FavoriteManager

    public init(historyManager: any HistoryManagerProtocol, favoriteManager: FavoriteManager) {
        self.historyManager = historyManager
        self.favoriteManager = favoriteManager
    }

    public var body: some Scene {
        WindowGroup {
            AppRootView()
                .environment(\.historyManager, historyManager)
                .environment(\.favoriteManager, favoriteManager)
        }
    }
}
