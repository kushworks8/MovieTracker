import SwiftUI
import SwiftData

/// The Profile tab — hub for the user's lists, insights, and (later) settings.
struct ProfileView: View {
    // Lightweight reactive counts for the list badges.
    @Query(filter: #Predicate<SavedMovie> { $0.isFavorite })
    private var favorites: [SavedMovie]

    @Query(filter: #Predicate<SavedMovie> { $0.isWatched })
    private var watched: [SavedMovie]

    var body: some View {
        NavigationStack {
            List {
                Section("Insights") {
                    NavigationLink {
                        StatisticsView()
                    } label: {
                        Label("Statistics", systemImage: "chart.bar.fill")
                            .foregroundStyle(.purple)
                    }
                }

                Section("My Lists") {
                    NavigationLink {
                        SavedMoviesListView(list: .favorites)
                    } label: {
                        Label("Favorites", systemImage: "heart.fill")
                            .foregroundStyle(.red)
                    }
                    .badge(favorites.count)

                    NavigationLink {
                        SavedMoviesListView(list: .watched)
                    } label: {
                        Label("Watched", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    }
                    .badge(watched.count)
                }

                Section {
                    // TMDB attribution (required by their terms of use).
                    Text("This product uses the TMDB API but is not endorsed or certified by TMDB.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Profile")
        }
    }
}

#if DEBUG
#Preview {
    ProfileView()
        .environment(AppRouter())
        .modelContainer(PreviewData.savedContainer)
}
#endif
