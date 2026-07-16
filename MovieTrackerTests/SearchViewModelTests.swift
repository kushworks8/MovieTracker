import Testing
@testable import MovieTracker

/// Unit tests for `SearchViewModel`'s state transitions.
/// `@MainActor` because the ViewModel is main-actor isolated.
@MainActor
struct SearchViewModelTests {

    @Test("Blank query resets to idle without calling the service")
    func blankQueryIsIdle() async {
        let sut = SearchViewModel(service: MockMovieService(), debounce: .zero)
        sut.query = "   "
        await sut.search()
        #expect(sut.state.isIdle)
    }

    @Test("A successful search produces the loaded state with results")
    func successfulSearchLoads() async {
        let sut = SearchViewModel(
            service: MockMovieService(searchResult: .success(Movie.samples)),
            debounce: .zero
        )
        sut.query = "Batman"
        await sut.search()
        #expect(sut.state.loadedMovies?.count == Movie.samples.count)
    }

    @Test("A search with no matches produces the empty state")
    func emptyResultsAreEmptyState() async {
        let sut = SearchViewModel(
            service: MockMovieService(searchResult: .success([])),
            debounce: .zero
        )
        sut.query = "nonexistent"
        await sut.search()
        #expect(sut.state.isEmpty)
    }

    @Test("A service error surfaces as the failed state")
    func serviceErrorFails() async {
        let sut = SearchViewModel(
            service: MockMovieService(searchResult: .failure(.unauthorized)),
            debounce: .zero
        )
        sut.query = "Batman"
        await sut.search()
        #expect(sut.state.failure == .unauthorized)
    }
}

// MARK: - Test helpers for pattern-matching the enum state

private extension SearchViewModel.SearchState {
    var isIdle: Bool  { if case .idle = self { true } else { false } }
    var isEmpty: Bool { if case .empty = self { true } else { false } }
    var loadedMovies: [Movie]? { if case .loaded(let m) = self { m } else { nil } }
    var failure: APIError? { if case .failed(let e) = self { e } else { nil } }
}
