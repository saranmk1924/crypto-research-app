// lib/feature/market_stats/data/model/global_stats_model.dart
import 'package:crypto_research_app/feature/market_stats/domain/entity/global_stats_entity.dart';

/// Data-layer model for the /global response.
/// Keys match the Worker's `shapeGlobal` output.
class GlobalStatsModel {
  const GlobalStatsModel(this.json);
  final Map<String, dynamic> json;

  /// Reads a number safely (int or double), defaulting to 0 when missing.
  double _n(String key) => (json[key] as num?)?.toDouble() ?? 0;

  GlobalStatsEntity toEntity() {
    return GlobalStatsEntity(
      totalMarketCap: _n('totalMarketCap'),
      totalVolume24h: _n('totalVolume24h'),
      marketCapChange24h: (json['marketCapChange24h'] as num?)?.toDouble(),
      btcDominance: _n('btcDominance'),
      ethDominance: _n('ethDominance'),
      activeCoins: (json['activeCoins'] as num?)?.toInt() ?? 0,
      markets: (json['markets'] as num?)?.toInt() ?? 0,
      // CoinGecko sends seconds, Dart wants milliseconds.
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        ((json['updatedAt'] as num?)?.toInt() ?? 0) * 1000,
      ),
    );
  }
}