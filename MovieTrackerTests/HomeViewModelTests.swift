import Testing
@testable import MovieTracker

@MainActor
struct HomeViewModelTests {

    @Test("Initial load populates the loaded state")
    func loadsPopular() async {
        let sut = HomeViewModel(
            service: MockMovieService(popularResult: .success(Movie.samples))
        )
        await sut.load()
        #expect(sut.state.movies?.count == Movie.samples.count)
    }

    @Test("A failed initial load surfaces the failed state")
    func loadFailure() async {
        let sut = HomeViewModel(
            service: MockMovieService(popularResult: .failure(.unauthorized))
        )
        await sut.load()
        #expect(sut.state.error == .unauthorized)
    }

    @Test("A failed refresh keeps the previously loaded movies on screen")
    func refreshFailureKeepsData() async {
        let service = SequencePopularService(results: [
            .success(Movie.samples),
            .failure(.serverError(statusCode: 500)),
        ])
        let sut = HomeViewModel(service: service)

        await sut.load()                          // succeeds → loaded
        #expect(sut.state.movies?.count == Movie.samples.count)

        await sut.refresh()                       // fails → should keep data
        #expect(sut.state.movies?.count == Movie.samples.count)
        #expect(sut.state.error == nil)
    }
}

// MARK: - Helpers

private extension HomeViewModel.State {
    var movies: [Movie]? { if case .loaded(let m) = self { m } else { nil } }
    var error: APIError? { if case .failed(let e) = self { e } else { nil } }
}

/// A stateful mock returning a different result on each `popularMovies` call.
/// Implemented as an `actor`, which is `Sendable` by construction — the clean
/// way to hold mutable test state under Swift 6 strict concurrency.
private actor SequencePopularService: MovieService {
    private let results: [Result<[Movie], APIError>]
    private var index = 0

    init(results: [Result<[Movie], APIError>]) {
        self.results = results
    }

    func popularMovies(page: Int) async throws -> [Movie] {
        defer { index = min(index + 1, results.count - 1) }
        return try results[index].get()
    }

    func searchMovies(query: String, page: Int) async throws -> [Movie] { [] }
    func movieDetails(id: Int) async throws -> MovieDetail { .sample }
}
