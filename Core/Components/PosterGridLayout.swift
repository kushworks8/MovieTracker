import SwiftUI

/// Shared poster-grid column spec, so the real grid and its skeleton match
/// exactly (no layout shift when content loads in).
enum PosterGridLayout {
    static let columns = [
        GridItem(.adaptive(minimum: 110, maximum: 160), spacing: 16)
    ]
}
