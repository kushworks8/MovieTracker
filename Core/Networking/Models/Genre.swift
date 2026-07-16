import Foundation

/// A movie genre as returned inside movie detail responses.
/// (List endpoints return only `genre_ids`; detail returns full `genres`.)
struct Genre: Decodable, Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
}
