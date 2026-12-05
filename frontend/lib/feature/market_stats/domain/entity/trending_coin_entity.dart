// lib/feature/market_stats/domain/entity/trending_coin_entity.dart
import 'package:equatable/equatable.dart';

/// A coin from the "Trending" list (most searched on CoinGecko in 24h).
class TrendingCoinEntity extends Equatable {
  const TrendingCoinEntity({
    required this.id,
    required this.name,
    required this.symbol,
    required this.image,
    this.marketCapRank,
    this.price,
    this.priceChange24h,
  });

  final String id;
  final String name;
  final String symbol;
  final String image;
  final int? marketCapRank;
  final double? price; // trending data can lack a price
  final double? priceChange24h;

  @override
  List<Object?> get props =>
      [id, name, symbol, image, marketCapRank, price, priceChange24h];
}