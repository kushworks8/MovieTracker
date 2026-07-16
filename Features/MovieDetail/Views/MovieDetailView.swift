import SwiftUI

/// Rich movie detail screen.
///
/// Renders immediately from the `Movie` passed by the navigation layer, then
/// enriches with `MovieDetail` (genres, runtime, tagline) once fetched.
/// Hosts the save action bar, rating control, and review editor.
struct MovieDetailView: View {
    /// Base data available instantly from the list — used for the header and
    /// as a fallback while (or if) the detail fetch is pending/failed.
    let movie: Movie

    @State private var viewModel: MovieDetailViewModel
    @Environment(\.modelContext) private var modelContext
    @State private var isEditingReview = false

    init(movie: Movie, service: MovieService = LiveMovieService()) {
        self.movie = movie
        _viewModel = State(initialValue:
            MovieDetailViewModel(movieID: movie.id, service: service)
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                infoRow
                actionBar
                ratingSection
                reviewSection
                enrichment
                overviewSection
            }
            .padding(.bottom, 32)
        }
        .navigationTitle(movie.title)
        .navigationBarTitleDisplayMode(.inline)
        .ignoresSafeArea(edges: .top)
        .task {
            viewModel.refreshSavedStatus(using: modelContext)
            await viewModel.load()
        }
        .sheet(isPresented: $isEditingReview) {
            ReviewEditorView(initialText: viewModel.userReview) { text in
                viewModel.saveReview(text, for: movie, using: modelContext)
            }
        }
        // Haptic feedback when saved states or the rating change.
        .sensoryFeedback(.selection, trigger: viewModel.isInWatchlist)
        .sensoryFeedback(.selection, trigger: viewModel.isFavorite)
        .sensoryFeedback(.selection, trigger: viewModel.isWatched)
        .sensoryFeedback(.selection, trigger: viewModel.userRating)
    }

    // MARK: - Header (backdrop + poster + title)

    private var header: some View {
        ZStack(alignment: .bottomLeading) {
            MoviePosterView(url: movie.backdropURL(size: .backdrop), cornerRadius: 0)
                .frame(height: 240)
                .frame(maxWidth: .infinity)
                .clipped()
                .overlay(
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.7)],
                        startPoint: .center,
                        endPoint: .bottom
                    )
                )

            HStack(alignment: .bottom, spacing: 12) {
                MoviePosterView(url: movie.posterURL())
                    .frame(width: 90, height: 135)
                    .shadow(radius: 6)

                VStack(alignment: .leading, spacing: 4) {
                    Text(movie.title)
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                        .lineLimit(3)
                    if !movie.releaseYear.isEmpty {
                        Text(movie.releaseYear)
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                }
                Spacer(minLength: 0)
            }
            .padding()
        }
    }

    // MARK: - Info row (rating • runtime • status)

    private var infoRow: some View {
        HStack(spacing: 16) {
            Label {
                Text(movie.voteAverage, format: .number.precision(.fractionLength(1)))
            } icon: {
                Image(systemName: "star.fill").foregroundStyle(.yellow)
            }

            if case .loaded(let detail) = viewModel.state {
                if let runtime = detail.formattedRuntime {
                    Label(runtime, systemImage: "clock")
                }
                if let status = detail.status {
                    Label(status, systemImage: "checkmark.seal")
                }
            }
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
        .padding(.horizontal)
    }

    // MARK: - Save action bar

    private var actionBar: some View {
        HStack(spacing: 12) {
            SavedActionButton(
                title: "Watchlist",
                systemImage: "bookmark",
                isActive: viewModel.isInWatchlist
            ) {
                withAnimation { viewModel.toggleWatchlist(movie, using: modelContext) }
            }

            SavedActionButton(
                title: "Favorite",
                systemImage: "heart",
                isActive: viewModel.isFavorite,
                activeColor: .red
            ) {
                withAnimation { viewModel.toggleFavorite(movie, using: modelContext) }
            }

            SavedActionButton(
                title: "Watched",
                systemImage: "checkmark.circle",
                isActive: viewModel.isWatched,
                activeColor: .green
            ) {
                withAnimation { viewModel.toggleWatched(movie, using: modelContext) }
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Rating

    private var ratingSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Your Rating").font(.headline)
                Spacer()
                if viewModel.userRating != nil {
                    Button("Clear") {
                        withAnimation { viewModel.clearRating(movie, using: modelContext) }
                    }
                    .font(.subheadline)
                }
            }
            StarRatingView(
                rating: viewModel.userRating ?? 0,
                onChange: { viewModel.setRatingDisplay($0) },
                onCommit: { viewModel.commitRating($0, for: movie, using: modelContext) }
            )
        }
        .padding(.horizontal)
    }

    // MARK: - Review

    private var reviewSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Your Review").font(.headline)
                Spacer()
                Button(viewModel.userReview.isEmpty ? "Add" : "Edit") {
                    isEditingReview = true
                }
                .font(.subheadline)
            }
            Text(viewModel.userReview.isEmpty ? "No review yet." : viewModel.userReview)
                .font(.body)
                .foregroundStyle(viewModel.userReview.isEmpty ? .secondary : .primary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal)
    }

    // MARK: - Enrichment (genres + tagline), reflecting the fetch state

    @ViewBuilder
    private var enrichment: some View {
        switch viewModel.state {
        case .loading:
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { _ in
                    Capsule()
                        .fill(Color(.tertiarySystemFill))
                        .frame(width: 70, height: 28)
                }
            }
            .padding(.horizontal)
            .shimmering()
            .accessibilityHidden(true)

        case .loaded(let detail):
            VStack(alignment: .leading, spacing: 12) {
                if !detail.genres.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(detail.genres) { genre in
                                GenreChip(title: genre.name)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                if let tagline = detail.tagline, !tagline.isEmpty {
                    Text(tagline)
                        .font(.callout.italic())
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)
                }
            }

        case .failed:
            Label("Couldn’t load extra details.", systemImage: "wifi.slash")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
        }
    }

    // MARK: - Overview

    private var overviewSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Overview")
                .font(.headline)
            Text(movie.overview.isEmpty ? "No overview available." : movie.overview)
                .font(.body)
                .foregroundStyle(movie.overview.isEmpty ? .secondary : .primary)
        }
        .padding(.horizontal)
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        MovieDetailView(movie: .sample, service: MockMovieService())
    }
    .modelContainer(for: SavedMovie.self, inMemory: true)
}

#Preview("Large Type") {
    NavigationStack {
        MovieDetailView(movie: .sample, service: MockMovieService())
    }
    .environment(\.dynamicTypeSize, .accessibility2)
    .modelContainer(for: SavedMovie.self, inMemory: true)
}
#endif
