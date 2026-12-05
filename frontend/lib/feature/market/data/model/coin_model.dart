// lib/feature/market/data/model/coin_model.dart
import 'package:crypto_research_app/feature/market/domain/entity/coin_entity.dart';

/// Data-layer model for one item of the /coins response.
/// JSON keys match the Worker's `shapeCoins` output.
class CoinModel {
  const CoinModel({
    required this.id,
    required this.symbol,
    required this.name,
    required this.image,
    required this.currentPrice,
    required this.marketCap,
    required this.totalVolume,
    this.marketCapRank,
    this.priceChange24h,
  });

  final String id;
  final String symbol;
  final String name;
  final String image;
  final double currentPrice;
  final double marketCap;
  final double totalVolume;
  final int? marketCapRank;
  final double? priceChange24h;

  /// Numbers are read as `num` then converted, because the API may send
  /// `1` or `1.5` for the same field. Missing required numbers become 0.
  factory CoinModel.fromJson(Map<String, dynamic> json) {
    return CoinModel(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      name: json['name'] as String,
      image: json['image'] as String? ?? '',
      currentPrice: (json['currentPrice'] as num?)?.toDouble() ?? 0,
      marketCap: (json['marketCap'] as num?)?.toDouble() ?? 0,
      totalVolume: (json['totalVolume'] as num?)?.toDouble() ?? 0,
      marketCapRank: (json['marketCapRank'] as num?)?.toInt(),
      priceChange24h: (json['priceChange24h'] as num?)?.toDouble(),
    );
  }

  /// Converts to the domain entity used by the rest of the app.
  CoinEntity toEntity() => CoinEntity(
        id: id,
        symbol: symbol,
        name: name,
        image: image,
        currentPrice: currentPrice,
        marketCap: marketCap,
        totalVolume: totalVolume,
        marketCapRank: marketCapRank,
        priceChange24h: priceChange24h,
      );
}