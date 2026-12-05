/**
 * =============================================================================
 *  Crypto Research API  -  backend/src/index.js
 * =============================================================================
 *
 *  WHAT THIS FILE IS
 *  A single Cloudflare Worker that sits between the Flutter app (frontend/)
 *  and the CoinGecko public API. The app NEVER talks to CoinGecko directly;
 *  it only talks to this Worker.
 *
 *  Request flow:
 *
 *    Flutter app (Dio)  -->  this Worker  -->  CoinGecko API
 *                       <--  (cache + reshape)  <--
 *
 *  WHY IT EXISTS
 *  1. SECURITY   : The CoinGecko API key lives in the Worker secret
 *                  (env.COINGECKO_API_KEY), so it is never shipped inside the
 *                  mobile app where it could be extracted.
 *  2. CACHING    : Responses are cached in memory for a short time so we stay
 *                  inside CoinGecko's free-plan rate limit.
 *  3. CLEAN JSON : CoinGecko returns huge payloads with snake_case names.
 *                  We keep only the fields the app uses and rename them to
 *                  camelCase (these names must match the Dart models in
 *                  frontend/lib/feature/<feature>/data/model/).
 *  4. VALIDATION : Input (sort order, chart range, coin id, search text) is
 *                  checked before an upstream URL is built, so users cannot
 *                  inject arbitrary paths/params into the CoinGecko request.
 *
 *  ROUTES (all GET, all return JSON)
 *    /health                      -> { ok: true }
 *    /global                      -> global market stats
 *    /coins?page&per_page&order   -> paginated coin list (market data)
 *    /coins?ids=a,b,c             -> same route, filtered by ids (watchlist)
 *    /coins/:id                   -> single coin detail
 *    /coins/:id/chart?days=7      -> price history for the chart
 *    /trending                    -> trending coins (last 24h searches)
 *    /search?q=sol                -> search coins by name/symbol
 *
 *  ERROR FORMAT
 *    { "error": "<code>" } with a matching HTTP status:
 *      bad_request (400), not_found (404), method_not_allowed (405),
 *      rate_limited (429), upstream_error (502), upstream_unreachable (502)
 *    The Flutter app maps these codes to AppFailure types
 *    (see frontend/lib/core/network and core/failure).
 *
 *  RUNNING / DEPLOYING
 *    Local : `npm run dev`   (needs backend/.dev.vars with COINGECKO_API_KEY)
 *    Deploy: `npm run deploy` (set secret once: `wrangler secret put COINGECKO_API_KEY`)
 * =============================================================================
 */

/** Base URL of the CoinGecko REST API (v3). Every upstream path is appended to this. */
const COINGECKO = "https://api.coingecko.com/api/v3";

/**
 * In-memory response cache.
 *
 * Shape:  key (upstream path + query string) -> { expires, body }
 *   - expires : timestamp in ms after which the entry is stale
 *   - body    : the ALREADY RESHAPED JSON object (not the raw CoinGecko one)
 *
 * LIMITATION: This Map lives inside one Worker instance (isolate). It is NOT
 * shared between instances and it is wiped whenever the Worker restarts or is
 * redeployed. That is fine for a demo; for production use Cloudflare KV or the
 * Cache API to make it shared and persistent.
 */
const cache = new Map();

/**
 * CORS headers added to every response so browsers (e.g. Flutter web) are
 * allowed to call this API from any origin. Only GET and the OPTIONS preflight
 * are permitted. (`x-app-token` is allowed in case a client token is added
 * later; it is not checked anywhere in this file right now.)
 */
const CORS_HEADERS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, x-app-token",
};

/**
 * Builds a JSON HTTP response with the correct content type and CORS headers.
 * Every response in this Worker (success AND error) goes through this helper,
 * so the format stays consistent.
 *
 * @param {object|Array} body   Any JSON-serialisable value.
 * @param {number} [status=200] HTTP status code.
 * @returns {Response}
 */
function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      "Content-Type": "application/json",
      ...CORS_HEADERS,
    },
  });
}

