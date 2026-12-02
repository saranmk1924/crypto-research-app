const COINGECKO = "https://api.coingecko.com/api/v3";

// Simple in-memory cache: key -> { expires, body }
const cache = new Map();

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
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
  if (!upstream.ok) return json({ error: "upstream_error" }, 502);

  const body = shape(await upstream.json());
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

export default {
  async fetch(request, env) {
    if (request.method !== "GET") return json({ error: "method_not_allowed" }, 405);
    const { pathname } = new URL(request.url);

    if (pathname === "/health") return json({ ok: true });
    if (pathname === "/global") return getCached("/global", env, 60, shapeGlobal);

    return json({ error: "not_found" }, 404);
  },
};