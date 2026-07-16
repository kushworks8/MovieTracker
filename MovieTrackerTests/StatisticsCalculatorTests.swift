import Testing
@testable import MovieTracker

/// Tests the pure aggregation logic — no SwiftData context needed, since
/// `SavedMovie` instances can be constructed standalone for reading.
@MainActor
struct StatisticsCalculatorTests {

    /// Builds an unsaved `SavedMovie` with the given flags/values.
    private func makeMovie(
        _ base: Movie,
        watched: Bool = false,
        favorite: Bool = false,
        watchlist: Bool = false,
        rating: Double? = nil,
        genreIDs: [Int] = []
    ) -> SavedMovie {
        let m = SavedMovie(from: base)
        m.isWatched = watched
        m.isFavorite = favorite
        m.isInWatchlist = watchlist
        m.userRating = rating
        m.genreIDs = genreIDs
        return m
    }

    @Test("Counts and average rating are computed correctly")
    func countsAndAverage() {
        let movies = [
            makeMovie(Movie.samples[0], watched: true, rating: 4.0, genreIDs: [28, 878]),
            makeMovie(Movie.samples[1], watched: true, rating: 5.0, genreIDs: [28, 18]),
            makeMovie(Movie.samples[2], watchlist: true),
        ]
        let stats = StatisticsCalculator.calculate(from: movies)
        #expect(stats.watchedCount == 2)
        #expect(stats.watchlistCount == 1)
        #expect(stats.ratedCount == 2)
        #expect(stats.averageRating == 4.5)
    }

    @Test("Top genres are ranked by frequency among watched movies")
    func topGenres() {
        let movies = [
            makeMovie(Movie.samples[0], watched: true, genreIDs: [28, 878]),
            makeMovie(Movie.samples[1], watched: true, genreIDs: [28, 18]),
        ]
        let stats = StatisticsCalculator.calculate(from: movies)
        #expect(stats.topGenres.first?.genre == "Action")   // ID 28 appears twice
        #expect(stats.topGenres.first?.count == 2)
    }

    @Test("Release years are bucketed into decades")
    func decadeBucketing() {
        // The Dark Knight (2008) → 2000s.
        let movies = [makeMovie(Movie.samples[0], watched: true)]
        let stats = StatisticsCalculator.calculate(from: movies)
        #expect(stats.watchedByDecade.first?.decade == 2000)
    }

    @Test("The rating histogram counts each half-star bucket")
    func ratingDistribution() {
        let movies = [
            makeMovie(Movie.samples[0], rating: 4.5),
            makeMovie(Movie.samples[1], rating: 4.5),
            makeMovie(Movie.samples[2], rating: 3.0),
        ]
        let stats = StatisticsCalculator.calculate(from: movies)
        let atFourFive = stats.ratingDistribution.first { $0.rating == 4.5 }
        #expect(atFourFive?.count == 2)
    }

    @Test("No data yields the empty statistics")
    func emptyInput() {
        #expect(StatisticsCalculator.calculate(from: []).isEmpty)
    }
}
