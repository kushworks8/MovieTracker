import Testing
@testable import MovieTracker

@MainActor
struct AppRouterTests {

    @Test("Router starts on the Home tab")
    func defaultsToHome() {
        #expect(AppRouter().selectedTab == .home)
    }

    @Test("Selecting a tab updates the router")
    func selectionUpdates() {
        let router = AppRouter()
        router.selectedTab = .watchlist
        #expect(router.selectedTab == .watchlist)
    }
}
