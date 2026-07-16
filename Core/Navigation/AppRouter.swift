import SwiftUI

/// App-wide navigation state. Currently owns the selected tab; this is the
/// single place we'll later add deep-link and notification routing.
///
/// Injected into the environment so any view — at any depth — can switch tabs
/// without bindings being threaded through intermediate views.
@MainActor
@Observable
final class AppRouter {
    var selectedTab: AppTab = .home
}
