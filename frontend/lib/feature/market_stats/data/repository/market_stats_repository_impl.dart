// lib/feature/market_stats/data/repository/market_stats_repository_impl.dart
import 'package:crypto_research_app/feature/market_stats/data/datasource/market_stats_remote_datasource.dart';
import 'package:crypto_research_app/feature/market_stats/domain/entity/global_stats_entity.dart';
import 'package:crypto_research_app/feature/market_stats/domain/entity/trending_coin_entity.dart';
import 'package:crypto_research_app/feature/market_stats/domain/repository/market_stats_repository.dart';

/// Implements the domain repository with the remote data source and converts
/// models to entities. Failures are already AppFailures and pass through.
class MarketStatsRepositoryImpl implements MarketStatsRepository {
  MarketStatsRepositoryImpl(this._remote);
  final MarketStatsRemoteDataSource _remote;

  @override
  Future<GlobalStatsEntity> getGlobalStats() async =>
      (await _remote.getGlobalStats()).toEntity();

  @override
  Future<List<TrendingCoinEntity>> getTrending() async {
    final models = await _remote.getTrending();
    return models.map((m) => m.toEntity()).toList();
  }
}