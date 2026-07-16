import SwiftUI

/// The Home tab: a scrollable grid of popular movies with pull-to-refresh.
struct HomeView: View {
    @State private var viewModel: HomeViewModel
    @Namespace private var namespace

    init(viewModel: HomeViewModel = HomeViewModel()) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Popular")
        }
        // Fetch once on first appearance; skip on subsequent tab switches.
        .task {
            if case .loading = viewModel.state {
                await viewModel.load()
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            SkeletonPosterGrid()

        case .loaded(let movies):
            grid(movies)

        case .failed(let error):
            ContentUnavailableView {
                Label("Couldn’t Load Movies", systemImage: "wifi.slash")
            } description: {
                Text(error.errorDescription ?? "Please try again.")
            } actions: {
                Button("Retry") {
                    Task { await viewModel.load() }
                }
            }
        }
    }

    private func grid(_ movies: [Movie]) -> some View {
        ScrollView {
            LazyVGrid(columns: PosterGridLayout.columns, spacing: 16) {
                ForEach(movies) { movie in
                    NavigationLink(value: movie) {
                        MoviePosterCard(movie: movie)
                            .matchedTransitionSource(id: movie.id, in: namespace)
                    }
                    .buttonStyle(.plain)   // keep poster colors, not link-blue
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
        }
        .refreshable {
            await viewModel.refresh()
        }
        .movieDestination(in: namespace)
    }
}

#if DEBUG
#Preview("Loaded") {
    HomeView(viewModel: HomeViewModel(service: MockMovieService()))
        .modelContainer(for: SavedMovie.self, inMemory: true)
}

#Preview("Error") {
    HomeView(viewModel: HomeViewModel(
        service: MockMovieService(popularResult: .failure(.serverError(statusCode: 500)))
    ))
    .modelContainer(for: SavedMovie.self, inMemory: true)
}
#endif
