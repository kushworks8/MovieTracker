import Foundation

/// A declarative description of a single API request.
///
/// An `Endpoint` knows *what* to request but not *how* to execute it — that's
/// the `APIClient`'s job. This separation makes endpoints trivial to unit-test
/// and keeps the client generic.
struct Endpoint {
    let path: String                 // e.g. "/search/movie"
    let method: HTTPMethod
    let queryItems: [URLQueryItem]

    init(
        path: String,
        method: HTTPMethod = .get,
        queryItems: [URLQueryItem] = []
    ) {
        self.path = path
        self.method = method
        self.queryItems = queryItems
    }

    /// Assembles a fully-formed `URLRequest`, including auth headers.
    /// Throws `APIError.invalidURL` if the components can't produce a URL.
    func urlRequest() throws -> URLRequest {
        var components = URLComponents(
            url: APIConfiguration.baseURL.appendingPathComponent(path),
            resolvingAgainstBaseURL: false
        )
        if !queryItems.isEmpty {
            components?.queryItems = queryItems
        }

        guard let url = components?.url else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "accept")
        request.setValue(
            "Bearer \(APIConfiguration.accessToken)",
            forHTTPHeaderField: "Authorization"
        )
        return request
    }
}
