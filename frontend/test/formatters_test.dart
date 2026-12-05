// test/formatters_test.dart
import 'package:flutter_test/flutter_test.dart';

import 'package:crypto_research_app/core/utils/formatters.dart';

/// Unit tests for the display helpers in core/utils/formatters.dart.
/// Run with `flutter test`.
void main() {
  // Price precision depends on size: 2 decimals from $1 up, more for small coins.
  group('formatPrice', () {
    test('groups thousands and uses 2 decimals', () {
      expect(formatPrice(52848), r'$52,848.00');
    });

    test('keeps more decimals for small prices', () {
      // 4 decimals for prices from $0.01 up to $1.
      expect(formatPrice(0.998805), r'$0.9988');
      // 8 decimals for very small prices so they don't show as $0.00.
      expect(formatPrice(0.00001234), r'$0.00001234');
    });
  });

  // Large numbers (market cap, volume) are shortened with T / B / M / K.
  group('formatCompactUsd', () {
    test('shortens trillions and billions', () {
      expect(formatCompactUsd(2070782234824), r'$2.07T');
      expect(formatCompactUsd(61116516732), r'$61.12B');
    });
  });

  // 24h change: explicit "+" for gains, em dash when the API gave no value.
  group('formatPercent', () {
    test('adds a plus sign for gains', () => expect(formatPercent(2.9), '+2.90%'));
    test('keeps the minus for losses', () => expect(formatPercent(-4.5135), '-4.51%'));
    test('handles missing values', () => expect(formatPercent(null), '—'));
  });

  // Supply can be null (e.g. no max cap); the caller picks the fallback text.
  group('formatSupply', () {
    test('uses the fallback text for null', () {
      expect(formatSupply(null), '—'); // default fallback
      expect(formatSupply(null, nullText: '∞'), '∞'); // e.g. max supply
    });
  });
}