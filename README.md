# Pokédex

Flutter Pokédex for iOS, Android, and Web. It lists Pokémon from [PokéAPI](https://pokeapi.co/), opens a detail screen, and keeps working offline from a local cache.

## Run

Install Flutter 3.47+ and a device, emulator, or Chrome.

```bash
flutter pub get
```

Mobile:

```bash
flutter run
```

Web:

```bash
flutter run -d chrome
```

Tests and analysis:

```bash
flutter test
flutter analyze
```

## Architecture and scalability

The app is feature-first with pragmatic Clean Architecture:

`View → Cubit → Repository → (Dio | Hive CE)`

- `lib/features/pokedex/` owns the Pokédex feature.
- `lib/core/` and `lib/routing/` stay independent of feature UI.
- The repository is the only read path. Cubits never import Dio, Hive, or JSON maps.
- DTOs stay at the data boundary. Domain entities reach Cubit and UI.

This scales to a real product because a new feature can copy the same folder shape without rewriting networking or cache. Web uses the same Dart layers; only Hive's storage backend changes.

## Timebox trade-offs

- Infinite scroll instead of classic numbered pages.
- Detail shows identity, artwork, types, abilities, stats, height, weight, and base experience. Moves and game indices are ignored.
- Manual constructor injection instead of get_it.
- Hive CE JSON cache instead of Drift, to keep Web setup small.
- No search, filters, or favorites.

## UI → state → data

1. The view sends intents such as `loadInitial`, `loadMore`, or opening `/pokemon/:id`.
2. Cubit emits a sealed state: loading, empty, failure, or ready.
3. Cubit asks the repository.
4. The repository fetches PokéAPI through Dio, maps DTOs to entities, and writes Hive.
5. If the network fails, the repository reads the cache.

The view never talks to Dio or Hive. Routing identity lives in the path (`/pokemon/:id`), so a refresh or deep link can rebuild the detail screen.

## Offline and cache

What is stored:

- Mapped list pages keyed by offset.
- Mapped detail entities keyed by Pokémon id.
- Cache schema version `1`.

Versioning: on startup, a schema mismatch clears the box.

Conflicts: if the request succeeds, remote data replaces the cache. There is no merge. If the request fails, the cached value is shown. If there is no cache, the UI shows an error with Retry.

## Flutter Web

- `go_router` keeps list and detail on real URLs.
- LayoutBuilder chooses a compact list or a wide list-detail split at 840 px.
- Grid column count comes from available width, so landscape and resized windows work.
- On mobile and desktop, images decode with a bounded `cacheWidth`. Flutter Web ignores that decode hint; the layout still reserves the slot size.
- Hive CE works in the browser through `hive_ce_flutter`.

Limits: PokéAPI and sprite hosts must stay reachable from the browser, and a first visit still needs network before anything can be cached. Hover and keyboard focus follow Material defaults; a later pass can add explicit shortcuts.

## Clean code

1. Dependencies point inward. `lib/features/pokedex/presentation/pages/pokedex_page.dart` imports Cubit and `PokemonSummary` only. `PokedexCubit` depends on `PokemonRepository`. Dio, Hive, and JSON maps stay in `data/` and are composed once in `lib/bootstrap.dart`.
2. Recoverable failures are values. `PokemonRepository` returns `Result<PokemonPage, PokedexFailure>` and `Result<PokemonDetail, PokedexFailure>`. The Cubit switches `Ok` / `Err` and emits `failure.code`. `ErrorView` maps that code in `messageForFailure`; widgets never catch Dio or Hive exceptions.
3. Each screen renders one sealed state. `PokedexListPane` switches `PokedexLoading` / `PokedexEmpty` / `PokedexFailureState` / `PokedexReady`. `PokemonDetailView` does the same with `PokemonDetailState`. Pagination keeps `PokedexReady` and only sets `isLoadingMore`, so the current items stay on screen.

## Testing

Covered:

- DTO mapping for list ids, sprite URLs, and trimmed detail fields.
- Repository: remote success writes cache, list and detail remote failure read cache, empty cache fails.
- Cubit: first page, infinite scroll, empty, failure, list and detail offline fallback, detail load.
- Widget: loading, empty, error with retry, content, open detail, wide list-detail split, compact landscape, wide landscape, cached list and detail when the remote request fails.

Next tests, in order:

1. Hive schema mismatch clears old cache.
2. Integration test against a local fake server.

## Git

Conventional Commits. Each commit is one reviewable behavior and includes the tests for that behavior. The message names the outcome, not the file list.

The commit series:

1. `chore: scaffold Flutter app and add Dio, Cubit, go_router, and Hive CE`  
   Base project, closed-stack dependencies, and the Android INTERNET permission.
2. `feat(pokedex): map PokéAPI list and detail payloads to domain entities`  
   List and detail DTOs, id parsed from `results[].url`, sprite built from that id, and mapping tests.
3. `feat(pokedex): cache mapped pages and details and fall back offline`  
   Dio, Hive CE, schema version 1, repository that prefers remote and falls back to cache, and tests for success, fallback, and cache miss.
4. `feat(pokedex): load the Pokédex list and detail through Cubits`  
   `PokedexCubit` and `PokemonDetailCubit`, sealed states, pagination, and tests for load, empty, failure, and offline.
5. `feat(pokedex): add list, detail, responsive layouts, and /pokemon/:id routing`  
   List, detail, 840 px split, landscape, `go_router`, and widget tests for states, navigation, and cache.
6. `docs: add run instructions and assignment answers`  
   README with mobile/web run steps and the assignment questions.

A reviewer can read data, state, and UI separately, and revert one slice without undoing the rest.

## Left out

1. Search by name or id — filter cached pages locally first; if there is no match, call `GET /pokemon/{name|id}` and open detail.
2. Favorites — persist ids in Hive and add a favorites Cubit; list and detail read that set to mark and filter.
3. Type filters — filter the in-memory list first; later use `GET /type/{name}` so filtering is not limited to loaded pages.
4. Pull-to-refresh — Cubit reloads `offset=0`, replaces cache when remote succeeds, and keeps current items on screen while loading.
5. Evolution chain on detail — `GET /pokemon-species/{id}` then `GET /evolution-chain/{id}`, mapping only names and ids.
