// lib/feature/coin_detail/domain/entity/chart_range.dart

/// Time ranges offered by the chart's range selector (1D / 7D / 30D / 90D / 1Y).
enum ChartRange {
  day1('1D', 1),
  day7('7D', 7),
  day30('30D', 30),
  day90('90D', 90),
  year1('1Y', 365);

  const ChartRange(this.label, this.days);

  /// Text shown on the selector button.
  final String label;

  /// Number of days sent to the backend as `?days=`.
  final int days; // matches the values your Worker accepts
}