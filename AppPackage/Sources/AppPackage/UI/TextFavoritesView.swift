import SwiftUI

struct TextFavoritesView: View {
    @Environment(\.favorites) private var favorites
    @Environment(\.deleteFavorite) private var deleteFavorite

    var body: some View {
        NavigationSplitView {
            List(favorites ?? [], id: \.self) { favorite in
                NavigationLink(favorite) {
                    QRCodeImageView(content: favorite, shouldAddContentToHistory: false)
                }
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) {
                        deleteFavorite?(of: favorite)
                    } label: {
                        Label("Remove from Favorites", systemImage: "trash")
                    }
                }
            }
            .overlay {
                if favorites?.isEmpty != false {
                    ContentUnavailableView("No Favorite QR Codes", systemImage: "star")
                }
            }
            .navigationTitle("Favorites")
        } detail: {
            Text("Select a favorite.")
        }
    }
}
