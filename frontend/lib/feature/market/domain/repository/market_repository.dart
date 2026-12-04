import 'package:crypto_research_app/feature/market/domain/entity/coin_entity.dart';
import 'package:crypto_research_app/feature/market/domain/entity/coin_order.dart';

abstract class MarketRepository {
  Future<List<CoinEntity>> getCoins({
    required CoinOrder order,
    required int page,
    required int perPage,
    List<String>? ids
  });
}