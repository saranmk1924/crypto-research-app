// lib/feature/market_stats/domain/usecase/get_global_stats_usecase.dart
import 'package:crypto_research_app/feature/market_stats/domain/entity/global_stats_entity.dart';
import 'package:crypto_research_app/feature/market_stats/domain/repository/market_stats_repository.dart';

/// Use case: load global market cap, volume and BTC/ETH dominance.
class GetGlobalStatsUseCase {
  const GetGlobalStatsUseCase(this._repository);
  final MarketStatsRepository _repository;

  Future<GlobalStatsEntity> call() => _repository.getGlobalStats();
}