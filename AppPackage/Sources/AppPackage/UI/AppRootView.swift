//
//  AppRootView.swift
//  AppPackage
//
//  Created by 史翔新 on 2025/01/04.
//

import SwiftUI

/// Presents Create and the available Saved collections.
public struct AppRootView: View {
    @State private var qrCodeGenerator = QRPictureGenerator()
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.isHistoryAvailable) private var isHistoryAvailable
    @Environment(\.isFavoritesAvailable) private var isFavoritesAvailable
    @Environment(\.reloadHistories) private var reloadHistories
    @Environment(\.reloadFavorites) private var reloadFavorites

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
