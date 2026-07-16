import SwiftUI

/// A vertical poster card for grid layouts: poster + rating badge + title.
///
/// Complements `MovieRow` (used in lists). Both share `MoviePosterView`, so
/// image loading and placeholders look identical everywhere.
struct MoviePosterCard: View {
    let movie: Movie

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            MoviePosterView(url: movie.posterURL(), cornerRadius: 12)
                // Enforce the 2:3 poster ratio so every card aligns in the grid.
                .aspectRatio(2.0 / 3.0, contentMode: .fit)
                .overlay(alignment: .topTrailing) {
                    ratingBadge
                        .padding(6)
                }

            Text(movie.title)
                .font(.caption.weight(.medium))
                .lineLimit(2, reservesSpace: true)   // uniform card heights
                .foregroundStyle(.primary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(movie.title), rated \(movie.voteAverage, format: .number.precision(.fractionLength(1)))")
    }

    private var ratingBadge: some View {
        HStack(spacing: 2) {
            Image(systemName: "star.fill")
            Text(movie.voteAverage, format: .number.precision(.fractionLength(1)))
        }
        .font(.caption2.weight(.semibold))
        .foregroundStyle(.white)
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(.black.opacity(0.6), in: Capsule())
    }
}

#if DEBUG
#Preview {
    MoviePosterCard(movie: .sample)
        .frame(width: 140)
        .padding()
}
#endif
