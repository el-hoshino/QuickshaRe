//
//  AppRootView.swift
//  AppPackage
//
//  Created by 史翔新 on 2025/01/04.
//

import SwiftUI

public struct AppRootView: View {
    
    @State private var qrCodeGenerator: QRCodeGeneratorObject = QRPictureGenerator()
    @State private var historyManager: HistoryManagerProtocol = HistoryManager()
    @Environment(\.scenePhase) var scenePhase: ScenePhase
    @Environment(\.favoriteManager) private var favoriteManager

    public init() {}

    public var body: some View {
        TextInputView()
            .toolbar {
                toolbarContent
            }
            .environment(\.qrCodeGenerator, qrCodeGenerator)
            .environment(\.historyManager, historyManager)
            .onChange(of: scenePhase) { _, newValue in
                if newValue == .active {
                    historyManager.reloadHistories()
                }
            }
            .onChange(of: scenePhase) { _, newValue in
                if newValue == .active {
                    favoriteManager?.reloadFavorites()
                }
            }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {

        ToolbarItemGroup(placement: .bottomBar) {
            Spacer()

            if favoriteManager != nil {
                SheetLink {
                    TextFavoritesView()
                } label: {
                    Label("Favorites", systemImage: "star")
                        .labelStyle(.titleAndIcon)
                }
                .buttonStyle(.borderless)
            }

            SheetLink {
                TextHistoryView()
            } label: {
                Label("History", systemImage: "archivebox")
                    .labelStyle(.titleAndIcon)
            }
            .buttonStyle(.borderless)
        }

    }

}

#Preview {
    @Previewable @State var favorites = FavoriteManager(
        userDefaults: .standard,
        favoritesKey: "FavoriteQRPreviewContents"
    )

    AppRootView()
        .environment(\.favoriteManager, favorites)
}
