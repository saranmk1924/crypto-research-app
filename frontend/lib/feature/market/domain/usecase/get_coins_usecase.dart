import 'package:crypto_research_app/feature/market/domain/entity/coin_entity.dart';
import 'package:crypto_research_app/feature/market/domain/entity/coin_order.dart';
import 'package:crypto_research_app/feature/market/domain/repository/market_repository.dart';

class GetCoinsUseCase {
  const GetCoinsUseCase(this._repository);
  final MarketRepository _repository;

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