/**
 * Core helper used by every data route: "cache, else fetch from CoinGecko,
 * else return a clean error".
 *
 * Steps:
 *   1. If a fresh cached copy exists for `path`, return it immediately
 *      (no upstream call, no rate-limit cost).
 *   2. Otherwise call CoinGecko with the secret API key.
 *   3. Translate upstream failures into our own error codes.
 *   4. On success, reshape the JSON with `shape`, cache it and return it.
 *
 * Note: only successful responses are cached. Errors are never cached, so a
 * temporary failure (e.g. a 429) can recover on the next request.
 *
 * @param {string} path        CoinGecko path + query, e.g. "/coins/markets?vs_currency=usd...".
 *                             Also used as the cache key.
 * @param {object} env         Worker environment; env.COINGECKO_API_KEY is the secret key.
 * @param {number} ttlSeconds  How long (in seconds) the shaped result stays cached.
 * @param {(raw: any) => any} shape  Function that converts the raw CoinGecko JSON into
 *                             the smaller app-friendly JSON (see the shape* functions below).
 * @returns {Promise<Response>}
 */
async function getCached(path, env, ttlSeconds, shape) {
  // 1) Serve from cache if the entry exists and has not expired yet.
  const hit = cache.get(path);
  if (hit && hit.expires > Date.now()) return json(hit.body);

  // 2) Cache miss: call CoinGecko. The Demo API key is sent as a header.
  let upstream;
  try {
    upstream = await fetch(COINGECKO + path, {
      headers: { "x-cg-demo-api-key": env.COINGECKO_API_KEY },
    });
  } catch {
    // Network-level failure (DNS, timeout, CoinGecko down). No HTTP response at all.
    return json({ error: "upstream_unreachable" }, 502);
  }

  // 3) Map upstream HTTP status codes to our own error codes.
  if (upstream.status === 429) return json({ error: "rate_limited" }, 429); // too many requests
  if (upstream.status === 404) return json({ error: "not_found" }, 404); // e.g. unknown coin id
  if (!upstream.ok) return json({ error: "upstream_error" }, 502); // any other non-2xx

  // 4) Success: reshape, store in cache, respond.
  const body = shape(await upstream.json());

  // Simple memory protection: if the cache grows past 200 entries, wipe it all.
  // (Crude but cheap; avoids unbounded growth inside the Worker.)
  if (cache.size > 200) cache.clear();

  cache.set(path, { expires: Date.now() + ttlSeconds * 1000, body });
  return json(body);
}

/**
 * Shape for GET /global.
 * Keeps only the global market statistics shown on the Market Stats screen.
 * Raw CoinGecko response is { data: { ... } }.
 *
 * @param {object} raw  Raw CoinGecko /global response.
 * @returns {object} {
 *   totalMarketCap     : total crypto market cap in USD,
 *   totalVolume24h     : total trading volume in the last 24h (USD),
 *   marketCapChange24h : % change of total market cap in 24h,
 *   btcDominance       : Bitcoin share of total market cap (%),
 *   ethDominance       : Ethereum share of total market cap (%),
 *   activeCoins        : number of active cryptocurrencies,
 *   markets            : number of exchanges/markets,
 *   updatedAt          : Unix timestamp (seconds) of the data
 * }
 */
function shapeGlobal(raw) {
  const d = raw.data;
  return {
    totalMarketCap: d.total_market_cap.usd,
    totalVolume24h: d.total_volume.usd,
    marketCapChange24h: d.market_cap_change_percentage_24h_usd,
    btcDominance: d.market_cap_percentage.btc,
    ethDominance: d.market_cap_percentage.eth,
    activeCoins: d.active_cryptocurrencies,
    markets: d.markets,
    updatedAt: d.updated_at,
  };
}

// ---------- helpers ----------

/**
 * Safely parses a query-string value into an integer and forces it into a
 * allowed range. Used to validate `per_page` and `page` so a user can't ask
 * for something huge or negative.
 *
 * Examples:
 *   clampInt("500", 1, 100, 50)  -> 100  (above max, clamped)
 *   clampInt("abc", 1, 100, 50)  -> 50   (not a number, fallback)
 *   clampInt(null,  1, 100, 50)  -> 50   (missing, fallback)
 *
 * @param {string|null} value  Raw value from the URL (may be null).
 * @param {number} min         Smallest allowed value.
 * @param {number} max         Largest allowed value.
 * @param {number} fallback    Value returned when `value` is not a valid number.
 * @returns {number}
 */
