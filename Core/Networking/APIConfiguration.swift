import Foundation

/// Central configuration for the TMDB API: base URLs, image URLs, and the
/// authentication token.
///
/// The token is **never** hardcoded. It's read from the app's `Info.plist`
/// key `TMDB_ACCESS_TOKEN`, populated at build time from a git-ignored
/// `Secrets.xcconfig`. This keeps secrets out of source control.
enum APIConfiguration {
    /// Base URL for all TMDB REST calls.
    static let baseURL = URL(string: "https://api.themoviedb.org/3")!

    /// Base URL for TMDB-hosted images.
    static let imageBaseURL = URL(string: "https://image.tmdb.org/t/p")!

    /// The TMDB v4 Read Access Token, read from the bundle.
    ///
    /// We crash deliberately with a clear message if it's missing — a
    /// misconfigured token is a developer error to catch immediately.
    static let accessToken: String = {
        guard
            let token = Bundle.main.object(forInfoDictionaryKey: "TMDB_ACCESS_TOKEN") as? String,
            !token.isEmpty
        else {
            fatalError("""
                Missing TMDB_ACCESS_TOKEN.
                1. Create Resources/Secrets.xcconfig with:
                   TMDB_ACCESS_TOKEN = your_token_here
                2. Set it as the project's config file (Project ▸ Info ▸ Configurations).
                3. Add to Info.plist: TMDB_ACCESS_TOKEN = $(TMDB_ACCESS_TOKEN)
                """)
        }
        return token
    }()

    /// Supported TMDB image sizes — pick per use-case to avoid downloading huge
    /// images for tiny thumbnails.
    enum ImageSize: String {
        case poster = "w500"
        case backdrop = "w780"
        case thumbnail = "w185"
        case original = "original"
    }

    /// Builds a full image URL from a TMDB image path (e.g. "/abc123.jpg").
    /// Returns `nil` when the path is missing so callers can show a placeholder.
    static func imageURL(path: String?, size: ImageSize = .poster) -> URL? {
        guard let path else { return nil }
        return imageBaseURL
            .appendingPathComponent(size.rawValue)
            .appendingPathComponent(path)
    }
}
