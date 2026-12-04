enum ChartRange {
  day1('1D', 1),
  day7('7D', 7),
  day30('30D', 30),
  day90('90D', 90),
  year1('1Y', 365);

  const ChartRange(this.label, this.days);
  final String label;
  final int days; // matches the values your Worker accepts
}