function clampInt(value, min, max, fallback) {
  const n = parseInt(value, 10);
  if (Number.isNaN(n)) return fallback;
  return Math.min(max, Math.max(min, n));
}

// ---------- shapes ----------
// Each shape* function converts a raw CoinGecko response into the small JSON
// the Flutter app expects. If the app's models change, update these too.

/**
 * Shape for GET /coins (market list and watchlist).
 * Raw input is an array of coin objects from CoinGecko's /coins/markets.
 *
 * @param {Array<object>} raw
 * @returns {Array<object>} list of {
 *   id, symbol, name, image (logo URL), currentPrice (USD), marketCap,
 *   marketCapRank, totalVolume, priceChange24h (% over 24h)
 * }
 */
function shapeCoins(raw) {
  return raw.map((c) => ({
    id: c.id,
    symbol: c.symbol,
    name: c.name,
    image: c.image,
    currentPrice: c.current_price,
    marketCap: c.market_cap,
    marketCapRank: c.market_cap_rank,
    totalVolume: c.total_volume,
    priceChange24h: c.price_change_percentage_24h,
  }));
}

/**
 * Shape for GET /coins/:id (Coin Detail screen).
 * Flattens the deeply nested CoinGecko detail object (all prices are in USD).
 *
 * Notes:
 *  - description is trimmed to 600 characters to keep the payload small.
 *  - homepage is the first listed website, or null if there is none.
 *  - totalSupply / maxSupply can be null (e.g. coins with unlimited supply).
 *
 * @param {object} c  Raw CoinGecko coin object.
 * @returns {object} Flat coin detail (price, market cap, volume, 24h high/low,
 *   supply figures, all-time high, and 24h / 7d / 30d % price changes).
 */
function shapeDetail(c) {
  const m = c.market_data; // CoinGecko groups all market numbers under market_data
  return {
    id: c.id,
    symbol: c.symbol,
    name: c.name,
    image: c.image.large,
    marketCapRank: c.market_cap_rank,
    description: (c.description.en || "").slice(0, 600),
    homepage: c.links.homepage[0] || null,
    currentPrice: m.current_price.usd,
    marketCap: m.market_cap.usd,
    totalVolume: m.total_volume.usd,
    high24h: m.high_24h.usd,
    low24h: m.low_24h.usd,
    circulatingSupply: m.circulating_supply,
    totalSupply: m.total_supply,
    maxSupply: m.max_supply,
    ath: m.ath.usd, // all-time high price
    athChangePercent: m.ath_change_percentage.usd, // how far current price is from ATH (%)
    priceChange24h: m.price_change_percentage_24h,
    priceChange7d: m.price_change_percentage_7d,
    priceChange30d: m.price_change_percentage_30d,
  };
}

/**
 * Shape for GET /search.
 * Returns at most the first 20 matching coins (CoinGecko can return many more).
 *
 * @param {object} raw  Raw CoinGecko /search response ({ coins: [...] }).
 * @returns {Array<object>} list of { id, name, symbol, marketCapRank, thumb (small logo URL) }
 */
function shapeSearch(raw) {
  return raw.coins.slice(0, 20).map((c) => ({
    id: c.id,
    name: c.name,
    symbol: c.symbol,
    marketCapRank: c.market_cap_rank,
    thumb: c.thumb,
  }));
}

/**
 * Shape for GET /coins/:id/chart.
 * Keeps only the price series used by the fl_chart line chart on the app.
 *
 * @param {object} raw  Raw CoinGecko market_chart response.
 * @returns {{prices: Array<[number, number]>}} prices as [[timestampMs, price], ...]
 */
function shapeChart(raw) {
  return { prices: raw.prices }; // [[timestampMs, price], ...]
}

// ---------- route handlers ----------

/**
 * Whitelist of allowed values for the `order` query param on /coins.
 * Anything not in this list falls back to "market_cap_desc".
 * (Sorting by price or 24h change is NOT supported by the API; the app does
 * that itself on the coins already loaded.)
 */
