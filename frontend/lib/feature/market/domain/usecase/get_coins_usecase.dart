// lib/feature/market/domain/usecase/get_coins_usecase.dart
import 'package:crypto_research_app/feature/market/domain/entity/coin_entity.dart';
import 'package:crypto_research_app/feature/market/domain/entity/coin_order.dart';
import 'package:crypto_research_app/feature/market/domain/repository/market_repository.dart';

/// Use case: load one page of coins. Shared by the Markets tab, the Watchlist
/// (with `ids`) and the top gainers/losers on the Stats tab.
class GetCoinsUseCase {
  const GetCoinsUseCase(this._repository);
  final MarketRepository _repository;

  /// Defaults: biggest market cap first, page 1, 50 per page.
  Future<List<CoinEntity>> call({
    CoinOrder order = CoinOrder.marketCapDesc,
    int page = 1,
    int perPage = 50,
    List<String>? ids,
  }) {
    return _repository.getCoins(
      order: order,
      page: page,
      perPage: perPage,
      ids: ids,
    );
  }
}