import SwiftUI

/// The Watchlist tab — a thin wrapper around the shared saved-list view.
struct WatchlistView: View {
    var body: some View {
        NavigationStack {
            SavedMoviesListView(list: .watchlist)
        }
    }
}

#if DEBUG
#Preview("With Items") {
    WatchlistView()
        .environment(AppRouter())
        .modelContainer(PreviewData.savedContainer)
}

#Preview("Empty") {
    WatchlistView()
        .environment(AppRouter())
        .modelContainer(for: SavedMovie.self, inMemory: true)
}
#endif
