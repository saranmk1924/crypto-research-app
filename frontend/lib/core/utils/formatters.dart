/// $52,848.00, $0.9988, $0.00001234
String formatPrice(double v) {
  if (v >= 1) return '\$${_group(v.toStringAsFixed(2))}';
  if (v >= 0.01) return '\$${v.toStringAsFixed(4)}';
  return '\$${v.toStringAsFixed(8)}';
}

/// +2.90%, -4.51%, or an em dash when the API gave no value.
String formatPercent(double? v) {
  if (v == null) return '—';
  final sign = v > 0 ? '+' : '';
  return '$sign${v.toStringAsFixed(2)}%';
}

String _group(String number) {
  final parts = number.split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return parts.length > 1 ? '$whole.${parts[1]}' : whole;
}

/// 19.90M, 61.12B
String formatCompact(double v) {
  const units = [(1e12, 'T'), (1e9, 'B'), (1e6, 'M'), (1e3, 'K')];
  for (final (size, suffix) in units) {
    if (v >= size) return '${(v / size).toStringAsFixed(2)}$suffix';
  }
  return v.toStringAsFixed(0);
}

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
String formatDateTime(DateTime dt, {required bool showTime}) {
  final date = '${dt.day} ${_months[dt.month - 1]} ${dt.year}';
  if (!showTime) return date;
  String two(int n) => n.toString().padLeft(2, '0');
  return '$date, ${two(dt.hour)}:${two(dt.minute)}';
}
