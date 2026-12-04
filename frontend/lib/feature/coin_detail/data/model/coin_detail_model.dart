import 'package:crypto_research_app/feature/coin_detail/domain/entity/coin_detail_entity.dart';

class CoinDetailModel {
  const CoinDetailModel(this.json);
  final Map<String, dynamic> json;

  double? _n(String key) => (json[key] as num?)?.toDouble();

  CoinDetailEntity toEntity() {
    return CoinDetailEntity(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      name: json['name'] as String,
      image: json['image'] as String? ?? '',
      description: _cleanHtml(json['description'] as String? ?? ''),
      marketCapRank: (json['marketCapRank'] as num?)?.toInt(),
      currentPrice: _n('currentPrice') ?? 0,
      marketCap: _n('marketCap') ?? 0,
      totalVolume: _n('totalVolume') ?? 0,
      high24h: _n('high24h') ?? 0,
      low24h: _n('low24h') ?? 0,
      circulatingSupply: _n('circulatingSupply') ?? 0,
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
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll(RegExp(r'<[^>]*$'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}