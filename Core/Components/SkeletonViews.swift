import SwiftUI

/// A neutral placeholder rectangle used to build skeletons.
private struct SkeletonShape: View {
    var cornerRadius: CGFloat = 4
    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(Color(.tertiarySystemFill))
    }
}

/// Placeholder mirroring `MoviePosterCard`'s layout.
struct SkeletonPosterCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            SkeletonShape(cornerRadius: 12)
                .aspectRatio(2.0 / 3.0, contentMode: .fit)
            SkeletonShape().frame(height: 10)
            SkeletonShape().frame(width: 60, height: 10)
        }
    }
}

/// Placeholder mirroring `MovieRow`'s layout.
struct SkeletonMovieRow: View {
    var body: some View {
        HStack(spacing: 12) {
            SkeletonShape(cornerRadius: 8).frame(width: 60, height: 90)
            VStack(alignment: .leading, spacing: 8) {
                SkeletonShape().frame(height: 12)
                SkeletonShape().frame(width: 90, height: 10)
                SkeletonShape().frame(width: 50, height: 10)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
    }
}

/// A full-screen skeleton grid matching the Home layout.
struct SkeletonPosterGrid: View {
    var count = 8

    var body: some View {
        ScrollView {
            LazyVGrid(columns: PosterGridLayout.columns, spacing: 16) {
                ForEach(0..<count, id: \.self) { _ in
                    SkeletonPosterCard()
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
        }
        .shimmering()
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

/// A skeleton list matching the Search results layout.
struct SkeletonMovieList: View {
    var count = 8

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(0..<count, id: \.self) { _ in
                    SkeletonMovieRow()
                        .padding(.horizontal)
                }
            }
            .padding(.top, 8)
        }
        .shimmering()
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

#if DEBUG
#Preview("Skeleton Grid") { SkeletonPosterGrid() }
#Preview("Skeleton List") { SkeletonMovieList() }
#endif
