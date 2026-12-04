const COINGECKO = "https://api.coingecko.com/api/v3";

// Simple in-memory cache: key -> { expires, body }
const cache = new Map();

const CORS_HEADERS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, x-app-token",
};

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      "Content-Type": "application/json",
      ...CORS_HEADERS,
    },
  });
}

// Fetch from CoinGecko, with caching and clean error handling.
async function getCached(path, env, ttlSeconds, shape) {
  const hit = cache.get(path);
  if (hit && hit.expires > Date.now()) return json(hit.body);

  let upstream;
  try {
    upstream = await fetch(COINGECKO + path, {
      headers: { "x-cg-demo-api-key": env.COINGECKO_API_KEY },
    });
  } catch {
    return json({ error: "upstream_unreachable" }, 502);
  }

  if (upstream.status === 429) return json({ error: "rate_limited" }, 429);
  if (upstream.status === 404) return json({ error: "not_found" }, 404);
  if (!upstream.ok) return json({ error: "upstream_error" }, 502);

  const body = shape(await upstream.json());
  if (cache.size > 200) cache.clear();
  cache.set(path, { expires: Date.now() + ttlSeconds * 1000, body });
  return json(body);
}

// Keep only the fields the app needs, with clean names.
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
function clampInt(value, min, max, fallback) {
  const n = parseInt(value, 10);
  if (Number.isNaN(n)) return fallback;
  return Math.min(max, Math.max(min, n));
}

// ---------- shapes ----------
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

function shapeDetail(c) {
  const m = c.market_data;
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
    ath: m.ath.usd,
    athChangePercent: m.ath_change_percentage.usd,
    priceChange24h: m.price_change_percentage_24h,
    priceChange7d: m.price_change_percentage_7d,
    priceChange30d: m.price_change_percentage_30d,
  };
}

function shapeSearch(raw) {
  return raw.coins.slice(0, 20).map((c) => ({
    id: c.id,
    name: c.name,
    symbol: c.symbol,
    marketCapRank: c.market_cap_rank,
    thumb: c.thumb,
  }));
}

function shapeChart(raw) {
  return { prices: raw.prices }; // [[timestampMs, price], ...]
}

// ---------- route handlers ----------
const ORDERS = [
  "market_cap_desc",
  "market_cap_asc",
  "volume_desc",
  "volume_asc",
];
const DAYS = ["1", "7", "30", "90", "365"];

function listCoins(params, env) {
  const order = ORDERS.includes(params.get("order"))
    ? params.get("order")
    : "market_cap_desc";
  const perPage = clampInt(params.get("per_page"), 1, 100, 50);
  const page = clampInt(params.get("page"), 1, 1000, 1);
  let query = `vs_currency=usd&order=${order}&per_page=${perPage}&page=${page}`;

  const ids = params.get("ids");
  if (ids) {
    if (!/^[a-z0-9,-]+$/.test(ids)) return json({ error: "bad_request" }, 400);
    query += `&ids=${ids}`;
  }
  return getCached(`/coins/markets?${query}`, env, 60, shapeCoins);
}

function coinDetail(id, env) {
  const query =
    "localization=false&tickers=false&community_data=false&developer_data=false&sparkline=false";
  return getCached(`/coins/${id}?${query}`, env, 120, shapeDetail);
}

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

function toNumber(v) {
  if (v === null || v === undefined) return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

function shapeTrending(raw) {
  return (raw.coins || []).map(({ item }) => ({
    id: item.id,
    name: item.name,
    symbol: item.symbol,
    image: item.small || item.thumb || "",
    marketCapRank: item.market_cap_rank ?? null,
    price: toNumber(item.data?.price),
    priceChange24h: toNumber(item.data?.price_change_percentage_24h?.usd),
  }));
}

export default {
  async fetch(request, env) {
    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }
    if (request.method !== "GET")
      return json({ error: "method_not_allowed" }, 405);
    const { pathname, searchParams } = new URL(request.url);

    if (pathname === "/health") return json({ ok: true });
    if (pathname === "/global")
      return getCached("/global", env, 60, shapeGlobal);
    if (pathname === "/trending")
      return getCached("/search/trending", env, 300, shapeTrending);
    if (pathname === "/coins") return listCoins(searchParams, env);
    if (pathname === "/search") return searchCoins(searchParams, env);

    const chart = pathname.match(/^\/coins\/([a-z0-9-]+)\/chart$/);
    if (chart) return coinChart(chart[1], searchParams, env);

    const detail = pathname.match(/^\/coins\/([a-z0-9-]+)$/);
    if (detail) return coinDetail(detail[1], env);

    return json({ error: "not_found" }, 404);
  },
};
