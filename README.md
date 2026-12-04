# Crypto Research App

A mini CoinGecko-style crypto market research app built with **Flutter**, backed by a lightweight **Cloudflare Worker** (JavaScript) that proxies and caches the **CoinGecko API**.

Browse the market, search and sort coins, open a coin for details and an interactive price chart, see global market statistics, and keep a watchlist. Light and dark themes are supported.

> Market data is provided by **[CoinGecko](https://www.coingecko.com)** ("Powered by CoinGecko").

## Project structure

| Folder | What it is |
|---|---|
| `backend/` | Cloudflare Worker (Node.js). Hides the API key, caches responses, reshapes the JSON. |
| `frontend/` | Flutter app. The Dart package name is `crypto_research_app`, which is why imports read `package:crypto_research_app/...`. |

## Features

- [x] Backend with cached routes: global stats, coin list, coin detail, price chart, search
- [x] Light / dark theme switch (saved on the device)
- [x] Coin list data layer (domain + data)
- [ ] Coin list screen with sorting, filtering and search
- [ ] Coin detail screen (price, volume, market cap, supply, ATH, 24h / 7d / 30d change)
- [ ] Interactive price chart (1D / 7D / 30D / 90D / 1Y)
- [ ] Market statistics screen (global market cap, volume, BTC dominance)
- [ ] Watchlist (saved on the device)
- [ ] Loading, error and empty states on every screen

Tick the boxes above as each feature is finished.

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
    router/            GoRouter
    utils/             formatters (price, market cap, percentages)
    common_widget/     shared UI (loading, error, empty views, coin tile)
  feature/
    market/            coin list, search, sort, filter, global stats
    coin_detail/       coin info, supply, price chart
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

### Tech stack

| Package | Purpose |
|---|---|
| `flutter_bloc`, `equatable` | State management |
| `get_it` | Dependency injection |
| `dio` | HTTP client |
| `go_router` | Navigation |
| `hive`, `hive_flutter` | Local storage (watchlist, theme) |
| `fl_chart` | Interactive price chart |
| `cached_network_image` | Cached coin logos |
| `shimmer` | Loading skeletons |
| `material_ui` | Material widgets (standalone package) |

## Backend

A single Cloudflare Worker (`backend/src/index.js`) sits between the app and CoinGecko.

Why it exists:
- The CoinGecko API key stays on the server, never inside the mobile app.
- Responses are cached in memory (60 s for lists and global stats, 2 min for details, 5 min for charts) to stay inside the free rate limit.
- It returns only the fields the app needs, with clean names.
- It validates input (sort order, chart range, coin id format) before building the upstream URL.

### API routes

| Route | Description |
|---|---|
| `GET /health` | Health check |
| `GET /global` | Global market cap, 24h volume, BTC / ETH dominance |
| `GET /coins?page=1&per_page=50&order=market_cap_desc` | Coin list. `order`: `market_cap_desc`, `market_cap_asc`, `volume_desc`, `volume_asc` |
| `GET /coins?ids=bitcoin,ethereum` | Same route, filtered by ids (used by the watchlist) |
| `GET /coins/:id` | Coin detail: supply, ATH, 24h / 7d / 30d change |
| `GET /coins/:id/chart?days=7` | Price history. `days`: `1`, `7`, `30`, `90`, `365` |
| `GET /search?q=sol` | Search coins by name or symbol |

Errors are returned as JSON: `{ "error": "rate_limited" }` (429), `{ "error": "not_found" }` (404), `{ "error": "upstream_error" }` (502), `{ "error": "bad_request" }` (400).

Sorting by price or 24h change, and the gainers / losers filter, are done inside the app on the loaded list, because the API only sorts by market cap and volume.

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

- Deployed Worker: `https://crypto-research-api.<your-subdomain>.workers.dev`
- Local backend on the Android emulator: `http://10.0.2.2:8787`
- Local backend on the iOS simulator: `http://localhost:8787`

Then run:

```bash
flutter run
```

## Design decisions

- **Backend proxy instead of calling CoinGecko directly:** protects the API key, centralizes caching and keeps the app's models simple.
- **Watchlist stored locally with Hive:** instant, works offline, and needs no accounts or database. The watchlist screen reuses the coin list route with `ids=`.
- **One shared `core/failure`:** market, detail and watchlist all need the same error types, so they are defined once.
- **Safe JSON parsing:** numbers are read as `num` and converted with `toDouble()`, because the API can return `1` or `1.5` for the same field.
- **In-memory cache in the Worker:** simple and effective for a demo. It resets when the Worker restarts.

## Known limitations and future improvements

- The Worker cache is per instance. Cloudflare KV or the Cache API would make it shared and persistent.
- The free Demo plan has rate limits, so very heavy use can return a "Too many requests" message.
- Possible additions: price alerts, news, NFTs, portfolio tracking, pagination controls and offline caching of the last market snapshot.

## Attribution

Market data by [CoinGecko](https://www.coingecko.com).
