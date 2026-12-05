// lib/feature/market_stats/presentation/bloc/market_stats_event.dart

/// Events the Stats tab sends to MarketStatsBloc.
sealed class MarketStatsEvent {
  const MarketStatsEvent();
}

/// Load all sections (screen opened or "Try again" tapped).
class MarketStatsStarted extends MarketStatsEvent {
  const MarketStatsStarted();
}

/// Pull-to-refresh.
class MarketStatsRefreshed extends MarketStatsEvent {
  const MarketStatsRefreshed();
}