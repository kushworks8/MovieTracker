import SwiftUI
import SwiftData

/// The application entry point.
///
/// Kept intentionally thin: it declares the root scene, creates the app-wide
/// `AppRouter`, and installs the SwiftData container. No business logic.
@main
struct MovieTrackerApp: App {
    // Owned here (app lifetime) and injected into the whole view tree.
    @State private var router = AppRouter()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(router)
        }
        // Creates the SwiftData container and injects a ModelContext into the
        // environment for the whole app.
        .modelContainer(for: SavedMovie.self)
    }
}
