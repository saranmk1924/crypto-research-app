// lib/feature/coin_detail/data/model/coin_detail_model.dart
import 'package:crypto_research_app/feature/coin_detail/domain/entity/coin_detail_entity.dart';

/// Data-layer model for the /coins/:id response.
/// Keeps the raw JSON and maps it to a CoinDetailEntity. The keys used here
/// must match the camelCase names produced by `shapeDetail` in the Worker.
class CoinDetailModel {
  const CoinDetailModel(this.json);
  final Map<String, dynamic> json;

  /// Reads a numeric field safely. The API may send an int or a double,
  /// so it is read as `num` first. Returns null when missing.
  double? _n(String key) => (json[key] as num?)?.toDouble();

  CoinDetailEntity toEntity() {
    return CoinDetailEntity(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      name: json['name'] as String,
      image: json['image'] as String? ?? '',
      description: _cleanHtml(json['description'] as String? ?? ''),
      marketCapRank: (json['marketCapRank'] as num?)?.toInt(),
      // Required numbers fall back to 0 so the screen never crashes on a gap.
      currentPrice: _n('currentPrice') ?? 0,
      marketCap: _n('marketCap') ?? 0,
      totalVolume: _n('totalVolume') ?? 0,
      high24h: _n('high24h') ?? 0,
      low24h: _n('low24h') ?? 0,
      circulatingSupply: _n('circulatingSupply') ?? 0,
      // Nullable on purpose: null has a meaning (unknown / no cap).
      totalSupply: _n('totalSupply'),
      maxSupply: _n('maxSupply'),
      ath: _n('ath') ?? 0,
      athChangePercent: _n('athChangePercent'),
      priceChange24h: _n('priceChange24h'),
      priceChange7d: _n('priceChange7d'),
      priceChange30d: _n('priceChange30d'),
    );
  }

  /// CoinGecko descriptions contain HTML links. Our Worker also cuts the text
  /// at 600 characters, which can leave half a tag at the end.
  static String _cleanHtml(String html) => html
      .replaceAll(RegExp(r'<[^>]*>'), '') // remove complete tags
      .replaceAll(RegExp(r'<[^>]*$'), '') // remove a tag cut off at the end
      .replaceAll(RegExp(r'\s+'), ' ') // collapse extra whitespace
      .trim();
}