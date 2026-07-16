import SwiftUI

/// The root shell. Tab selection is driven by the shared `AppRouter`, so code
/// anywhere can switch tabs by setting `router.selectedTab`.
struct RootTabView: View {
    @Environment(AppRouter.self) private var router

    var body: some View {
        // `@Bindable` derives bindings ($router.selectedTab) from an
        // @Observable object held in the environment.
        @Bindable var router = router

        TabView(selection: $router.selectedTab) {
            Tab(AppTab.home.title,
                systemImage: AppTab.home.systemImage,
                value: .home) {
                HomeView()
            }

            Tab(AppTab.search.title,
                systemImage: AppTab.search.systemImage,
                value: .search) {
                SearchView()
            }

            Tab(AppTab.watchlist.title,
                systemImage: AppTab.watchlist.systemImage,
                value: .watchlist) {
                WatchlistView()
            }

            Tab(AppTab.profile.title,
                systemImage: AppTab.profile.systemImage,
                value: .profile) {
                ProfileView()
            }
        }
        .tint(AppTheme.accent)   // propagates to all descendant controls
    }
}

#if DEBUG
#Preview("Light") {
    RootTabView()
        .environment(AppRouter())
        .modelContainer(for: SavedMovie.self, inMemory: true)
}

#Preview("Dark") {
    RootTabView()
        .environment(AppRouter())
        .modelContainer(for: SavedMovie.self, inMemory: true)
        .preferredColorScheme(.dark)
}
#endif
