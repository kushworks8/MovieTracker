import Foundation

/// High-level movie operations, expressed in domain terms.
///
/// Sits between ViewModels and the generic `APIClient`. Hides endpoint
/// construction and TMDB's pagination wrapper. ViewModels depend on this
/// **protocol**, enabling mock injection in tests.
protocol MovieService: Sendable {
    func searchMovies(query: String, page: Int) async throws -> [Movie]
    func popularMovies(page: Int) async throws -> [Movie]
    func movieDetails(id: Int) async throws -> MovieDetail
}

/// Default-argument helpers so callers can omit `page`.
extension MovieService {
    func searchMovies(query: String) async throws -> [Movie] {
        try await searchMovies(query: query, page: 1)
    }
    func popularMovies() async throws -> [Movie] {
        try await popularMovies(page: 1)
    }
}

/// Production implementation, backed by the injected `APIClient`.
struct LiveMovieService: MovieService {
    private let client: APIClient

    init(client: APIClient = LiveAPIClient()) {
        self.client = client
    }

    func searchMovies(query: String, page: Int) async throws -> [Movie] {
        let response: TMDBPage<Movie> = try await client.send(
            TMDBEndpoint.searchMovies(query: query, page: page)
        )
        return response.results
    }

    func popularMovies(page: Int) async throws -> [Movie] {
        let response: TMDBPage<Movie> = try await client.send(
            TMDBEndpoint.popularMovies(page: page)
        )
        return response.results
    }

    func movieDetails(id: Int) async throws -> MovieDetail {
        // The detail endpoint returns a single object, not a paginated page.
        try await client.send(TMDBEndpoint.movieDetails(id: id))
    }
}
