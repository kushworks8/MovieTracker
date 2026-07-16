import Foundation
import Observation

/// Drives the Search screen.
///
/// - `@MainActor`: state mutations happen on the main thread, so SwiftUI
///   updates are always safe. `await`-ed network work still runs off-main.
/// - `@Observable`: SwiftUI observes `state` and re-renders on change.
@MainActor
@Observable
final class SearchViewModel {

    /// The finite set of states the Search screen can be in.
    enum SearchState {
        case idle                    // no query entered yet
        case loading
        case loaded([Movie])
        case empty                   // valid query, zero results
        case failed(APIError)
    }

    /// Two-way bound to `.searchable` in the view.
    var query: String = ""

    /// The current screen state. `private(set)` so only the ViewModel mutates it.
    private(set) var state: SearchState = .idle

    /// Debounce interval; injectable so tests can pass `.zero`.
    private let debounce: Duration

    private let service: MovieService

    init(
        service: MovieService = LiveMovieService(),
        debounce: Duration = .milliseconds(300)
    ) {
        self.service = service
        self.debounce = debounce
    }

    /// Runs a search for the current `query`.
    ///
    /// Called from `.task(id: query)`, which cancels the previous invocation
    /// whenever `query` changes — powering debounce and stale-response
    /// protection with no Combine machinery.
    func search() async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmed.isEmpty else {
            state = .idle
            return
        }

        do {
            // Debounce. If the user types again within the interval, this task
            // is cancelled and `Task.sleep` throws — we exit before the network.
            try await Task.sleep(for: debounce)

            state = .loading
            let movies = try await service.searchMovies(query: trimmed)

            // If cancelled while in flight, don't clobber a newer search's state.
            guard !Task.isCancelled else { return }

            state = movies.isEmpty ? .empty : .loaded(movies)
        } catch {
            // A cancellation is expected — never surface it as an error.
            guard !Task.isCancelled else { return }
            state = .failed(.from(error))
        }
    }
}
