import Foundation

/// Factory of concrete TMDB endpoints.
///
/// Centralizing endpoint construction means paths and query params live in one
/// place. Adding a new call is a single static function — the generic
/// `APIClient` needs no changes.
enum TMDBEndpoint {

    /// Search movies by free-text query.
    /// https://developer.themoviedb.org/reference/search-movie
    static func searchMovies(query: String, page: Int = 1) -> Endpoint {
        Endpoint(
            path: "/search/movie",
            queryItems: [
                URLQueryItem(name: "query", value: query),
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "include_adult", value: "false"),
            ]
        )
    }

    /// Currently popular movies (used by Home).
    static func popularMovies(page: Int = 1) -> Endpoint {
        Endpoint(
            path: "/movie/popular",
            queryItems: [URLQueryItem(name: "page", value: String(page))]
        )
    }

    /// Full details for a single movie.
    static func movieDetails(id: Int) -> Endpoint {
        Endpoint(path: "/movie/\(id)")
    }
}
