import 'package:equatable/equatable.dart';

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
  final String image;
  final String description;
  final int? marketCapRank;
  final double currentPrice;
  final double marketCap;
  final double totalVolume;
  final double high24h;
  final double low24h;
  final double circulatingSupply;
  final double? totalSupply; // null when unknown
  final double? maxSupply; // null means no fixed cap
  final double ath; // all-time high price
  final double? athChangePercent;
  final double? priceChange24h;
  final double? priceChange7d;
  final double? priceChange30d;

  @override
  List<Object?> get props => [
        id, currentPrice, marketCap, totalVolume, high24h, low24h,
        circulatingSupply, totalSupply, maxSupply, ath, athChangePercent,
        priceChange24h, priceChange7d, priceChange30d,
      ];
}