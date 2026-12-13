//
//  QRCodeImageView.swift
//  QuickshaRe
//
//  Created by 史翔新 on 2019/12/17.
//  Copyright © 2019 Crazism. All rights reserved.
//

import SwiftUI

/// Presents a generated code or its error alongside the original content.
struct QRCodeImageView: View {
    var content: String
    var picture: Picture?
    var isInline = false
    var showsPayload = true

    var body: some View {
        GeometryReader { geometry in
            result(isShort: !isInline && geometry.size.height < 600)
        }
        .toolbar {
            if picture != nil {
                ToolbarItem(placement: .primaryAction) {
                    QRFavoriteButton(content: content)
                }
            }
        }
    }

    private func result(isShort: Bool) -> some View {
        let spacing: CGFloat = isInline || isShort ? 20 : 32
        let cardWidth: CGFloat = isShort || !showsPayload ? 264 : 302

        return ScrollView {
            VStack(spacing: spacing) {
                if let picture {
                    VStack(spacing: 6) {
                        Text("Ready to scan")
                            .font(.title.bold())
                        if isInline {
                            Text("Use another device’s camera.")
                                .foregroundStyle(.secondary)
                        } else {
                            Text("Point another device’s camera at the code.")
                                .foregroundStyle(.secondary)
                        }
                    }
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)

                    QRScanCard(picture: picture, maximumWidth: cardWidth)
                } else {
                    QRCodeUnavailableView()
                }

                if showsPayload {
                    QRPayloadCard(payload: QRPayload(content))
                }
            }
            .frame(maxWidth: 420)
            .padding(.horizontal, 24)
            .padding(.vertical, isInline || isShort ? 16 : 24)
            .frame(maxWidth: .infinity)
        }
        .background(Color.qrCanvas)
    }
}

struct QRFavoriteButton: View {
    @Environment(\.favorites) private var favorites
    @Environment(\.addFavorite) private var addFavorite
    @Environment(\.deleteFavorite) private var deleteFavorite

    var content: String

    var body: some View {
        if let favorites, let addFavorite, let deleteFavorite {
            let isFavorite = favorites.contains(content)
            let title: LocalizedStringKey = isFavorite ? "Remove from Favorites" : "Add to Favorites"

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

#Preview {
    let content = "https://github.com/el-hoshino/QuickshaRe"
    NavigationStack {
        QRCodeImageView(content: content, picture: QRPictureGenerator().qrPicture(for: content))
    }
}
