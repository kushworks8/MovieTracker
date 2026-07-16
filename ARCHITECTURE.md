# Architecture

MovieTracker is a SwiftUI app built on **MVVM** with clear layer boundaries,
dependency injection, and two decoupled data stacks (network + persistence) that
meet at the ViewModel.

## Layered data flow

```
┌──────────────────────────────────────────────────────────────┐
│  VIEW (SwiftUI)                                                │
│  HomeView · SearchView · MovieDetailView · SavedMoviesListView │
│  – renders state, forwards user intent                         │
│  – @Query for reactive local reads                             │
└───────────────┬──────────────────────────────────────────────┘
                │ reads state / calls methods
┌───────────────▼──────────────────────────────────────────────┐
│  VIEWMODEL (@Observable, @MainActor)                           │
│  HomeVM · SearchVM · MovieDetailVM                             │
│  – owns a finite-state enum (idle/loading/loaded/empty/failed) │
│  – debounce, cancellation, error mapping                       │
└──────┬───────────────────────────────────────┬───────────────┘
       │ async                                  │ sync
┌──────▼─────────────────┐      ┌───────────────▼──────────────┐
│  SERVICE               │      │  REPOSITORY (@MainActor)      │
│  MovieService (proto)  │      │  SavedMovieRepository         │
│  – domain operations   │      │  – find-or-create + cleanup   │
│  – hides pagination    │      │  – one write choke-point      │
└──────┬─────────────────┘      └───────────────┬──────────────┘
       │                                         │
┌──────▼─────────────────┐      ┌───────────────▼──────────────┐
│  NETWORKING            │      │  PERSISTENCE (SwiftData)      │
│  APIClient (generic)   │      │  SavedMovie @Model            │
│  Endpoint · APIError   │      │  ModelContainer / @Query      │
│  → TMDB REST           │      │  → on-device SQLite           │
└────────────────────────┘      └───────────────────────────────┘
```

Two independent stacks: a **network stack** (immutable DTOs, never touch the DB)
and a **persistence stack** (`@Model` entities, never touch the network). DTO↔
entity mapping (`SavedMovie(from:)` / `asMovie`) keeps them decoupled, so a TMDB
JSON change never forces a DB migration and vice versa.

## Key patterns

| Pattern | Where | Why |
|---|---|---|
| **Finite-state enum** for UI | every ViewModel | Impossible states unrepresentable; one `switch` in the view |
| **Protocol + DI** | `APIClient`, `MovieService` | Inject mocks → fast, deterministic tests |
| **Generic networking** | `send<T: Decodable>(_ endpoint:)` | New endpoint = ~5 lines, no new stack |
| **Functional core** | `StatisticsCalculator` | Pure `[SavedMovie] → MovieStatistics`; trivially testable |
| **Single write choke-point** | `SavedMovieRepository.mutate` | Dedup + orphan cleanup written once, reused by all setters |
| **Describe variation as data** | `AppTab`, `Endpoint`, `SavedList`, `SavedMovieSort` | Enums carry labels/config → generic views render them |
| **Dynamic `@Query`** | `SavedMoviesListView` | Parent state → child re-init → DB re-queries |
| **Environment routing** | `AppRouter` | Deep views switch tabs without prop-drilling |
| **Structured concurrency** | `.task(id:)` debounce/cancel | Replaces Combine; auto-cancels stale requests |
| **Additive migrations** | `SavedMovie` flags/fields | Each new list/field = free lightweight migration |
| **Progressive disclosure** | `MovieDetailView` | Instant base data + async enrichment |
| **Perceived performance** | skeletons + shimmer | No layout jump; loading feels intentional |

## Concurrency model

- All UI state and SwiftData access is `@MainActor`.
- DTOs are immutable `Sendable` structs; services/clients are `Sendable`.
- Networking uses `async/await`; `.task(id:)` provides debounce + cancellation.
- The one place we hold mutable shared test state uses an `actor`.
- Heavy background persistence (not needed yet) would use a `ModelActor`.

## Persistence design

`SavedMovie` is a single entity with **status flags** (`isInWatchlist`,
`isFavorite`, `isWatched`) plus `userRating`, `userReview`, `dateWatched`,
`dateAdded`, and a `genreIDs` snapshot. One movie can belong to many lists.

- `#Unique([\.movieID])` prevents duplicate rows.
- A snapshot of movie metadata is stored so lists render **offline**.
- `isSaved` (any flag/rating/review set) drives **orphan cleanup**: a row with
  nothing set is deleted automatically by the repository's `mutate` helper.
- New lists/fields were added over time via **automatic lightweight migrations**
  (each new property has a default value).

## Testing strategy

| Layer | Approach |
|---|---|
| ViewModels | State transitions via `MockMovieService` + actor sequence mock |
| Repository | Real in-memory `ModelContainer` (predicates, uniqueness, cleanup) |
| Query predicates | Composed `#Predicate` fetched against a real store |
| Statistics | Pure input→output, no infrastructure |

## Module map

- `Core/Navigation` — `AppTab`, `AppRouter`, `RootTabView`, `movieDestination`
- `Core/Networking` — `APIClient`, `Endpoint`, `TMDBEndpoint`, `APIError`, DTOs
- `Core/Services` — `MovieService` (+ `MockMovieService`)
- `Core/Persistence` — `SavedMovie`, `SavedMovieRepository`, `SavedList`, filtering
- `Core/Components` — reusable views (posters, rows, stars, tiles, skeletons)
- `Core/Theme`, `Core/Utilities` — accent color, genre catalog
- `Features/*` — one folder per feature, each with `Views/` and `ViewModels/`
