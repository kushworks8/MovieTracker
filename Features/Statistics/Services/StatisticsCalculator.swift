import Foundation

/// Pure aggregation of saved movies into `MovieStatistics`.
///
/// No SwiftData, no SwiftUI — just data in, data out. This is the "functional
/// core": all the tricky logic lives here where it's trivial to unit test.
enum StatisticsCalculator {

    static func calculate(from movies: [SavedMovie]) -> MovieStatistics {
        let watched = movies.filter(\.isWatched)
        let ratings = movies.compactMap(\.userRating)

        let average = ratings.isEmpty
            ? nil
            : ratings.reduce(0, +) / Double(ratings.count)

        return MovieStatistics(
            watchedCount: watched.count,
            watchlistCount: movies.filter(\.isInWatchlist).count,
            favoritesCount: movies.filter(\.isFavorite).count,
            ratedCount: ratings.count,
            averageRating: average,
            ratingDistribution: ratingDistribution(from: ratings),
            topGenres: topGenres(from: watched),
            watchedByDecade: watchedByDecade(from: watched)
        )
    }

    // MARK: - Components

    /// One bucket per half-star from 0.5 to 5.0. Half-step values are exact in
    /// binary floating point (multiples of 0.5), so `==` comparison is safe.
    private static func ratingDistribution(from ratings: [Double]) -> [RatingBucket] {
        stride(from: 0.5, through: 5.0, by: 0.5).map { value in
            RatingBucket(rating: value, count: ratings.filter { $0 == value }.count)
        }
    }

    /// Top 5 genres among watched movies, most frequent first.
    private static func topGenres(from watched: [SavedMovie]) -> [GenreCount] {
        var counts: [Int: Int] = [:]
        for movie in watched {
            for id in movie.genreIDs { counts[id, default: 0] += 1 }
        }
        return counts
            .map { GenreCount(genre: GenreCatalog.name(for: $0.key), count: $0.value) }
            .sorted { $0.count > $1.count }
            .prefix(5)
            .map { $0 }
    }

    /// Watched movies grouped by release decade, oldest first.
    private static func watchedByDecade(from watched: [SavedMovie]) -> [DecadeCount] {
        var counts: [Int: Int] = [:]
        for movie in watched {
            if let decade = decade(from: movie.releaseDate) {
                counts[decade, default: 0] += 1
            }
        }
        return counts
            .map { DecadeCount(decade: $0.key, count: $0.value) }
            .sorted { $0.decade < $1.decade }
    }

    private static func decade(from releaseDate: String?) -> Int? {
        guard let releaseDate, releaseDate.count >= 4,
              let year = Int(releaseDate.prefix(4)) else { return nil }
        return (year / 10) * 10
    }
}
