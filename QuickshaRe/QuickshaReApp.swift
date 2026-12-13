//
//  QuickshaReApp.swift
//  QuickshaRe
//
//  Created by 史 翔新 on 2021/01/11.
//

import SwiftUI
import AppPackage

@main
struct QuickshaReApp: App {
    @State private var historyManager: HistoryManager = .init()
    @State private var favoriteManager: FavoriteManager = .init(
        userDefaults: .standard,
        favoritesKey: "FavoriteQRContents"
    )

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environment(\._historyManager, historyManager)
                .environment(\._favoriteManager, favoriteManager)
        }
    }
}
