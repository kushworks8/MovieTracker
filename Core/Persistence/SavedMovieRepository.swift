import Foundation
import SwiftData

/// All mutations and point lookups for saved movies (watchlist, favorites,
/// watched, ratings, reviews). Reactive list *reads* use `@Query` in views;
/// this owns the business logic — find-or-create, apply change, orphan cleanup
/// — in one place, so it's testable and shared across screens.
///
/// `@MainActor` because it operates on the main `ModelContext` and touches
/// non-`Sendable` `@Model` objects.
@MainActor
struct SavedMovieRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - Lookups

    private func existingRow(movieID: Int) -> SavedMovie? {
        let id = movieID   // capture locally for the #Predicate
        var descriptor = FetchDescriptor<SavedMovie>(
            predicate: #Predicate { $0.movieID == id }
        )
        descriptor.fetchLimit = 1
        return try? context.fetch(descriptor).first
    }

    func isInWatchlist(movieID: Int) -> Bool { existingRow(movieID: movieID)?.isInWatchlist ?? false }
    func isFavorite(movieID: Int) -> Bool   { existingRow(movieID: movieID)?.isFavorite ?? false }
    func isWatched(movieID: Int) -> Bool    { existingRow(movieID: movieID)?.isWatched ?? false }
    func rating(movieID: Int) -> Double?    { existingRow(movieID: movieID)?.userRating }
    func review(movieID: Int) -> String?    { existingRow(movieID: movieID)?.userReview }

    func movies(matching predicate: Predicate<SavedMovie>,
                sortBy sort: [SortDescriptor<SavedMovie>]) -> [SavedMovie] {
        let descriptor = FetchDescriptor<SavedMovie>(predicate: predicate, sortBy: sort)
        return (try? context.fetch(descriptor)) ?? []
    }

    // MARK: - Core mutation

    /// Finds or creates the row for `movie`, applies `change`, then deletes the
    /// row if it's no longer part of any list. The single choke-point for all
    /// writes — dedup and cleanup happen here, uniformly.
    private func mutate(_ movie: Movie, _ change: (SavedMovie) -> Void) {
        let row: SavedMovie
        if let existing = existingRow(movieID: movie.id) {
            row = existing
        } else {
            row = SavedMovie(from: movie)
            context.insert(row)
        }
        change(row)
        if !row.isSaved { context.delete(row) }
        save()
    }

    // MARK: - Setters

    func setWatchlist(_ movie: Movie, to value: Bool) {
        mutate(movie) { $0.isInWatchlist = value }
    }

    func setFavorite(_ movie: Movie, to value: Bool) {
        mutate(movie) { $0.isFavorite = value }
    }

    func setWatched(_ movie: Movie, to value: Bool) {
        mutate(movie) {
            $0.isWatched = value
            $0.dateWatched = value ? .now : nil
        }
    }

    func setRating(_ movie: Movie, to value: Double?) {
        mutate(movie) { $0.userRating = value }
    }

    func setReview(_ movie: Movie, to value: String?) {
        // Normalize empty text to nil so `hasReview` and cleanup behave.
        let normalized = (value?.isEmpty == true) ? nil : value
        mutate(movie) { $0.userReview = normalized }
    }

    // MARK: - Toggles (return the new state)

    @discardableResult
    func toggleWatchlist(_ movie: Movie) -> Bool {
        let newValue = !isInWatchlist(movieID: movie.id)
        setWatchlist(movie, to: newValue)
        return newValue
    }

    @discardableResult
    func toggleFavorite(_ movie: Movie) -> Bool {
        let newValue = !isFavorite(movieID: movie.id)
        setFavorite(movie, to: newValue)
        return newValue
    }

    @discardableResult
    func toggleWatched(_ movie: Movie) -> Bool {
        let newValue = !isWatched(movieID: movie.id)
        setWatched(movie, to: newValue)
        return newValue
    }

    // MARK: - Save

    /// SwiftData autosaves periodically, but saving here makes writes
    /// deterministic (important for tests and instant UI updates).
    private func save() {
        do {
            try context.save()
        } catch {
            assertionFailure("Failed to save change: \(error)")
        }
    }
}
