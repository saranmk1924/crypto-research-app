// lib/feature/market/domain/entity/coin_sort.dart

/// Sort options shown in the Markets tab's sort menu.
/// Sorting runs inside the app on the loaded coins, because the API can only
/// sort by market cap and volume.
enum CoinSort {
  marketCap('Market cap'),
  priceHighToLow('Price: high to low'),
  priceLowToHigh('Price: low to high'),
  changeHighToLow('24h change: best first'),
  changeLowToHigh('24h change: worst first'),
  volume('24h volume');

  const CoinSort(this.label);

  /// Text shown in the sort menu.
  final String label;
}