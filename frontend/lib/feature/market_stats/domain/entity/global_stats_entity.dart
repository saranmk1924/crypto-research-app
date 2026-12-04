import 'package:equatable/equatable.dart';

class GlobalStatsEntity extends Equatable {
  const GlobalStatsEntity({
    required this.totalMarketCap,
    required this.totalVolume24h,
    required this.btcDominance,
    required this.ethDominance,
    required this.activeCoins,
    required this.markets,
    required this.updatedAt,
    this.marketCapChange24h,
  });

  final double totalMarketCap;
  final double totalVolume24h;
  final double? marketCapChange24h; // percent
  final double btcDominance; // percent of total market cap
  final double ethDominance;
  final int activeCoins;
  final int markets;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
        totalMarketCap, totalVolume24h, marketCapChange24h,
        btcDominance, ethDominance, activeCoins, markets, updatedAt,
      ];
}