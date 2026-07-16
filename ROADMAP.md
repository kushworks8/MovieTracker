# Roadmap

Deferred items, framed as a growth path. Each names the concept it demonstrates.

## Near-term (rounds out the app)
1. **Pagination / infinite scroll** — a reusable paginator with a `.loadingMore`
   sub-state on Home & Search. _Cursor state management, prefetching._
2. **Genre filtering as a relationship** — model `Genre` as a SwiftData entity
   related to `SavedMovie`, enabling query-level genre filters and moving genre
   stats into the DB. _Relational modeling, migrations._
3. **Cast, trailers & similar** — TMDB `append_to_response=credits,videos,similar`
   in one request. _API efficiency, nested decoding._
4. **Persist sort/filter & last tab** — `@SceneStorage`/`@AppStorage`.
   _State restoration._
5. **Search within a saved list** — `.searchable` + a dynamic predicate capturing
   the query string.

## Robustness (engineering maturity)
6. **Versioned schema + explicit `MigrationPlan`** — `SchemaV1…V2` for a
   destructive change. _Real migration, not just the happy path._
7. **`URLProtocol`-stubbed networking tests** — test `LiveAPIClient`'s decoding
   and status mapping offline. _Testing the hard-to-test layer._
8. **Retry with backoff for 429/5xx** — in `APIClient`. _Resilience, exponential
   backoff._
9. **CI (GitHub Actions, macOS runner)** — build + test on every PR.
   _Professional workflow._
10. **Snapshot tests** — catch UI regressions in light/dark.

## Platform & delight
11. **Notifications + deep linking** — "your watchlist movie releases today" →
    `AppRouter` pushes straight to detail (the router is built for this).
    _App lifecycle, URL routing._
12. **WidgetKit** — a "Currently Watching" or stats widget sharing the SwiftData
    store via an App Group. _Extensions, shared containers._
13. **iCloud sync** — flip SwiftData to a CloudKit-backed container.
    _Sync, conflict handling._
14. **Localization** — extract strings to a String Catalog (formatters are already
    locale-aware). _i18n readiness._
15. **Undo on swipe-delete** — a "Removed — Undo" toast.

## Portfolio polish
16. **Custom app icon** (indigo clapperboard motif) in `Assets ▸ AppIcon`.
17. **TMDB logo** next to the attribution line in Profile.
18. **Screenshots & a short demo GIF** in the README.
