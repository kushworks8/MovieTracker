import SwiftUI

extension View {
    /// Registers the shared movie → detail navigation destination.
    ///
    /// Both Search, Home, and the saved lists push `Movie` values; centralizing
    /// the mapping here keeps them consistent and navigation lazy.
    ///
    /// Pass a `namespace` to enable the iOS 18 zoom transition; the matching
    /// `.matchedTransitionSource(id:in:)` must be set on each source view.
    func movieDestination(in namespace: Namespace.ID? = nil) -> some View {
        navigationDestination(for: Movie.self) { movie in
            if let namespace {
                MovieDetailView(movie: movie)
                    .navigationTransition(.zoom(sourceID: movie.id, in: namespace))
            } else {
                MovieDetailView(movie: movie)
            }
        }
    }
}
