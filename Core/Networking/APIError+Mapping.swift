import Foundation

extension APIError {
    /// Normalizes any thrown `Error` into an `APIError`. If it's already an
    /// `APIError` we pass it through; otherwise we wrap it. Centralized so
    /// every ViewModel maps errors the same way.
    static func from(_ error: Error) -> APIError {
        (error as? APIError) ?? .requestFailed(underlying: error.localizedDescription)
    }
}
