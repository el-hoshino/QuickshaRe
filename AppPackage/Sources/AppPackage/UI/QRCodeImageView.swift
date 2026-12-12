//
//  ContentView.swift
//  QuickshaRe
//
//  Created by 史翔新 on 2019/12/17.
//  Copyright © 2019 Crazism. All rights reserved.
//

import SwiftUI

struct QRCodeImageView: View {
    
    @Environment(\.qrCodeGenerator) var generator: QRCodeGeneratorObject?
    @Environment(\.addHistory) var addHistory: AddHistoryAction?
    @Environment(\.favorites) private var favorites
    @Environment(\.addFavorite) private var addFavorite
    @Environment(\.deleteFavorite) private var deleteFavorite
    
    var content: String
    var shouldAddContentToHistory: Bool = true

    var body: some View {
        VStack {
            qrCodeImage
            Text(content)
            Spacer()
        }
        .toolbar {
            if let favorites, let addFavorite, let deleteFavorite {
                let isFavorite = favorites.contains(content)
                let title: LocalizedStringKey = isFavorite ? "Remove from Favorites" : "Add to Favorites"

                ToolbarItem(placement: .primaryAction) {
                    Button {
                        if isFavorite {
                            deleteFavorite(of: content)
                        } else {
                            addFavorite(content)
                        }
                    } label: {
                        Label(title, systemImage: isFavorite ? "star.fill" : "star")
                            .labelStyle(.iconOnly)
                    }
                }
            }
        }
        .onChange(of: content, initial: true) { _, newValue in
            if shouldAddContentToHistory {
                addHistory?(newValue)
            }
        }
    }
    
    @ViewBuilder
    private var qrCodeImage: some View {
        if let generator {
            Image(uiImage: generator.qrPicture(for: content).uiImage)
                .interpolation(.none)
                .resizable()
                .scaledToFit()

        } else {
            Text("Failed to initialize QRCode Generator")
        }
    }
}

#if DEBUG
@MainActor
private let qrCodeGenerator = QRPictureGenerator()
#Preview {
    NavigationStack {
        QRCodeImageView(
            content: "https://github.com/el-hoshino/QuickshaRe"
        )
    }
    .environment(\.qrCodeGenerator, qrCodeGenerator)
}
#endif
