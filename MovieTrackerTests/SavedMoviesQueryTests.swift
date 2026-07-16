import Testing
import SwiftData
@testable import MovieTracker

/// Verifies the composed predicate against a real in-memory store — proving the
/// actual SQL-level filtering behaves, not just the Swift logic.
@MainActor
struct SavedMoviesQueryTests {

    private func makeContext() throws -> ModelContext {
        let container = try ModelContainer(
            for: SavedMovie.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        return container.mainContext
    }

    @Test("Watchlist predicate matches only watchlisted movies")
    func watchlistPredicate() throws {
        let ctx = try makeContext()
        let a = SavedMovie(from: Movie.samples[0]); a.isInWatchlist = true
        let b = SavedMovie(from: Movie.samples[1]); b.isFavorite = true
        [a, b].forEach(ctx.insert)

        let predicate = SavedMoviesQuery.predicate(list: .watchlist, minRating: nil)
        let results = try ctx.fetch(FetchDescriptor<SavedMovie>(predicate: predicate))

        #expect(results.count == 1)
        #expect(results.first?.movieID == Movie.samples[0].id)
    }

    @Test("A minimum-rating filter excludes lower and unrated movies")
    func minimumRatingFilter() throws {
        let ctx = try makeContext()
        let high = SavedMovie(from: Movie.samples[0]); high.isWatched = true; high.userRating = 5.0
        let mid  = SavedMovie(from: Movie.samples[1]); mid.isWatched  = true; mid.userRating  = 3.0
        let none = SavedMovie(from: Movie.samples[2]); none.isWatched = true; none.userRating = nil
        [high, mid, none].forEach(ctx.insert)

        let predicate = SavedMoviesQuery.predicate(list: .watched, minRating: 4.0)
        let results = try ctx.fetch(FetchDescriptor<SavedMovie>(predicate: predicate))

        #expect(results.count == 1)
        #expect(results.first?.userRating == 5.0)
    }

    @Test("No rating filter returns all movies in the list")
    func noFilterReturnsAll() throws {
        let ctx = try makeContext()
        let a = SavedMovie(from: Movie.samples[0]); a.isWatched = true; a.userRating = 2.0
        let b = SavedMovie(from: Movie.samples[1]); b.isWatched = true
        [a, b].forEach(ctx.insert)

        let predicate = SavedMoviesQuery.predicate(list: .watched, minRating: nil)
        let results = try ctx.fetch(FetchDescriptor<SavedMovie>(predicate: predicate))

        #expect(results.count == 2)
    }
}
