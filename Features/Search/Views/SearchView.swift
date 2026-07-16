import SwiftUI

/// The Search screen: a search bar and a results list that reflects the
/// ViewModel's finite state (idle / loading / loaded / empty / failed).
struct SearchView: View {
    @State private var viewModel: SearchViewModel
    @Namespace private var namespace

    /// Injectable ViewModel (defaults to the live one). Production callers use
    /// `SearchView()`; Previews/tests pass a mock-backed ViewModel.
    init(viewModel: SearchViewModel = SearchViewModel()) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Search")
        }
        .searchable(
            text: $viewModel.query,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search movies"
        )
        // Re-runs whenever `query` changes; SwiftUI cancels the prior task,
        // which powers our debounce + stale-request protection.
        .task(id: viewModel.query) {
            await viewModel.search()
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            ContentUnavailableView(
                "Search Movies",
                systemImage: "magnifyingglass",
                description: Text("Find any movie by title.")
            )

        case .loading:
            SkeletonMovieList()

        case .loaded(let movies):
            resultsList(movies)

        case .empty:
            ContentUnavailableView.search(text: viewModel.query)

        case .failed(let error):
            ContentUnavailableView {
                Label("Something Went Wrong", systemImage: "exclamationmark.triangle")
            } description: {
                Text(error.errorDescription ?? "Please try again.")
            } actions: {
                Button("Retry") {
                    Task { await viewModel.search() }
                }
            }
        }
    }

    private func resultsList(_ movies: [Movie]) -> some View {
        List(movies) { movie in
            NavigationLink(value: movie) {
                MovieRow(movie: movie)
                    .matchedTransitionSource(id: movie.id, in: namespace)
            }
        }
        .listStyle(.plain)
        .movieDestination(in: namespace)
    }
}

#if DEBUG
#Preview("Results") {
    SearchView(viewModel: {
        let vm = SearchViewModel(service: MockMovieService(), debounce: .zero)
        vm.query = "Batman"
        return vm
    }())
    .modelContainer(for: SavedMovie.self, inMemory: true)
}

#Preview("Empty") {
    SearchView(viewModel: {
        let vm = SearchViewModel(
            service: MockMovieService(searchResult: .success([])),
            debounce: .zero
        )
        vm.query = "zzzzz"
        return vm
    }())
    .modelContainer(for: SavedMovie.self, inMemory: true)
}

#Preview("Error") {
    SearchView(viewModel: {
        let vm = SearchViewModel(
            service: MockMovieService(searchResult: .failure(.unauthorized)),
            debounce: .zero
        )
        vm.query = "Batman"
        return vm
    }())
    .modelContainer(for: SavedMovie.self, inMemory: true)
}
#endif
