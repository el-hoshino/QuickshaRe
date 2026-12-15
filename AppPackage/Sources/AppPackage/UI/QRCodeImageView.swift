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
    var isInline: Bool = false
    var showsPayload: Bool = true

    @Environment(\.dynamicTypeSize) var dynamicTypeSize: DynamicTypeSize
    @State private var availableSize: CGSize = .init(width: 0, height: CGFloat.infinity)

    private var isShort: Bool {
        availableSize.height < 390
    }

    private var sideBySide: Bool {
        // Reserve space for the source text beside the QR card, including its icon and margins.
        !isInline && isShort && availableSize.width >= 520
    }

    private var showsHeading: Bool {
        !isShort || (sideBySide && !dynamicTypeSize.isAccessibilitySize && availableSize.height >= 220)
    }

    private var cardWidth: CGFloat {
        if isShort {
            let verticalPadding: CGFloat = 32
            let headingAndSpacing: CGFloat = showsHeading ? 40 : 0
            let availableHeight = availableSize.height - verticalPadding - headingAndSpacing
            return availableHeight.clamped(into: 112...264)
        } else if !showsPayload || (!isInline && availableSize.height < 600) {
            return 264
        } else {
            return 302
        }
    }

    var body: some View {
        let compact = isInline || availableSize.height < 600
        let spacing: CGFloat = compact ? 20 : 32
        let layout = sideBySide
            ? AnyLayout(HStackLayout(alignment: .top, spacing: spacing))
            : AnyLayout(VStackLayout(spacing: spacing))

        ScrollView {
            VStack(spacing: sideBySide ? 12 : spacing) {
                if picture != nil && showsHeading {
                    ScanHeading(isInline: isInline, isShort: sideBySide)
                }

                layout {
                    if let picture {
                        QRScanCard(picture: picture, maximumWidth: cardWidth, quietZone: isShort ? 22 : 32)
                            .layoutPriority(1)
                    } else {
                        QRCodeUnavailableView()
                    }
                    if showsPayload {
                        QRPayloadCard(payload: QRPayload(content))
                    }
                }
            }
            .frame(maxWidth: sideBySide ? 620 : 420)
            .padding(.horizontal, 24)
            .padding(.vertical, compact ? 16 : 24)
            .frame(maxWidth: .infinity)
        }
        .background(Color.qrCanvas)
        .onGeometryChange(for: CGSize.self) { geometry in
            geometry.size
        } action: { size in
            availableSize = size
        }
        .toolbar {
            if picture != nil {
                ToolbarItem(placement: .primaryAction) {
                    QRFavoriteButton(content: content)
                }
            }
        }
    }
}

private struct ScanHeading: View {
    @Environment(\.dynamicTypeSize) var dynamicTypeSize: DynamicTypeSize
    var isInline: Bool
    var isShort: Bool

    private var instructions: LocalizedStringKey {
        isInline ? "Use another device’s camera." : "Point another device’s camera at the code."
    }

    var body: some View {
        let compact = isShort || dynamicTypeSize.isAccessibilitySize
        VStack(spacing: 6) {
            Text("Ready to scan", bundle: .module)
                .font(compact ? .title3.bold() : .title.bold())
            if !compact {
                Text(instructions, bundle: .module)
                    .foregroundStyle(.secondary)
            }
        }
        .multilineTextAlignment(.center)
        .accessibilityAddTraits(.isHeader)
    }
}

struct QRFavoriteButton: View {
    @Environment(\.favorites) var favorites: [Favorite]?
    @Environment(\.addFavorite) var addFavorite: AddFavoriteAction
    @Environment(\.deleteFavorite) var deleteFavorite: DeleteFavoriteAction

    var content: String

    var body: some View {
        if let favorites {
            let isFavorite = favorites.contains(content)
            let title: LocalizedStringResource = isFavorite
                ? .init("Remove from Favorites", bundle: .module)
                : .init("Add to Favorites", bundle: .module)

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
