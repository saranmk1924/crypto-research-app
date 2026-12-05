// lib/feature/coin_detail/domain/usecase/get_coin_chart_usecase.dart
import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_point.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_range.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/repository/coin_detail_repository.dart';

/// Use case: load the price history of a coin for the selected range.
/// Called like a function: `getCoinChart(id, ChartRange.day7)`.
class GetCoinChartUseCase {
  const GetCoinChartUseCase(this._repository);
  final CoinDetailRepository _repository;

  Future<List<ChartPoint>> call(String id, ChartRange range) =>
      _repository.getChart(id, range);
}