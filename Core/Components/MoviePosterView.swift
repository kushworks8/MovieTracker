import SwiftUI

/// Reusable poster image with consistent loading, success, and failure states.
///
/// Wraps `AsyncImage` so every screen shows the same placeholder styling.
/// Missing/failed images fall back to a film icon rather than a blank box.
struct MoviePosterView: View {
    let url: URL?
    var cornerRadius: CGFloat = 8

    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .empty:
                placeholder { ProgressView() }
            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()
            case .failure:
                placeholder {
                    Image(systemName: "film")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                }
            @unknown default:
                placeholder { EmptyView() }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }

    private func placeholder<Content: View>(
        @ViewBuilder content: () -> Content
    ) -> some View {
        ZStack {
            Rectangle().fill(.quaternary)
            content()
        }
    }
}
