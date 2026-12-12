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
    @Environment(\.isHistoryAvailable) private var isHistoryAvailable
    @Environment(\.isFavoritesAvailable) private var isFavoritesAvailable
    @Environment(\.reloadHistories) private var reloadHistories
    @Environment(\.reloadFavorites) private var reloadFavorites

    public init() {}

    public var body: some View {
        TextInputView()
            .toolbar {
                toolbarContent
            }
            .environment(\.qrCodeGenerator, qrCodeGenerator)
            .onChange(of: scenePhase) { _, newValue in
                if newValue == .active {
                    reloadHistories?()
                }
            }
            .onChange(of: scenePhase) { _, newValue in
                if newValue == .active {
                    reloadFavorites?()
                }
            }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {

        ToolbarItemGroup(placement: .bottomBar) {
            Spacer()

            if isFavoritesAvailable {
                SheetLink {
                    TextFavoritesView()
                } label: {
                    Label("Favorites", systemImage: "star")
                        .labelStyle(.titleAndIcon)
                }
                .buttonStyle(.borderless)
            }

            if isHistoryAvailable {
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
        .environment(\._historyManager, HistoryManager())
        .environment(\._favoriteManager, FavoriteManager(
            userDefaults: .standard,
            favoritesKey: "FavoriteQRPreviewContents"
        ))
}
