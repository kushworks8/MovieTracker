#if DEBUG
import SwiftData

/// In-memory SwiftData containers seeded with sample data, for Previews.
@MainActor
enum PreviewData {
    /// A container pre-populated with movies across all lists (with a couple of
    /// ratings and a review), for previewing lists, Profile, and Statistics.
    static let savedContainer: ModelContainer = {
        let container = try! ModelContainer(
            for: SavedMovie.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext
        let samples = Movie.samples

        // sample 0: watchlisted + favorited
        let a = SavedMovie(from: samples[0]); a.isInWatchlist = true; a.isFavorite = true
        // sample 1: watched, rated
        let b = SavedMovie(from: samples[1]); b.isWatched = true; b.dateWatched = .now
        b.userRating = 4.5
        // sample 2: favorited + watched + rated + reviewed
        let c = SavedMovie(from: samples[2]); c.isFavorite = true; c.isWatched = true
        c.dateWatched = .now; c.userRating = 5.0
        c.userReview = "One of the best sci-fi films ever made."

        [a, b, c].forEach(context.insert)
        return container
    }()
}
#endif
