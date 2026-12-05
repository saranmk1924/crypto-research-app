// lib/feature/market_stats/data/model/trending_coin_model.dart
import 'package:crypto_research_app/feature/market_stats/domain/entity/trending_coin_entity.dart';

/// Data-layer model for one item of the /trending response.
/// Keys match the Worker's `shapeTrending` output.
class TrendingCoinModel {
  const TrendingCoinModel(this.json);
  final Map<String, dynamic> json;

  TrendingCoinEntity toEntity() {
    return TrendingCoinEntity(
      id: json['id'] as String,
      name: json['name'] as String,
      symbol: json['symbol'] as String,
      image: json['image'] as String? ?? '',
      // Rank, price and change can be null in trending data.
      marketCapRank: (json['marketCapRank'] as num?)?.toInt(),
      price: (json['price'] as num?)?.toDouble(),
      priceChange24h: (json['priceChange24h'] as num?)?.toDouble(),
    );
  }
}