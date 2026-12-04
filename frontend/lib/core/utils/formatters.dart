/// $52,848.00, $0.9988, $0.00001234
String formatPrice(double v) {
  if (v >= 1) return '\$${_group(v.toStringAsFixed(2))}';
  if (v >= 0.01) return '\$${v.toStringAsFixed(4)}';
  return '\$${v.toStringAsFixed(8)}';
}

/// $2.07T, $61.12B, $4.50M
String formatCompactUsd(double v) {
  const units = [(1e12, 'T'), (1e9, 'B'), (1e6, 'M'), (1e3, 'K')];
  for (final (size, suffix) in units) {
    if (v >= size) return '\$${(v / size).toStringAsFixed(2)}$suffix';
  }
  return '\$${v.toStringAsFixed(0)}';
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