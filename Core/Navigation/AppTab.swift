import SwiftUI

/// The set of top-level tabs in the app.
///
/// Single source of truth for tab identity, order, titles, and icons. Driving
/// the `TabView` from an enum lets us switch tabs programmatically (deep links,
/// notifications, empty-state CTAs).
enum AppTab: Int, CaseIterable, Identifiable, Hashable {
    case home
    case search
    case watchlist
    case profile

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .home:      "Home"
        case .search:    "Search"
        case .watchlist: "Watchlist"
        case .profile:   "Profile"
        }
    }

    /// SF Symbol name — gives us Dark Mode, Dynamic Type, and accessibility free.
    var systemImage: String {
        switch self {
        case .home:      "house"
        case .search:    "magnifyingglass"
        case .watchlist: "bookmark"
        case .profile:   "person.crop.circle"
        }
    }
}
