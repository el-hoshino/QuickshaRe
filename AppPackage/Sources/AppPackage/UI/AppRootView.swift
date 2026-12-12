//
//  AppRootView.swift
//  AppPackage
//
//  Created by 史翔新 on 2025/01/04.
//

import SwiftUI

public struct AppRootView: View {
    
    @State private var qrCodeGenerator: QRCodeGeneratorObject = QRPictureGenerator()
    @Environment(\.scenePhase) var scenePhase: ScenePhase
    @Environment(\.historyManager) private var historyManager
    @Environment(\.favoriteManager) private var favoriteManager

    public init() {}

    public var body: some View {
        TextInputView()
            .toolbar {
                toolbarContent
            }
            .environment(\.qrCodeGenerator, qrCodeGenerator)
            .onChange(of: scenePhase) { _, newValue in
                if newValue == .active {
                    historyManager?.reloadHistories()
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

            if historyManager != nil {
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

}

#Preview {
    AppRootView()
        .environment(\.historyManager, HistoryManager())
        .environment(\.favoriteManager, FavoriteManager(
            userDefaults: .standard,
            favoritesKey: "FavoriteQRPreviewContents"
        ))
}
