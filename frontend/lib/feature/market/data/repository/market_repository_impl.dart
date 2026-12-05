// lib/feature/market/data/repository/market_repository_impl.dart
import 'package:crypto_research_app/feature/market/data/datasource/market_remote_datasource.dart';
import 'package:crypto_research_app/feature/market/domain/entity/coin_entity.dart';
import 'package:crypto_research_app/feature/market/domain/entity/coin_order.dart';
import 'package:crypto_research_app/feature/market/domain/repository/market_repository.dart';

/// Implements the domain repository with the remote data source and converts
/// models to entities. Failures are already AppFailures and pass through.
class MarketRepositoryImpl implements MarketRepository {
  MarketRepositoryImpl(this._remote);
  final MarketRemoteDataSource _remote;

  @override
  Future<List<CoinEntity>> getCoins({
    required CoinOrder order,
    required int page,
    required int perPage,
    List<String>? ids,
  }) async {
    final models = await _remote.getCoins(
      order: order,
      page: page,
      perPage: perPage,
      ids: ids,
    );
    return models.map((m) => m.toEntity()).toList();
  }
}