const ORDERS = [
  "market_cap_desc",
  "market_cap_asc",
  "volume_desc",
  "volume_asc",
];

/**
 * Whitelist of allowed chart ranges (number of days) for /coins/:id/chart.
 * Matches the 1D / 7D / 30D / 90D / 1Y buttons in the app. Strings because
 * query-string values are always strings.
 */
const DAYS = ["1", "7", "30", "90", "365"];

/**
 * Handler for GET /coins.
 * Returns a page of coins with market data. Used by BOTH the Markets tab
 * (paginated) and the Watchlist tab (same route with `ids=`).
 *
 * Query params (all optional):
 *   order    : one of ORDERS (default market_cap_desc)
 *   per_page : 1-100 (default 50; the app asks for 100)
 *   page     : 1-1000 (default 1)
 *   ids      : comma-separated coin ids, e.g. "bitcoin,ethereum".
 *              Only lowercase letters, digits, commas and hyphens are allowed;
 *              anything else returns 400 bad_request. This protects the
 *              upstream URL from injection.
 *
 * Cache TTL: 60 seconds.
 *
 * @param {URLSearchParams} params  Query string of the incoming request.
 * @param {object} env              Worker environment (secrets).
 * @returns {Promise<Response>|Response}
 */
function listCoins(params, env) {
  // Use the requested sort order only if it is whitelisted.
  const order = ORDERS.includes(params.get("order"))
    ? params.get("order")
    : "market_cap_desc";
  const perPage = clampInt(params.get("per_page"), 1, 100, 50);
  const page = clampInt(params.get("page"), 1, 1000, 1);
  let query = `vs_currency=usd&order=${order}&per_page=${perPage}&page=${page}`;

  // Optional filter by ids (used by the watchlist to load saved coins).
  const ids = params.get("ids");
  if (ids) {
    if (!/^[a-z0-9,-]+$/.test(ids)) return json({ error: "bad_request" }, 400);
    query += `&ids=${ids}`;
  }
  return getCached(`/coins/markets?${query}`, env, 60, shapeCoins);
}

/**
 * Handler for GET /coins/:id.
 * Returns detailed info for one coin. The extra query flags switch OFF the
 * heavy parts of the CoinGecko response (translations, tickers, community and
 * developer data, sparkline) because the app does not need them.
 *
 * Cache TTL: 120 seconds (2 minutes).
 *
 * @param {string} id   Coin id (already validated by the route regex in fetch()).
 * @param {object} env  Worker environment (secrets).
 * @returns {Promise<Response>}
 */
function coinDetail(id, env) {
  const query =
    "localization=false&tickers=false&community_data=false&developer_data=false&sparkline=false";
  return getCached(`/coins/${id}?${query}`, env, 120, shapeDetail);
}

/**
 * Handler for GET /coins/:id/chart?days=7.
 * Returns the price history used by the interactive chart.
 *
 * `days` must be one of DAYS, otherwise it defaults to "7".
 * Cache TTL: 60 s for the 1-day chart (changes quickly), 300 s (5 min) for
 * longer ranges (changes slowly).
 *
 * @param {string} id               Coin id (already validated by the route regex).
 * @param {URLSearchParams} params  Query string of the incoming request.
 * @param {object} env              Worker environment (secrets).
 * @returns {Promise<Response>}
 */
function coinChart(id, params, env) {
  const days = DAYS.includes(params.get("days")) ? params.get("days") : "7";
  const ttl = days === "1" ? 60 : 300;
  return getCached(
    `/coins/${id}/market_chart?vs_currency=usd&days=${days}`,
    env,
    ttl,
    shapeChart,
  );
}

/**
 * Handler for GET /search?q=sol.
 * Searches all CoinGecko coins by name or symbol.
 *
 * The search text is trimmed and cut to 50 characters, then URL-encoded before
 * it is placed in the upstream URL. An empty query returns 400 bad_request.
 * Cache TTL: 300 seconds (5 minutes).
 *
 * NOTE: The app's search box currently filters the already-loaded coins on the
 * device, so this route is available but not wired into the UI yet (listed as a
 * future improvement in the README).
 *
 * @param {URLSearchParams} params  Query string of the incoming request.
 * @param {object} env              Worker environment (secrets).
 * @returns {Promise<Response>|Response}
 */
