// lib/feature/market_stats/domain/entity/global_stats_entity.dart
import 'package:equatable/equatable.dart';

/// Whole-market numbers shown at the top of the Stats tab.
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

  final double totalMarketCap; // USD
  final double totalVolume24h; // USD
  final double? marketCapChange24h; // percent
  final double btcDominance; // percent of total market cap
  final double ethDominance;
  final int activeCoins;
  final int markets;
  final DateTime updatedAt; // when CoinGecko last refreshed these numbers

  @override
  List<Object?> get props => [
        totalMarketCap, totalVolume24h, marketCapChange24h,
        btcDominance, ethDominance, activeCoins, markets, updatedAt,
      ];
}