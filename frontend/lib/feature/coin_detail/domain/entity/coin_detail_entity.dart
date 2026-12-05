// lib/feature/coin_detail/domain/entity/coin_detail_entity.dart
import 'package:equatable/equatable.dart';

/// Full details of one coin, as used by the Coin Detail screen.
/// Plain Dart: no JSON or Flutter code lives here.
class CoinDetailEntity extends Equatable {
  const CoinDetailEntity({
    required this.id,
    required this.symbol,
    required this.name,
    required this.image,
    required this.description,
    required this.currentPrice,
    required this.marketCap,
    required this.totalVolume,
    required this.high24h,
    required this.low24h,
    required this.circulatingSupply,
    required this.ath,
    this.marketCapRank,
    this.totalSupply,
    this.maxSupply,
    this.athChangePercent,
    this.priceChange24h,
    this.priceChange7d,
    this.priceChange30d,
  });

  final String id;
  final String symbol;
  final String name;
  final String image; // logo URL
  final String description; // plain text (HTML already removed)
  final int? marketCapRank;
  final double currentPrice; // USD
  final double marketCap;
  final double totalVolume;
  final double high24h;
  final double low24h;
  final double circulatingSupply;
  final double? totalSupply; // null when unknown
  final double? maxSupply; // null means no fixed cap
  final double ath; // all-time high price
  final double? athChangePercent; // % distance of current price from ATH
  final double? priceChange24h; // % changes
  final double? priceChange7d;
  final double? priceChange30d;

  // Fields that decide equality. Static fields (name, image, ...) are left out
  // because `id` already identifies the coin.
  @override
  List<Object?> get props => [
        id, currentPrice, marketCap, totalVolume, high24h, low24h,
        circulatingSupply, totalSupply, maxSupply, ath, athChangePercent,
        priceChange24h, priceChange7d, priceChange30d,
      ];
}