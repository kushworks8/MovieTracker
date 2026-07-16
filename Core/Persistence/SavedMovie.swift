import Foundation
import SwiftData

/// A movie the user has saved locally (watchlist / favorites / watched /
/// rated / reviewed).
///
/// A SwiftData `@Model` — a persisted reference type, kept separate from the
/// `Movie` networking DTO. It stores a *snapshot* of movie metadata so saved
/// lists render fully offline.
///
/// Status is expressed as flags rather than separate entities, so one movie can
/// belong to multiple lists. New flags/fields were added over time via
/// automatic lightweight migrations (each has a default value).
@Model
final class SavedMovie {
    /// Prevents duplicate rows for the same TMDB movie (iOS 18+).
    #Unique<SavedMovie>([\.movieID])

    var movieID: Int
    var title: String
    var overview: String
    var posterPath: String?
    var backdropPath: String?
    var releaseDate: String?
    var voteAverage: Double
    var voteCount: Int

    /// TMDB genre IDs snapshotted at save time, for genre statistics.
    var genreIDs: [Int] = []

    // MARK: - User status flags

    var isInWatchlist: Bool
    var isFavorite: Bool = false
    var isWatched: Bool = false
    var dateWatched: Date? = nil

    /// The user's personal rating, 0.5–5 in half-star steps. Nil = unrated.
    var userRating: Double? = nil
    /// The user's free-text review. Nil/empty = no review.
    var userReview: String? = nil

    /// When the row was first saved — used to sort lists newest-first.
    var dateAdded: Date

    init(from movie: Movie, dateAdded: Date = .now) {
        self.movieID = movie.id
        self.title = movie.title
        self.overview = movie.overview
        self.posterPath = movie.posterPath
        self.backdropPath = movie.backdropPath
        self.releaseDate = movie.releaseDate
        self.voteAverage = movie.voteAverage
        self.voteCount = movie.voteCount
        self.genreIDs = movie.genreIDs ?? []
        self.isInWatchlist = false
        self.dateAdded = dateAdded
    }

    // MARK: - Derived state

    var hasRating: Bool { userRating != nil }
    var hasReview: Bool { !(userReview ?? "").isEmpty }

    /// True while the movie belongs to any list OR carries a rating/review.
    /// Drives orphan cleanup: a row with nothing set is deleted.
    var isSaved: Bool {
        isInWatchlist || isFavorite || isWatched || hasRating || hasReview
    }

    /// Reconstructs a `Movie` DTO from the stored snapshot, so saved rows can
    /// reuse `MovieRow` and the shared detail navigation.
    var asMovie: Movie {
        Movie(
            id: movieID,
            title: title,
            overview: overview,
            posterPath: posterPath,
            backdropPath: backdropPath,
            releaseDate: releaseDate,
            voteAverage: voteAverage,
            voteCount: voteCount,
            genreIDs: genreIDs
        )
    }
}
