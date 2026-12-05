// lib/feature/market/domain/repository/market_repository.dart
import 'package:crypto_research_app/feature/market/domain/entity/coin_entity.dart';
import 'package:crypto_research_app/feature/market/domain/entity/coin_order.dart';

/// Domain contract for loading coin lists. Throws an AppFailure on error.
abstract class MarketRepository {
  /// [ids] filters to specific coins (used by the watchlist).
  Future<List<CoinEntity>> getCoins({
    required CoinOrder order,
    required int page,
    required int perPage,
    List<String>? ids
  });
}