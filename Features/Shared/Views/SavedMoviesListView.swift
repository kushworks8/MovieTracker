import SwiftUI
import SwiftData

/// A saved-movie list with sort & filter controls.
///
/// This is the *container*: it owns the sort/filter state and the toolbar. The
/// actual `@Query` lives in the private `FilteredSavedMoviesList` child, which
/// is re-initialized (and thus re-queries) whenever these selections change.
struct SavedMoviesListView: View {
    let list: SavedList

    @State private var sort: SavedMovieSort
    @State private var ratingFilter: RatingFilter = .all

    init(list: SavedList) {
        self.list = list
        _sort = State(initialValue: SavedMovieSort.defaultSort(for: list))
    }

    var body: some View {
        FilteredSavedMoviesList(
            list: list,
            sort: sort,
            ratingFilter: ratingFilter
        )
        .navigationTitle(list.title)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                sortFilterMenu
            }
        }
    }

    private var sortFilterMenu: some View {
        Menu {
            Picker("Sort By", selection: $sort) {
                ForEach(SavedMovieSort.options(for: list)) { option in
                    Text(option.label).tag(option)
                }
            }
            Picker("Filter", selection: $ratingFilter) {
                ForEach(RatingFilter.allCases) { option in
                    Text(option.label).tag(option)
                }
            }
        } label: {
            Label(
                "Sort & Filter",
                systemImage: ratingFilter == .all
                    ? "line.3.horizontal.decrease.circle"
                    : "line.3.horizontal.decrease.circle.fill"
            )
        }
    }
}

/// The reactive, filtered/sorted list. Its `@Query` is configured from the
/// injected sort/filter parameters — the heart of the dynamic-query pattern.
private struct FilteredSavedMoviesList: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppRouter.self) private var router
    @Query private var items: [SavedMovie]
    @Namespace private var namespace

    private let list: SavedList
    private let isFiltering: Bool

    init(list: SavedList, sort: SavedMovieSort, ratingFilter: RatingFilter) {
        self.list = list
        self.isFiltering = (ratingFilter != .all)
        _items = Query(
            filter: SavedMoviesQuery.predicate(list: list, minRating: ratingFilter.minRating),
            sort: sort.descriptors,
            animation: .default                 // animate insertions/removals
        )
    }

    var body: some View {
        Group {
            if items.isEmpty {
                emptyState
            } else {
                List {
                    ForEach(items) { item in
                        NavigationLink(value: item.asMovie) {
                            MovieRow(movie: item.asMovie, userRating: item.userRating)
                                .matchedTransitionSource(id: item.movieID, in: namespace)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                remove(item)
                            } label: {
                                Label("Remove", systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .movieDestination(in: namespace)
            }
        }
    }

    /// Distinguishes "list is empty" (offer a way forward) from "filters
    /// matched nothing" (tell them to adjust filters).
    @ViewBuilder
    private var emptyState: some View {
        if isFiltering {
            ContentUnavailableView(
                "No Matches",
                systemImage: "line.3.horizontal.decrease.circle",
                description: Text("No movies match your current filters.")
            )
        } else {
            ContentUnavailableView {
                Label(list.emptyTitle, systemImage: list.systemImage)
            } description: {
                Text(list.emptyMessage)
            } actions: {
                Button {
                    router.selectedTab = list.emptyCTATab
                } label: {
                    Text(list.emptyCTATitle)
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    private func remove(_ item: SavedMovie) {
        let repository = SavedMovieRepository(context: modelContext)
        withAnimation {
            list.remove(item.asMovie, using: repository)
        }
    }
}

#if DEBUG
#Preview("Favorites") {
    NavigationStack {
        SavedMoviesListView(list: .favorites)
    }
    .environment(AppRouter())
    .modelContainer(PreviewData.savedContainer)
}

#Preview("Empty Watchlist") {
    NavigationStack {
        SavedMoviesListView(list: .watchlist)
    }
    .environment(AppRouter())
    .modelContainer(for: SavedMovie.self, inMemory: true)
}
#endif
