import Foundation

/// Abstraction over "execute an endpoint and decode the result".
///
/// ViewModels/services depend on this **protocol**, not on `LiveAPIClient`.
/// That's the heart of our dependency injection: tests inject a mock.
///
/// `Sendable` so instances can safely cross concurrency domains (Swift 6).
protocol APIClient: Sendable {
    func send<T: Decodable>(_ endpoint: Endpoint) async throws -> T
}

/// The production `APIClient`, backed by `URLSession`.
struct LiveAPIClient: APIClient {
    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session

        let decoder = JSONDecoder()
        // Maps snake_case JSON keys (poster_path) to camelCase automatically.
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        self.decoder = decoder
    }

    func send<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        let request = try endpoint.urlRequest()

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.requestFailed(underlying: error.localizedDescription)
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        // Map HTTP status codes to typed errors before attempting to decode.
        switch http.statusCode {
        case 200...299:
            break
        case 401:
            throw APIError.unauthorized
        case 404:
            throw APIError.notFound
        case 429:
            throw APIError.rateLimited
        case 500...599:
            throw APIError.serverError(statusCode: http.statusCode)
        default:
            throw APIError.invalidResponse
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingFailed(underlying: error.localizedDescription)
        }
    }
}
