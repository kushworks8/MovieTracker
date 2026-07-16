import Testing
@testable import MovieTracker

@MainActor
struct MovieDetailViewModelTests {

    @Test("Loading succeeds and exposes the fetched detail")
    func loadsDetail() async {
        let sut = MovieDetailViewModel(
            movieID: 155,
            service: MockMovieService(detailResult: .success(.sample))
        )
        await sut.load()
        #expect(sut.state.detail?.id == MovieDetail.sample.id)
    }

    @Test("A fetch error surfaces as the failed state")
    func failsGracefully() async {
        let sut = MovieDetailViewModel(
            movieID: 155,
            service: MockMovieService(detailResult: .failure(.notFound))
        )
        await sut.load()
        #expect(sut.state.error == .notFound)
    }
}

private extension MovieDetailViewModel.State {
    var detail: MovieDetail? { if case .loaded(let d) = self { d } else { nil } }
    var error: APIError?     { if case .failed(let e) = self { e } else { nil } }
}
