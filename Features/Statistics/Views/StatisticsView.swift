import SwiftUI
import SwiftData
import Charts

/// The statistics dashboard: summary tiles + charts derived from saved movies.
struct StatisticsView: View {
    // All saved movies, reactively. Recomputing stats on change is cheap for a
    // personal library and keeps the dashboard always up to date.
    @Query private var savedMovies: [SavedMovie]

    private var stats: MovieStatistics {
        StatisticsCalculator.calculate(from: savedMovies)
    }

    private let tileColumns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        Group {
            if stats.isEmpty {
                ContentUnavailableView(
                    "No Stats Yet",
                    systemImage: "chart.bar",
                    description: Text("Watch, rate, and save movies to see your stats.")
                )
            } else {
                dashboard
            }
        }
        .navigationTitle("Statistics")
    }

    private var dashboard: some View {
        ScrollView {
            VStack(spacing: 16) {
                summaryTiles

                if stats.ratedCount > 0 { ratingChart }
                if !stats.topGenres.isEmpty { genreChart }
                if !stats.watchedByDecade.isEmpty { decadeChart }
            }
            .padding()
        }
    }

    private var summaryTiles: some View {
        LazyVGrid(columns: tileColumns, spacing: 12) {
            StatTile(title: "Watched", value: "\(stats.watchedCount)",
                     systemImage: "checkmark.circle.fill", tint: .green)
            StatTile(title: "Watchlist", value: "\(stats.watchlistCount)",
                     systemImage: "bookmark.fill", tint: .accentColor)
            StatTile(title: "Favorites", value: "\(stats.favoritesCount)",
                     systemImage: "heart.fill", tint: .red)
            StatTile(title: "Avg Rating",
                     value: stats.averageRating.map { String(format: "%.1f", $0) } ?? "—",
                     systemImage: "star.fill", tint: .yellow)
        }
    }

    private var ratingChart: some View {
        ChartCard(title: "Your Ratings") {
            Chart(stats.ratingDistribution) { bucket in
                BarMark(
                    x: .value("Rating", bucket.label),
                    y: .value("Count", bucket.count)
                )
                .foregroundStyle(.yellow)
            }
            .frame(height: 180)
        }
    }

    private var genreChart: some View {
        ChartCard(title: "Top Genres (Watched)") {
            Chart(stats.topGenres) { item in
                BarMark(
                    x: .value("Count", item.count),
                    y: .value("Genre", item.genre)   // horizontal bars fit labels
                )
                .foregroundStyle(.blue)
            }
            .frame(height: CGFloat(stats.topGenres.count) * 40 + 20)
        }
    }

    private var decadeChart: some View {
        ChartCard(title: "Watched by Decade") {
            Chart(stats.watchedByDecade) { item in
                BarMark(
                    x: .value("Decade", item.label),
                    y: .value("Count", item.count)
                )
                .foregroundStyle(.purple)
            }
            .frame(height: 180)
        }
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        StatisticsView()
    }
    .modelContainer(PreviewData.savedContainer)
}
#endif
