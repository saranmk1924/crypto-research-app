// lib/feature/coin_detail/data/repository/coin_detail_repository_impl.dart
import 'package:crypto_research_app/feature/coin_detail/data/datasource/coin_detail_remote_datasource.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_point.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_range.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/coin_detail_entity.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/repository/coin_detail_repository.dart';

/// Implements the domain repository using the remote data source.
/// Its job is converting data models into domain entities; failures are
/// already AppFailures when they arrive here, so they simply pass through.
class CoinDetailRepositoryImpl implements CoinDetailRepository {
  CoinDetailRepositoryImpl(this._remote);
  final CoinDetailRemoteDataSource _remote;

  @override
  Future<CoinDetailEntity> getCoinDetail(String id) async =>
      (await _remote.getCoinDetail(id)).toEntity();

  @override
  Future<List<ChartPoint>> getChart(String id, ChartRange range) async {
    final models = await _remote.getChart(id, range);
    return models.map((m) => m.toEntity()).toList();
  }
}