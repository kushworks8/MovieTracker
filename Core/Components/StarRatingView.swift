import SwiftUI

/// A star rating control supporting half-stars.
///
/// - Read-only when no callbacks are supplied (used in list rows).
/// - Interactive when `onChange`/`onCommit` are supplied: drag across the row
///   to set a rating, snapped to the nearest half. `onChange` fires live (for
///   display); `onCommit` fires on gesture end (for persistence).
struct StarRatingView: View {
    let rating: Double
    var maxRating: Int = 5
    var size: CGFloat = 28
    var spacing: CGFloat = 4
    var onChange: ((Double) -> Void)? = nil
    var onCommit: ((Double) -> Void)? = nil

    private var isEditable: Bool { onChange != nil || onCommit != nil }

    var body: some View {
        HStack(spacing: spacing) {
            ForEach(1...maxRating, id: \.self) { index in
                Image(systemName: symbol(for: index))
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
                    .foregroundStyle(.yellow)
            }
        }
        .contentShape(Rectangle())          // whole row is the gesture target
        .gesture(isEditable ? dragGesture : nil)
        .accessibilityElement()
        .accessibilityLabel("Rating")
        .accessibilityValue("\(rating.formatted()) out of \(maxRating)")
    }

    /// Chooses the symbol for a given star position based on the rating.
    private func symbol(for index: Int) -> String {
        let value = Double(index)
        if rating >= value { return "star.fill" }
        if rating >= value - 0.5 { return "star.leadinghalf.filled" }
        return "star"
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0)     // 0 → taps also register
            .onChanged { onChange?(computedRating(atX: $0.location.x)) }
            .onEnded   { onCommit?(computedRating(atX: $0.location.x)) }
    }

    /// Maps a horizontal touch position to a half-step rating in 0.5...max.
    private func computedRating(atX x: CGFloat) -> Double {
        let starWidth = size + spacing
        let raw = Double(x / starWidth)
        let snapped = (raw * 2).rounded(.up) / 2      // nearest half, rounded up
        return min(max(snapped, 0.5), Double(maxRating))
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 20) {
        StarRatingView(rating: 3.5)                    // read-only
        StarRatingView(rating: 4.0, size: 16)          // compact read-only
    }
    .padding()
}
#endif
