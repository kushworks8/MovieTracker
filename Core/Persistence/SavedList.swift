import Foundation
import SwiftData

/// Describes one saved-movie list. Encapsulates the things that differ between
/// Watchlist / Favorites / Watched: filter, sort, empty-state copy, remove
/// behavior, and the empty-state CTA. Lets a single view render any of them.
enum SavedList {
    case watchlist
    case favorites
    case watched

    var title: String {
        switch self {
        case .watchlist: "Watchlist"
        case .favorites: "Favorites"
        case .watched:   "Watched"
        }
    }

    var systemImage: String {
        switch self {
        case .watchlist: "bookmark"
        case .favorites: "heart"
        case .watched:   "checkmark.circle"
        }
    }

    var emptyTitle: String {
        switch self {
        case .watchlist: "Your Watchlist is Empty"
        case .favorites: "No Favorites Yet"
        case .watched:   "Nothing Watched Yet"
        }
    }

    var emptyMessage: String {
        switch self {
        case .watchlist: "Movies you save will appear here."
        case .favorites: "Tap the heart on a movie to add it here."
        case .watched:   "Mark movies as watched to build your history."
        }
    }

    /// The SwiftData filter selecting rows for this list.
    var predicate: Predicate<SavedMovie> {
        switch self {
        case .watchlist: #Predicate { $0.isInWatchlist }
        case .favorites: #Predicate { $0.isFavorite }
        case .watched:   #Predicate { $0.isWatched }
        }
    }

    /// Sort order: watched by watch date, others by when they were saved.
    var sort: [SortDescriptor<SavedMovie>] {
        switch self {
        case .watched: [SortDescriptor(\.dateWatched, order: .reverse)]
        default:       [SortDescriptor(\.dateAdded, order: .reverse)]
        }
    }

    /// Removes a movie from *this* list (clears only the relevant flag).
    func remove(_ movie: Movie, using repository: SavedMovieRepository) {
        switch self {
        case .watchlist: repository.setWatchlist(movie, to: false)
        case .favorites: repository.setFavorite(movie, to: false)
        case .watched:   repository.setWatched(movie, to: false)
        }
    }

    // MARK: - Empty-state call to action

    var emptyCTATitle: String { "Browse Popular" }
    var emptyCTATab: AppTab { .home }
}
