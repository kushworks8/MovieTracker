import SwiftUI

/// A single movie row: thumbnail poster + title, year, rating, and optionally
/// the user's own rating. Shared across Search and the saved lists.
struct MovieRow: View {
    let movie: Movie
    var userRating: Double? = nil          // shown only for rated saved movies

    var body: some View {
        HStack(spacing: 12) {
            MoviePosterView(url: movie.posterURL(size: .thumbnail))
                .frame(width: 60, height: 90)

            VStack(alignment: .leading, spacing: 4) {
                Text(movie.title)
                    .font(.headline)
                    .lineLimit(2)

                if !movie.releaseYear.isEmpty {
                    Text(movie.releaseYear)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                // TMDB community rating.
                HStack(spacing: 4) {
                    Image(systemName: "star.fill").foregroundStyle(.yellow)
                    Text(movie.voteAverage, format: .number.precision(.fractionLength(1)))
                        .foregroundStyle(.secondary)
                }
                .font(.caption)

                // The user's own rating, if they've rated it.
                if let userRating {
                    StarRatingView(rating: userRating, size: 12, spacing: 2)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview {
    List {
        MovieRow(movie: .sample)
        MovieRow(movie: Movie.samples[1], userRating: 4.5)
    }
    .listStyle(.plain)
}
#endif
