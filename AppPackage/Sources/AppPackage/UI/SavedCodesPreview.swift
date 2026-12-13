#if DEBUG
import SwiftUI

/// Shares the preview stores without reading or mutating the app group.
struct SavedCodesPreview: PreviewModifier {
    struct Context {
        var history: HistoryManager
        var favorites: FavoriteManager
    }

    private enum PreviewError: Error {
        case unavailableDefaults
    }

    static func makeSharedContext() throws -> Context {
        guard let defaults = UserDefaults(suiteName: "net.crazism.QuickshaRe.preview") else {
            throw PreviewError.unavailableDefaults
        }
        return Context(
            history: HistoryManager(userDefaults: defaults),
            favorites: FavoriteManager(userDefaults: defaults, favoritesKey: "FavoriteQRPreviewContents")
        )
    }

    func body(content: Content, context: Context) -> some View {
        content
            .environment(\._historyManager, context.history)
            .environment(\._favoriteManager, context.favorites)
    }
}
#endif
