// lib/feature/market_stats/domain/usecase/get_trending_coins_usecase.dart
import 'package:crypto_research_app/feature/market_stats/domain/entity/trending_coin_entity.dart';
import 'package:crypto_research_app/feature/market_stats/domain/repository/market_stats_repository.dart';

/// Use case: load the trending coins (most searched in the last 24 hours).
class GetTrendingCoinsUseCase {
  const GetTrendingCoinsUseCase(this._repository);
  final MarketStatsRepository _repository;

  Future<List<TrendingCoinEntity>> call() => _repository.getTrending();
}