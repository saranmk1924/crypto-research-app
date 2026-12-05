// lib/core/utils/formatters.dart

/// Price with precision based on size:
/// $52,848.00 (>= $1), $0.9988 (>= $0.01), $0.00001234 (smaller).
/// Tiny coins need more decimals or they would all show as $0.00.
String formatPrice(double v) {
  if (v >= 1) return '\$${_group(v.toStringAsFixed(2))}';
  if (v >= 0.01) return '\$${v.toStringAsFixed(4)}';
  return '\$${v.toStringAsFixed(8)}';
}

/// +2.90%, -4.51%, or an em dash when the API gave no value.
String formatPercent(double? v) {
  if (v == null) return '—';
  final sign = v > 0 ? '+' : ''; // negatives already carry their own '-'
  return '$sign${v.toStringAsFixed(2)}%';
}

/// Adds thousands separators to the whole part: "52848.00" -> "52,848.00".
/// The regex inserts a comma before every group of 3 digits.
String _group(String number) {
  final parts = number.split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return parts.length > 1 ? '$whole.${parts[1]}' : whole;
}

/// Shortens big numbers: 19.90M, 61.12B. Checks from the largest unit down
/// and uses the first one that fits.
String formatCompact(double v) {
  const units = [(1e12, 'T'), (1e9, 'B'), (1e6, 'M'), (1e3, 'K')];
  for (final (size, suffix) in units) {
    if (v >= size) return '${(v / size).toStringAsFixed(2)}$suffix';
  }
  return v.toStringAsFixed(0);
}

/// Compact number with a dollar sign, e.g. $2.31T (market cap, volume).
String formatCompactUsd(double v) => '\$${formatCompact(v)}';

/// Supply values can be null (no cap). Show a fallback text instead.
String formatSupply(double? v, {String nullText = '—'}) =>
    v == null ? nullText : formatCompact(v);

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// 4 Dec 2026  or  4 Dec 2026, 18:30
/// `showTime` is true for short chart ranges (e.g. 1D) where the hour matters.
String formatDateTime(DateTime dt, {required bool showTime}) {
  final date = '${dt.day} ${_months[dt.month - 1]} ${dt.year}';
  if (!showTime) return date;
  String two(int n) => n.toString().padLeft(2, '0'); // 5 -> "05"
  return '$date, ${two(dt.hour)}:${two(dt.minute)}';
}