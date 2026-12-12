import SwiftUI

public struct AppRootScene: Scene {
    @State private var favoriteManager: any FavoriteManagerProtocol = FavoriteManager(
        userDefaults: .standard,
        favoritesKey: "FavoriteQRContents"
    )

    public init() {}

    public var body: some Scene {
        WindowGroup {
            AppRootView()
                .environment(\.favoriteManager, favoriteManager)
        }
    }
}
