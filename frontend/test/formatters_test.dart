import 'package:flutter_test/flutter_test.dart';

import 'package:crypto_research_app/core/utils/formatters.dart';

void main() {
  group('formatPrice', () {
    test('groups thousands and uses 2 decimals', () {
      expect(formatPrice(52848), r'$52,848.00');
    });

    test('keeps more decimals for small prices', () {
      expect(formatPrice(0.998805), r'$0.9988');
      expect(formatPrice(0.00001234), r'$0.00001234');
    });
  });

  group('formatCompactUsd', () {
    test('shortens trillions and billions', () {
      expect(formatCompactUsd(2070782234824), r'$2.07T');
      expect(formatCompactUsd(61116516732), r'$61.12B');
    });
  });

  group('formatPercent', () {
    test('adds a plus sign for gains', () => expect(formatPercent(2.9), '+2.90%'));
    test('keeps the minus for losses', () => expect(formatPercent(-4.5135), '-4.51%'));
    test('handles missing values', () => expect(formatPercent(null), '—'));
  });

  group('formatSupply', () {
    test('uses the fallback text for null', () {
      expect(formatSupply(null), '—');
      expect(formatSupply(null, nullText: '∞'), '∞');
    });
  });
}