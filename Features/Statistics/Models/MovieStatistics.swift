import Foundation

/// The computed aggregate of a user's saved movies. A plain value type — the
/// output of `StatisticsCalculator`, consumed by the dashboard view.
struct MovieStatistics: Equatable {
    var watchedCount: Int
    var watchlistCount: Int
    var favoritesCount: Int
    var ratedCount: Int
    var averageRating: Double?          // nil when nothing is rated

    var ratingDistribution: [RatingBucket]
    var topGenres: [GenreCount]
    var watchedByDecade: [DecadeCount]

    /// True when there's no user data at all — drives the empty state.
    var isEmpty: Bool {
        watchedCount == 0 && watchlistCount == 0
            && favoritesCount == 0 && ratedCount == 0
    }

    static let empty = MovieStatistics(
        watchedCount: 0, watchlistCount: 0, favoritesCount: 0,
        ratedCount: 0, averageRating: nil,
        ratingDistribution: [], topGenres: [], watchedByDecade: []
    )
}

/// Count of ratings at a specific half-star value (for the rating histogram).
struct RatingBucket: Identifiable, Equatable {
    let rating: Double
    let count: Int
    var id: Double { rating }
    /// Compact axis label, e.g. "1", "1.5".
    var label: String { rating.formatted() }
}

/// Count of watched movies for a genre.
struct GenreCount: Identifiable, Equatable {
    let genre: String
    let count: Int
    var id: String { genre }
}

/// Count of watched movies for a release decade (e.g. 2000 → "2000s").
struct DecadeCount: Identifiable, Equatable {
    let decade: Int
    let count: Int
    var id: Int { decade }
    var label: String { "\(decade)s" }
}
