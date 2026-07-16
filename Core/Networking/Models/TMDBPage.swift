import Foundation

/// Generic wrapper for TMDB's paginated list responses:
/// `{ "page": 1, "results": [...], "total_pages": 10, "total_results": 200 }`.
///
/// Generic over `Results`, so one type serves movies, people, TV, etc.
struct TMDBPage<Results: Decodable & Sendable>: Decodable, Sendable {
    let page: Int
    let results: [Results]
    let totalPages: Int
    let totalResults: Int
}
