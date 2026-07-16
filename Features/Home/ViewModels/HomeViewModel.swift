import Foundation
import Observation

/// Drives the Home screen: fetching popular movies, with separate paths for
/// the initial load and pull-to-refresh.
@MainActor
@Observable
final class HomeViewModel {

    enum State {
        case loading
        case loaded([Movie])
        case failed(APIError)
    }

    private(set) var state: State = .loading

    private let service: MovieService

    init(service: MovieService = LiveMovieService()) {
        self.service = service
    }

    /// Initial load — shows a full-screen skeleton while fetching.
    func load() async {
        await fetch(showLoading: true)
    }

    /// Pull-to-refresh — keeps current content visible; on failure, retains the
    /// existing movies instead of replacing them with an error screen.
    func refresh() async {
        await fetch(showLoading: false)
    }

    private func fetch(showLoading: Bool) async {
        if showLoading { state = .loading }
        do {
            let movies = try await service.popularMovies()
            state = .loaded(movies)
        } catch {
            // If a refresh fails but we already have movies on screen, keep them.
            if case .loaded = state { return }
            state = .failed(.from(error))
        }
    }
}
