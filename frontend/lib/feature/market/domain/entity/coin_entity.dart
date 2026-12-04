import 'package:equatable/equatable.dart';

class CoinEntity extends Equatable {
  const CoinEntity({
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

  final String id; // "bitcoin" - used in API calls
  final String symbol; // "btc"
  final String name; // "Bitcoin"
  final String image; // logo URL
  final double currentPrice;
  final double marketCap;
  final double totalVolume;
  final int? marketCapRank; // can be null for obscure coins
  final double? priceChange24h; // percent, can be null

  @override
  List<Object?> get props => [
    id,
    currentPrice,
    marketCap,
    totalVolume,
    marketCapRank,
    priceChange24h,
  ];
}
