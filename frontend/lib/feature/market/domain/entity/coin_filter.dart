enum CoinFilter {
  all('All'),
  gainers('Gainers'),
  losers('Losers');

  const CoinFilter(this.label);
  final String label;
}