// lib/feature/market_stats/domain/repository/market_stats_repository.dart
import 'package:crypto_research_app/feature/market_stats/domain/entity/global_stats_entity.dart';
import 'package:crypto_research_app/feature/market_stats/domain/entity/trending_coin_entity.dart';

/// Domain contract for market statistics. Throws an AppFailure on error.
abstract class MarketStatsRepository {
  Future<GlobalStatsEntity> getGlobalStats();
  Future<List<TrendingCoinEntity>> getTrending();
}