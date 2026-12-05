// lib/feature/market_stats/domain/entity/market_movers.dart
import 'package:equatable/equatable.dart';

import 'package:crypto_research_app/feature/market/domain/entity/coin_entity.dart';

/// Result of GetMarketMoversUseCase: the biggest 24h winners and losers.
class MarketMovers extends Equatable {
  const MarketMovers({required this.gainers, required this.losers});

  final List<CoinEntity> gainers; // best first
  final List<CoinEntity> losers; // worst first

  @override
  List<Object?> get props => [gainers, losers];
}