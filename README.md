# Crypto Research App

A mini CoinGecko-style crypto market research app built with **Flutter**, backed by a lightweight **Cloudflare Worker** (JavaScript) that proxies and caches the **CoinGecko API**.

Browse the market, search, sort and filter coins, open a coin for details and an interactive price chart, see global market statistics, and keep a watchlist. Light and dark themes are supported.

> Market data is provided by **[CoinGecko](https://www.coingecko.com)** ("Powered by CoinGecko").

**Live backend:** `https://crypto-research-api.saran-dev-apps.workers.dev` (try `/coins?per_page=3`)

**Demo video:** [Watch the 4-minute demo on YouTube](https://youtu.be/oEH9nRwAM_Q)

## Screenshots

| Markets | Coin detail | Watchlist | Market stats | Light mode | Sort |
|---|---|---|---|---|---|
| <img src="frontend/assets/screenshots/markets.jpg" width="170"> | <img src="frontend/assets/screenshots/detail.jpg" width="170"> | <img src="frontend/assets/screenshots/watchlist.jpg" width="170"> | <img src="frontend/assets/screenshots/stats.jpg" width="170"> | <img src="frontend/assets/screenshots/light.jpg" width="170"> | <img src="frontend/assets/screenshots/sort.jpg" width="170">

## Project structure

| Folder | What it is |
|---|---|
| `backend/` | Cloudflare Worker (JavaScript). Hides the API key, caches responses, reshapes the JSON. |
| `frontend/` | Flutter app. The Dart package name is `crypto_research_app`, which is why imports read `package:crypto_research_app/...`. |

## Features

- [x] **Coin list** with live price, 24h change, market cap rank and logos
- [x] **Search** (name or symbol), **sorting** (market cap, price, 24h change, volume) and **filtering** (all, gainers, losers)
- [x] **Infinite scroll** pagination, 100 coins per page, up to the top 1,000 coins
- [x] **Coin detail**: price, market cap, volume, 24h high / low, supply (circulating, total, max), all-time high, 24h / 7d / 30d change, description
- [x] **Interactive price chart** (touch to inspect price and time) with 1D / 7D / 30D / 90D / 1Y ranges
- [x] **Market statistics**: global market cap, 24h volume, BTC / ETH dominance, trending coins, top gainers and losers
- [x] **Watchlist** saved on the device, with a star toggle on the list, trending, detail and watchlist screens
- [x] **Loading, error and empty states** on every screen (shimmer skeletons, retry buttons, pull to refresh)
- [x] **Light / dark theme** switch, remembered between launches

### Requirements checklist

| Requirement | Where it is implemented |
|---|---|
| Screens: coin list, coin details, market statistics, watchlist | `feature/market`, `feature/coin_detail`, `feature/market_stats`, `feature/watchlist` |
| Crypto REST API with price, volume, market cap, supply | CoinGecko API through the Worker. Supply is on the detail screen. |
| Search, filtering, sorting | Controls on the Markets tab (`CoinListBloc`) |
| Watchlist | Hive storage + shared `WatchlistCubit`, Watchlist tab |
| Interactive price chart | `fl_chart` line chart with touch tooltip and range selector |
| API loading, error and empty states | `LoadingList`, `ErrorView`, `EmptyView` in `core/common_widget` |
| Simple backend | Cloudflare Worker in `backend/` |
| Light / dark mode switch | `ThemeCubit` + `AppTheme`, toggle in every app bar |

## Architecture

The app follows **Clean Architecture** with a feature-first layout and **BLoC** for state management.

```
frontend/lib/
  core/
    config/            app configuration (backend URL)
    network/           Dio client and error mapping
    failure/           shared failure types (network, rate limit, not found, ...)
    dependencies/      GetIt setup
    theme/             light and dark themes, ThemeCubit
    router/            GoRouter, bottom navigation shell
    utils/             formatters (price, market cap, percentages), SectionState
    common_widget/     shared UI (loading, error, empty views, theme toggle)
  feature/
    market/            coin list, search, sort, filter, pagination
    coin_detail/       coin info, supply, interactive price chart
    market_stats/      global stats, trending, top gainers and losers
    watchlist/         watchlist stored locally with Hive
      (each feature)
        data/          model, datasource, repository implementation
        domain/        entity, repository (abstract), use cases
        presentation/  bloc, pages, widgets
```

Data flow:

```
Bloc -> UseCase -> Repository (abstract) <- RepositoryImpl -> RemoteDataSource -> Dio -> Worker -> CoinGecko
```

- **Domain** is plain Dart and knows nothing about Dio, JSON or Flutter.
- **Data** implements the domain contracts and converts JSON models to entities.
- **Presentation** only talks to use cases through a Bloc.
- Every expected error is converted to an `AppFailure` so screens can show a clear message.
- Screens that load several things (coin detail, market stats) keep **independent sections**, so one failing request doesn't break the whole screen.

### Tech stack

| Package | Purpose |
|---|---|
| `flutter_bloc`, `equatable` | State management |
| `get_it` | Dependency injection |
| `dio` | HTTP client |
| `go_router` | Navigation (bottom tabs and detail route) |
| `hive`, `hive_flutter` | Local storage (watchlist, theme) |
| `fl_chart` | Interactive price chart |
| `cached_network_image` | Cached coin logos |
| `shimmer` | Loading skeletons |
| `material_ui` | Material widgets (standalone package) |

## Backend

A single Cloudflare Worker (`backend/src/index.js`) sits between the app and CoinGecko.

Why it exists:
- The CoinGecko API key stays on the server, never inside the mobile app.
- Responses are cached in memory (60 s for lists and global stats, 2 min for details, 5 min for charts, search and trending) to stay inside the free rate limit.
- It returns only the fields the app needs, with clean names.
- It validates input (sort order, chart range, coin id format) before building the upstream URL.

### API routes

| Route | Description |
|---|---|
| `GET /health` | Health check |
| `GET /global` | Global market cap, 24h volume, BTC / ETH dominance |
| `GET /coins?page=1&per_page=100&order=market_cap_desc` | Coin list. `order`: `market_cap_desc`, `market_cap_asc`, `volume_desc`, `volume_asc` |
| `GET /coins?ids=bitcoin,ethereum` | Same route, filtered by ids (used by the watchlist) |
| `GET /coins/:id` | Coin detail: supply, ATH, 24h / 7d / 30d change |
| `GET /coins/:id/chart?days=7` | Price history. `days`: `1`, `7`, `30`, `90`, `365` |
| `GET /trending` | Trending coins (most searched in the last 24 hours) |
| `GET /search?q=sol` | Search coins by name or symbol |

Errors are returned as JSON: `{ "error": "rate_limited" }` (429), `{ "error": "not_found" }` (404), `{ "error": "upstream_error" }` (502), `{ "error": "bad_request" }` (400).

Sorting by price or 24h change, the gainers / losers filter and the search box are done inside the app on the coins loaded so far, because the API only sorts by market cap and volume.

## Getting started

### Prerequisites

- Flutter SDK (a version that includes `material_ui`, Flutter 3.47 or newer)
- Node.js 18 or newer
- A free CoinGecko **Demo** API key (https://www.coingecko.com/en/api)

### 1. Run the backend

```bash
cd backend
npm install
```

Create `backend/.dev.vars` (this file is git-ignored):

```
COINGECKO_API_KEY=CG-your-key-here
```

Then start it:

```bash
npm run dev
```

The API is now available at `http://localhost:8787`. Try `http://localhost:8787/coins?per_page=3`.

To deploy your own copy:

```bash
npx wrangler login
npx wrangler secret put COINGECKO_API_KEY
npm run deploy
```

### 2. Run the Flutter app

```bash
cd frontend
flutter pub get
```

Set the backend URL in `frontend/lib/core/config/app_config.dart`:

- Deployed Worker: `https://crypto-research-api.saran-dev-apps.workers.dev`
- Local backend on the Android emulator: `http://10.0.2.2:8787`
- Local backend on the iOS simulator: `http://localhost:8787`

Then run:

```bash
flutter run
```

To run the unit tests:

```bash
flutter test
```

To build an Android APK:

```bash
flutter build apk --release
```

The file is created at `frontend/build/app/outputs/flutter-apk/app-release.apk`.

## Design decisions

- **Backend proxy instead of calling CoinGecko directly:** protects the API key, centralizes caching and keeps the app's models simple.
- **Client-side sort, filter and search:** the API can only sort by market cap and volume, and the free plan has a small rate limit. Working on the loaded list is instant and costs no extra requests.
- **Paginated list capped at 1,000 coins:** 100 per page, loaded on scroll. The cap protects the API quota and keeps search and sort fast. The stop is by page count, so de-duplicated pages can't overshoot it.
- **Watchlist stored locally with Hive:** instant, works offline, and needs no accounts or database. The watchlist screen reuses the coin list route with `ids=`.
- **One shared `WatchlistCubit`:** the star on every screen reads the same state, so they always agree.
- **Independent sections per screen:** coin detail and market stats track each request separately (`SectionState`), so a failed chart or trending request doesn't hide the rest.
- **One shared `core/failure`:** every feature needs the same error types, so they are defined once.
- **Safe JSON parsing:** numbers are read as `num` and converted with `toDouble()`, because the API can return `1` or `1.5` for the same field.
- **In-memory cache in the Worker:** simple and effective for a demo. It resets when the Worker restarts.

## Trade-offs & future improvements

### Current scope & API trade-offs
- **Free-tier API rate limits:** Built against the CoinGecko Demo plan; response caching in the Cloudflare Worker reduces upstream calls, though heavy bursts may still trigger a rate-limit state.
- **Per-isolate Worker cache:** The Worker uses fast in-memory caching per edge isolate. Upgrading to Cloudflare KV or the Cache API would share cached responses globally across isolates.
- **Scoped search, sort, and pagination:** Markets paginate up to the top 1,000 coins, and search/sort/filter operate instantaneously on loaded coins to stay within free-tier rate limits. Wiring the existing backend `/search` endpoint would extend search across all coins.

### Future improvements
- **Offline market snapshot:** Cache the last fetched market list and global stats locally with Hive for full offline browsing.
- **Global search integration:** Connect the Markets search bar directly to the Worker's `/search` route for querying coins beyond the loaded pages.
- **Extended product features:** Price alerts, portfolio tracking, and crypto news feeds.

## Attribution

Market data by [CoinGecko](https://www.coingecko.com).
