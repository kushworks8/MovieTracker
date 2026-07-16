import Foundation

/// A movie as returned by TMDB list/detail endpoints.
///
/// This is a **network DTO** — a plain, immutable value type for decoding.
/// SwiftData-persisted entities are separate `@Model` classes; we map DTO →
/// entity, so the database schema isn't coupled to the API's JSON shape.
struct Movie: Decodable, Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let overview: String
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?     // "yyyy-MM-dd"
    let voteAverage: Double
    let voteCount: Int
    let genreIDs: [Int]?

    // This model uses explicit CodingKeys (so we keep the readable `genreIDs`),
    // which fully overrides the decoder's snake_case strategy for this type.
    private enum CodingKeys: String, CodingKey {
        case id, title, overview
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case releaseDate = "release_date"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case genreIDs = "genre_ids"
    }

    // MARK: - Convenience (computed, non-decoded)

    func posterURL(size: APIConfiguration.ImageSize = .poster) -> URL? {
        APIConfiguration.imageURL(path: posterPath, size: size)
    }

    func backdropURL(size: APIConfiguration.ImageSize = .backdrop) -> URL? {
        APIConfiguration.imageURL(path: backdropPath, size: size)
    }

    /// Just the year, e.g. "2024". Empty if unknown.
    var releaseYear: String {
        guard let releaseDate, releaseDate.count >= 4 else { return "" }
        return String(releaseDate.prefix(4))
    }
}
