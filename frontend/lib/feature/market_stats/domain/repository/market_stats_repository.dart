import 'package:crypto_research_app/feature/market_stats/domain/entity/global_stats_entity.dart';
import 'package:crypto_research_app/feature/market_stats/domain/entity/trending_coin_entity.dart';

abstract class MarketStatsRepository {
  Future<GlobalStatsEntity> getGlobalStats();
  Future<List<TrendingCoinEntity>> getTrending();
}