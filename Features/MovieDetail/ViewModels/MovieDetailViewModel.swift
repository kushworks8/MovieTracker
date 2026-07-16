import Foundation
import Observation
import SwiftData

/// Fetches the rich `MovieDetail` for a movie and manages its saved status
/// (watchlist / favorite / watched / rating / review).
///
/// The screen renders base info from the passed-in `Movie` immediately; this
/// ViewModel governs the enrichment fetch and the persistence toggles.
@MainActor
@Observable
final class MovieDetailViewModel {

    enum State {
        case loading
        case loaded(MovieDetail)
        case failed(APIError)
    }

    private(set) var state: State = .loading

    // Saved status, loaded from storage and updated on toggle.
    private(set) var isInWatchlist = false
    private(set) var isFavorite = false
    private(set) var isWatched = false
    private(set) var userRating: Double?
    private(set) var userReview: String = ""

    private let movieID: Int
    private let service: MovieService

    init(movieID: Int, service: MovieService = LiveMovieService()) {
        self.movieID = movieID
        self.service = service
    }

    // MARK: - Network

    func load() async {
        state = .loading
        do {
            let detail = try await service.movieDetails(id: movieID)
            state = .loaded(detail)
        } catch {
            state = .failed(.from(error))
        }
    }

    // MARK: - Saved status
    //
    // The `ModelContext` is passed in from the view's environment, since the
    // ViewModel is constructed before the environment is available.

    func refreshSavedStatus(using context: ModelContext) {
        let repository = SavedMovieRepository(context: context)
        isInWatchlist = repository.isInWatchlist(movieID: movieID)
        isFavorite    = repository.isFavorite(movieID: movieID)
        isWatched     = repository.isWatched(movieID: movieID)
        userRating    = repository.rating(movieID: movieID)
        userReview    = repository.review(movieID: movieID) ?? ""
    }

    func toggleWatchlist(_ movie: Movie, using context: ModelContext) {
        isInWatchlist = SavedMovieRepository(context: context).toggleWatchlist(movie)
    }

    func toggleFavorite(_ movie: Movie, using context: ModelContext) {
        isFavorite = SavedMovieRepository(context: context).toggleFavorite(movie)
    }

    func toggleWatched(_ movie: Movie, using context: ModelContext) {
        isWatched = SavedMovieRepository(context: context).toggleWatched(movie)
    }

    // MARK: - Rating & review

    /// Live, non-persisted update while the user drags across the stars.
    func setRatingDisplay(_ value: Double) {
        userRating = value
    }

    /// Persists the committed rating (called on gesture end).
    func commitRating(_ value: Double, for movie: Movie, using context: ModelContext) {
        userRating = value
        SavedMovieRepository(context: context).setRating(movie, to: value)
    }

    func clearRating(_ movie: Movie, using context: ModelContext) {
        userRating = nil
        SavedMovieRepository(context: context).setRating(movie, to: nil)
    }

    func saveReview(_ text: String, for movie: Movie, using context: ModelContext) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        userReview = trimmed
        SavedMovieRepository(context: context).setReview(movie, to: trimmed)
    }
}
