import Foundation

/// HTTP methods. TMDB read APIs are all GET today, but modeling this now means
/// POST/DELETE (e.g. account features) drop in without refactoring.
enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case delete = "DELETE"
}
