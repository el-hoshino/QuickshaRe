//
//  AppRootView.swift
//  AppPackage
//
//  Created by 史翔新 on 2025/01/04.
//

import SwiftUI

/// Presents Create and the available Saved collections.
public struct AppRootView: View {
    @State private var qrCodeGenerator: QRPictureGenerator = .init()
    @Environment(\.scenePhase) var scenePhase: ScenePhase
    @Environment(\.isHistoryAvailable) var isHistoryAvailable: Bool
    @Environment(\.isFavoritesAvailable) var isFavoritesAvailable: Bool
    @Environment(\.reloadHistories) var reloadHistories: ReloadHistoriesAction?
    @Environment(\.reloadFavorites) var reloadFavorites: ReloadFavoritesAction?

    /// Creates the tab hierarchy and supplies its QR generator.
    public init() {}

    public var body: some View {
        TabView {
            Tab("Create", systemImage: "qrcode") {
                TextInputView()
            }
            if isHistoryAvailable || isFavoritesAvailable {
                Tab("Saved", systemImage: "archivebox") {
                    SavedView()
                }
            }
        }
        .environment(\.qrCodeGenerator, qrCodeGenerator)
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            reloadHistories?()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            reloadFavorites?()
        }
    }
}

#Preview {
    AppRootView()
        .environment(\._historyManager, HistoryManager())
        .environment(\._favoriteManager, FavoriteManager(
            userDefaults: .standard,
            favoritesKey: "FavoriteQRPreviewContents"
        ))
}
