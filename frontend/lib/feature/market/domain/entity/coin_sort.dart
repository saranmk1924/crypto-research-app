enum CoinSort {
  marketCap('Market cap'),
  priceHighToLow('Price: high to low'),
  priceLowToHigh('Price: low to high'),
  changeHighToLow('24h change: best first'),
  changeLowToHigh('24h change: worst first'),
  volume('24h volume');

  const CoinSort(this.label);
  final String label;
}