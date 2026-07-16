import Testing
import SwiftData
@testable import MovieTracker

/// Tests the repository against a real (in-memory) SwiftData store — verifying
/// actual persistence behavior, not a mock.
@MainActor
struct SavedMovieRepositoryTests {

    private func makeRepository() throws -> SavedMovieRepository {
        let container = try ModelContainer(
            for: SavedMovie.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        return SavedMovieRepository(context: container.mainContext)
    }

    @Test("Toggling watchlist adds then removes")
    func watchlistToggle() throws {
        let repo = try makeRepository()
        #expect(repo.toggleWatchlist(.sample) == true)
        #expect(repo.isInWatchlist(movieID: Movie.sample.id))
        #expect(repo.toggleWatchlist(.sample) == false)
        #expect(repo.isInWatchlist(movieID: Movie.sample.id) == false)
    }

    @Test("Favorite and watched are independent flags on one row")
    func independentFlags() throws {
        let repo = try makeRepository()
        repo.setFavorite(.sample, to: true)
        repo.setWatched(.sample, to: true)
        #expect(repo.isFavorite(movieID: Movie.sample.id))
        #expect(repo.isWatched(movieID: Movie.sample.id))
        #expect(repo.isInWatchlist(movieID: Movie.sample.id) == false)
    }

    @Test("Marking watched records a watch date")
    func watchedSetsDate() throws {
        let repo = try makeRepository()
        repo.setWatched(.sample, to: true)
        let row = repo.movies(
            matching: #Predicate { $0.isWatched },
            sortBy: []
        ).first
        #expect(row?.dateWatched != nil)
    }

    @Test("Row survives while any list references it, deletes when orphaned")
    func orphanCleanup() throws {
        let repo = try makeRepository()
        repo.setWatchlist(.sample, to: true)
        repo.setFavorite(.sample, to: true)

        // Remove from watchlist → still favorited → row must persist.
        repo.setWatchlist(.sample, to: false)
        #expect(repo.isFavorite(movieID: Movie.sample.id))

        // Remove the last flag → row should be deleted entirely.
        repo.setFavorite(.sample, to: false)
        let all = repo.movies(matching: #Predicate { _ in true }, sortBy: [])
        #expect(all.isEmpty)
    }

    @Test("Rating a movie persists it even without being in any list")
    func ratingCreatesRow() throws {
        let repo = try makeRepository()
        repo.setRating(.sample, to: 4.5)
        #expect(repo.rating(movieID: Movie.sample.id) == 4.5)
    }

    @Test("Clearing the rating on an otherwise-empty movie deletes the row")
    func clearingRatingOrphansRow() throws {
        let repo = try makeRepository()
        repo.setRating(.sample, to: 3.0)
        repo.setRating(.sample, to: nil)
        let all = repo.movies(matching: #Predicate { _ in true }, sortBy: [])
        #expect(all.isEmpty)
    }

    @Test("A rated movie in a list keeps its rating when removed from the list")
    func ratingSurvivesListRemoval() throws {
        let repo = try makeRepository()
        repo.setWatched(.sample, to: true)
        repo.setRating(.sample, to: 5.0)
        repo.setWatched(.sample, to: false)     // still has a rating → row stays
        #expect(repo.rating(movieID: Movie.sample.id) == 5.0)
    }

    @Test("Empty review text is normalized to no review")
    func emptyReviewIsNil() throws {
        let repo = try makeRepository()
        repo.setWatched(.sample, to: true)      // keep the row alive
        repo.setReview(.sample, to: "")
        #expect(repo.review(movieID: Movie.sample.id) == nil)
    }
}
