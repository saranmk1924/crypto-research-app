sealed class MarketStatsEvent {
  const MarketStatsEvent();
}

class MarketStatsStarted extends MarketStatsEvent {
  const MarketStatsStarted();
}

class MarketStatsRefreshed extends MarketStatsEvent {
  const MarketStatsRefreshed();
}