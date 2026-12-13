//
//  TextHistoryView.swift
//
//  Created by 史 翔新 on 2023/04/16.
//

import SwiftUI

/// Lists saved text and opens a selected code without adding a new history entry.
public struct TextHistoryView: View {
    private enum SavedCollection: Hashable {
        case history
        case favorites
    }

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.qrCodeGenerator) private var generator
    @Environment(\.histories) private var histories
    @Environment(\.favorites) private var favorites
    @Environment(\.deleteHistory) private var deleteHistory
    @Environment(\.deleteFavorite) private var deleteFavorite
    @State private var collection: SavedCollection = .history
    @State private var selection: String?
    @State private var columnVisibility: NavigationSplitViewVisibility = .all

    private var isSavedTab: Bool
    private var activeCollection: SavedCollection {
        isSavedTab && (histories == nil || collection == .favorites) ? .favorites : .history
    }
    private var entries: [String] {
        (activeCollection == .history ? histories : favorites) ?? []
    }

    /// Creates a history list without the Favorites picker.
    public init() {
        isSavedTab = false
    }

    init(isSavedTab: Bool) {
        self.isSavedTab = isSavedTab
    }

    public var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            VStack(spacing: 12) {
                if isSavedTab, histories != nil, favorites != nil {
                    Picker("Saved collection", selection: $collection) {
                        Text("History").tag(SavedCollection.history)
                        Text("Favorites").tag(SavedCollection.favorites)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 24)
                    .onChange(of: collection) {
                        selection = nil
                    }
                }

                List(selection: $selection) {
                    ForEach(entries, id: \.self) { entry in
                        NavigationLink(value: entry) {
                            row(for: QRPayload(entry))
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                delete(entry)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
                .overlay {
                    if entries.isEmpty {
                        emptyState
                    }
                }
            }
            .background(Color.qrCanvas)
            .navigationTitle(isSavedTab ? "Saved" : "History")
        } detail: {
            if let selection {
                QRCodeImageView(
                    content: selection,
                    picture: generator?.qrPicture(for: selection),
                    isInline: horizontalSizeClass == .regular
                )
                .navigationTitle("QR code")
                .navigationBarTitleDisplayMode(.inline)
            } else {
                ContentUnavailableView("Select a QR code", systemImage: "qrcode")
            }
        }
        .navigationSplitViewStyle(.balanced)
    }

    private func row(for payload: QRPayload) -> some View {
        HStack(spacing: 12) {
            QRPayloadIcon(kind: payload.kind)
            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: payload.rowTitle)
                    .font(.headline)
                    .lineLimit(1)
                if payload.rowSubtitle != payload.rowTitle {
                    Text(verbatim: payload.rowSubtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityIdentifier(payload.text)
    }

    @ViewBuilder private var emptyState: some View {
        if activeCollection == .favorites {
            ContentUnavailableView {
                Label("No favorites yet", systemImage: "star")
            } description: {
                Text("Tap the star on a QR code to keep it here.")
            } actions: {
                if histories != nil {
                    Button("View History") { collection = .history }
                }
            }
        } else if histories == nil {
            ProgressView()
        } else {
            ContentUnavailableView(
                "No history yet",
                systemImage: "archivebox",
                description: Text("Generated QR codes appear here.")
            )
        }
    }

    private func delete(_ entry: String) {
        if activeCollection == .history {
            deleteHistory?(of: entry)
        } else {
            deleteFavorite?(of: entry)
        }
        if selection == entry {
            selection = nil
        }
    }
}

#Preview {
    TextHistoryView(isSavedTab: true)
        .environment(\._historyManager, HistoryManager())
        .environment(\._favoriteManager, FavoriteManager(
            userDefaults: .standard,
            favoritesKey: "FavoriteQRPreviewContents"
        ))
        .environment(\.qrCodeGenerator, QRPictureGenerator())
}
