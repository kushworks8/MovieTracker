#if DEBUG
import Foundation

/// A configurable `MovieService` for Previews and tests.
///
/// Each method's outcome is driven by a `Result` set at init, so a test can
/// force success, empty results, or a specific `APIError` deterministically.
/// An optional `delay` lets Previews demonstrate loading states.
///
/// A `struct` with only `Sendable` stored properties, so it satisfies
/// `MovieService`'s `Sendable` requirement automatically.
struct MockMovieService: MovieService {
    var searchResult: Result<[Movie], APIError> = .success(Movie.samples)
    var popularResult: Result<[Movie], APIError> = .success(Movie.samples)
    var detailResult: Result<MovieDetail, APIError> = .success(.sample)
    var delay: Duration? = nil

    func searchMovies(query: String, page: Int) async throws -> [Movie] {
        try await applyDelay()
        return try searchResult.get()
    }

    func popularMovies(page: Int) async throws -> [Movie] {
        try await applyDelay()
        return try popularResult.get()
    }

    func movieDetails(id: Int) async throws -> MovieDetail {
        try await applyDelay()
        return try detailResult.get()
    }

    private func applyDelay() async throws {
        if let delay { try await Task.sleep(for: delay) }
    }
}
#endif
