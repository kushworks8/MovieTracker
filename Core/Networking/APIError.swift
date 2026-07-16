import Foundation

/// All errors the networking layer can surface, as a single typed enum.
///
/// Typed errors let the UI switch over cases and show tailored messages.
/// `LocalizedError` gives us user-facing text for free.
enum APIError: LocalizedError, Equatable {
    case invalidURL
    case requestFailed(underlying: String)
    case invalidResponse
    case unauthorized                 // 401 — bad/missing token
    case notFound                     // 404
    case rateLimited                  // 429
    case serverError(statusCode: Int) // 5xx
    case decodingFailed(underlying: String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            "The request URL was invalid."
        case .requestFailed(let underlying):
            "Network request failed: \(underlying)"
        case .invalidResponse:
            "The server returned an unexpected response."
        case .unauthorized:
            "Authentication failed. Please check your API token."
        case .notFound:
            "The requested content could not be found."
        case .rateLimited:
            "Too many requests. Please try again shortly."
        case .serverError(let code):
            "The server encountered an error (\(code))."
        case .decodingFailed(let underlying):
            "Failed to read the server response: \(underlying)"
        }
    }
}
