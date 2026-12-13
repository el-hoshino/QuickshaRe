import SwiftUI

/// Lets the user switch between the available collections of saved codes.
struct SavedView: View {
    private enum SavedCollection: Hashable {
        case history
        case favorites
    }

    @Environment(\.isHistoryAvailable) var isHistoryAvailable: Bool
    @Environment(\.isFavoritesAvailable) var isFavoritesAvailable: Bool
    @State private var collection: SavedCollection = .history

    private var activeCollection: SavedCollection {
        if !isHistoryAvailable {
            return .favorites
        } else if !isFavoritesAvailable {
            return .history
        } else {
            return collection
        }
    }

    var body: some View {
        QRCodeBrowser { selection in
            VStack(spacing: 12) {
                if isHistoryAvailable && isFavoritesAvailable {
                    Picker("Saved collection", selection: $collection) {
                        Text("History").tag(SavedCollection.history)
                        Text("Favorites").tag(SavedCollection.favorites)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 24)
                }

                switch activeCollection {
                case .history:
                    HistoryList(selection: selection)
                case .favorites:
                    FavoritesList(
                        selection: selection,
                        onShowHistory: isHistoryAvailable ? { collection = .history } : nil
                    )
                }
            }
            .navigationTitle("Saved")
            .onChange(of: activeCollection) {
                selection.wrappedValue = nil
            }
        }
    }
}

private struct FavoritesList: View {
    @Environment(\.favorites) var favorites: [Favorite]?
    @Environment(\.deleteFavorite) var deleteFavorite: DeleteFavoriteAction?
    @Binding var selection: String?

    /// The empty state offers “View History” only when the host provides history.
    var onShowHistory: (() -> Void)?

    var body: some View {
        QRCodeList(entries: favorites ?? [], selection: $selection) { entry in
            deleteFavorite?(of: entry)
        }
        .overlay {
            if favorites?.isEmpty == true {
                ContentUnavailableView {
                    Label("No favorites yet", systemImage: "star")
                } description: {
                    Text("Tap the star on a QR code to keep it here.")
                } actions: {
                    if let onShowHistory {
                        Button("View History", action: onShowHistory)
                    }
                }
            }
        }
    }
}

#Preview {
    SavedView()
        .environment(\._historyManager, HistoryManager())
        .environment(\._favoriteManager, FavoriteManager(
            userDefaults: .standard,
            favoritesKey: "FavoriteQRPreviewContents"
        ))
        .environment(\.qrCodeGenerator, QRPictureGenerator())
}
