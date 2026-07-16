import SwiftUI

/// A reusable shimmer: a soft light band sweeps across the view to signal
/// active loading. Honors Reduce Motion by rendering static instead.
struct ShimmerModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var phase: CGFloat = 0
    var duration: Double = 1.3

    func body(content: Content) -> some View {
        content
            .overlay {
                GeometryReader { proxy in
                    let width = proxy.size.width
                    LinearGradient(
                        colors: [.clear, Color.white.opacity(0.25), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: width)
                    // Sweep from just off the left edge to off the right edge.
                    .offset(x: -width + phase * (width * 2))
                }
                .allowsHitTesting(false)
            }
            .clipped()
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.linear(duration: duration).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
    }
}

extension View {
    /// Applies an animated loading shimmer over this view.
    func shimmering(duration: Double = 1.3) -> some View {
        modifier(ShimmerModifier(duration: duration))
    }
}
