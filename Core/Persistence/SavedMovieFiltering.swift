import Foundation
import SwiftData

/// Sort options for saved-movie lists. Each case owns its display label and
/// SwiftData sort descriptors, so the UI and the query stay in sync.
enum SavedMovieSort: String, CaseIterable, Identifiable {
    case dateAdded
    case dateWatched
    case title
    case yourRating
    case releaseDate
    case tmdbRating

    var id: String { rawValue }

    var label: String {
        switch self {
        case .dateAdded:   "Recently Added"
        case .dateWatched: "Recently Watched"
        case .title:       "Title (A–Z)"
        case .yourRating:  "Your Rating"
        case .releaseDate: "Release Date"
        case .tmdbRating:  "TMDB Rating"
        }
    }

    var descriptors: [SortDescriptor<SavedMovie>] {
        switch self {
        case .dateAdded:   [SortDescriptor(\.dateAdded, order: .reverse)]
        case .dateWatched: [SortDescriptor(\.dateWatched, order: .reverse)]
        case .title:       [SortDescriptor(\.title, order: .forward)]
        case .yourRating:  [SortDescriptor(\.userRating, order: .reverse)]
        // releaseDate is "yyyy-MM-dd" — lexical sort == chronological sort.
        case .releaseDate: [SortDescriptor(\.releaseDate, order: .reverse)]
        case .tmdbRating:  [SortDescriptor(\.voteAverage, order: .reverse)]
        }
    }

    /// The sort options that make sense for a given list.
    static func options(for list: SavedList) -> [SavedMovieSort] {
        switch list {
        case .watched:
            [.dateWatched, .dateAdded, .title, .yourRating, .releaseDate, .tmdbRating]
        default:
            [.dateAdded, .title, .yourRating, .releaseDate, .tmdbRating]
        }
    }

    /// The sensible default sort for a list.
    static func defaultSort(for list: SavedList) -> SavedMovieSort {
        list == .watched ? .dateWatched : .dateAdded
    }
}

/// A minimum-personal-rating filter.
enum RatingFilter: String, CaseIterable, Identifiable {
    case all
    case threePlus
    case fourPlus
    case fourHalfPlus

    var id: String { rawValue }

    var label: String {
        switch self {
        case .all:          "All Ratings"
        case .threePlus:    "★ 3+"
        case .fourPlus:     "★ 4+"
        case .fourHalfPlus: "★ 4.5+"
        }
    }

    var minRating: Double? {
        switch self {
        case .all:          nil
        case .threePlus:    3.0
        case .fourPlus:     4.0
        case .fourHalfPlus: 4.5
        }
    }
}

/// Builds the composed `#Predicate` for a saved list + optional rating filter.
enum SavedMoviesQuery {
    static func predicate(list: SavedList, minRating: Double?) -> Predicate<SavedMovie> {
        // Capture the list identity as booleans the macro can use directly.
        let wantWatchlist = (list == .watchlist)
        let wantFavorites = (list == .favorites)
        let wantWatched   = (list == .watched)
        let requireRating = (minRating != nil)
        let minR = minRating ?? 0

        return #Predicate<SavedMovie> { movie in
            ((wantWatchlist && movie.isInWatchlist)
             || (wantFavorites && movie.isFavorite)
             || (wantWatched && movie.isWatched))
            && (!requireRating || (movie.userRating ?? -1.0) >= minR)
        }
    }
}
