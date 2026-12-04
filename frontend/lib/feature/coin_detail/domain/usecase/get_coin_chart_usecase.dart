import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_point.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_range.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/repository/coin_detail_repository.dart';

class GetCoinChartUseCase {
  const GetCoinChartUseCase(this._repository);
  final CoinDetailRepository _repository;

  Future<List<ChartPoint>> call(String id, ChartRange range) =>
      _repository.getChart(id, range);
}