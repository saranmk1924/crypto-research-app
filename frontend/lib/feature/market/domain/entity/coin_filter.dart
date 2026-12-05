// lib/feature/market/domain/entity/coin_filter.dart

/// Filter chips on the Markets tab. Applied inside the app on the loaded
/// coins (the API has no such filter).
enum CoinFilter {
  all('All'),
  gainers('Gainers'), // 24h change above zero
  losers('Losers'); // 24h change below zero

  const CoinFilter(this.label);

  /// Text shown on the chip.
  final String label;
}