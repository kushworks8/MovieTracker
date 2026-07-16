import Foundation

/// The rich movie representation returned by `/movie/{id}`.
///
/// Kept separate from `Movie` (the list DTO) because the detail endpoint
/// returns a materially different, larger payload. Relies on the decoder's
/// `.convertFromSnakeCase` strategy, so no explicit `CodingKeys` are needed.
struct MovieDetail: Decodable, Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let overview: String
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let voteAverage: Double
    let voteCount: Int
    let runtime: Int?            // minutes; can be null/0 for unreleased
    let tagline: String?
    let status: String?          // "Released", "Post Production", ...
    let genres: [Genre]
    let homepage: String?

    // MARK: - Display helpers

    func backdropURL(size: APIConfiguration.ImageSize = .backdrop) -> URL? {
        APIConfiguration.imageURL(path: backdropPath, size: size)
    }

    func posterURL(size: APIConfiguration.ImageSize = .poster) -> URL? {
        APIConfiguration.imageURL(path: posterPath, size: size)
    }

    var releaseYear: String {
        guard let releaseDate, releaseDate.count >= 4 else { return "" }
        return String(releaseDate.prefix(4))
    }

    /// Human-friendly runtime, e.g. "2h 16m". Nil when unknown.
    var formattedRuntime: String? {
        guard let runtime, runtime > 0 else { return nil }
        let hours = runtime / 60
        let minutes = runtime % 60
        switch (hours, minutes) {
        case let (h, m) where h > 0 && m > 0: return "\(h)h \(m)m"
        case let (h, _) where h > 0:          return "\(h)h"
        default:                               return "\(minutes)m"
        }
    }
}
