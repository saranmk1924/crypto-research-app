// lib/feature/coin_detail/domain/repository/coin_detail_repository.dart
import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_point.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_range.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/coin_detail_entity.dart';

/// Domain contract for coin detail data. The domain layer depends only on this
/// abstract class; the data layer provides the implementation.
/// Both methods throw an AppFailure on error.
abstract class CoinDetailRepository {
  Future<CoinDetailEntity> getCoinDetail(String id);
  Future<List<ChartPoint>> getChart(String id, ChartRange range);
}