function searchCoins(params, env) {
  const q = (params.get("q") || "").trim().slice(0, 50);
  if (!q) return json({ error: "bad_request" }, 400);
  return getCached(
    `/search?query=${encodeURIComponent(q)}`,
    env,
    300,
    shapeSearch,
  );
}

/**
 * Converts a value to a finite number, or null when that is not possible.
 * Needed for the trending endpoint, where CoinGecko sometimes sends prices as
 * strings, null, or leaves them out entirely.
 *
 * Examples: toNumber("1.5") -> 1.5, toNumber(undefined) -> null, toNumber("abc") -> null
 *
 * @param {any} v
 * @returns {number|null}
 */
function toNumber(v) {
  if (v === null || v === undefined) return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

/**
 * Shape for GET /trending (Trending section on the Market Stats screen).
 * Raw input is { coins: [{ item: {...} }, ...] }, so each entry is unwrapped
 * from its `item` field. `price` and `priceChange24h` may be null when
 * CoinGecko doesn't provide them, so the app must handle null.
 *
 * @param {object} raw  Raw CoinGecko /search/trending response.
 * @returns {Array<object>} list of {
 *   id, name, symbol, image, marketCapRank (or null), price (or null),
 *   priceChange24h (or null)
 * }
 */
function shapeTrending(raw) {
  return (raw.coins || []).map(({ item }) => ({
    id: item.id,
    name: item.name,
    symbol: item.symbol,
    image: item.small || item.thumb || "", // prefer the small logo, fall back to the thumbnail
    marketCapRank: item.market_cap_rank ?? null,
    price: toNumber(item.data?.price),
    priceChange24h: toNumber(item.data?.price_change_percentage_24h?.usd),
  }));
}

/**
 * Worker entry point. Cloudflare calls `fetch` for EVERY incoming HTTP request.
 * This function is a small router: it checks the method, then matches the URL
 * path against the known routes and delegates to the right handler.
 *
 * Order of checks:
 *   1. OPTIONS  -> CORS preflight, answered with 204 and no body.
 *   2. non-GET  -> 405 method_not_allowed (this API is read-only).
 *   3. Exact paths: /health, /global, /trending, /coins, /search.
 *   4. Regex paths: /coins/:id/chart first, then /coins/:id
 *      (the chart route must be checked first because it is the more specific one).
 *      The id regex only allows lowercase letters, digits and hyphens, which
 *      blocks path tricks such as "../" or encoded characters.
 *   5. Anything else -> 404 not_found.
 *
 * @param {Request} request  The incoming HTTP request.
 * @param {object} env       Bindings/secrets configured in Cloudflare
 *                           (here: COINGECKO_API_KEY).
 * @returns {Promise<Response>}
 */
export default {
  async fetch(request, env) {
    // CORS preflight request sent by browsers before the real call.
    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }
    // Read-only API: reject POST, PUT, DELETE, etc.
    if (request.method !== "GET")
      return json({ error: "method_not_allowed" }, 405);
    const { pathname, searchParams } = new URL(request.url);

    // ----- Fixed routes -----
    if (pathname === "/health") return json({ ok: true }); // uptime / health check
    if (pathname === "/global")
      return getCached("/global", env, 60, shapeGlobal); // cached 60 s
    if (pathname === "/trending")
      return getCached("/search/trending", env, 300, shapeTrending); // cached 5 min
    if (pathname === "/coins") return listCoins(searchParams, env);
    if (pathname === "/search") return searchCoins(searchParams, env);

    // ----- Dynamic routes (contain a coin id) -----
    // /coins/<id>/chart  -> price history
    const chart = pathname.match(/^\/coins\/([a-z0-9-]+)\/chart$/);
    if (chart) return coinChart(chart[1], searchParams, env);

    // /coins/<id>  -> coin detail
    const detail = pathname.match(/^\/coins\/([a-z0-9-]+)$/);
    if (detail) return coinDetail(detail[1], env);

    // No route matched.
    return json({ error: "not_found" }, 404);
  },
};
