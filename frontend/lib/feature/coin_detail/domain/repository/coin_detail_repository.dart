import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_point.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_range.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/coin_detail_entity.dart';

abstract class CoinDetailRepository {
  Future<CoinDetailEntity> getCoinDetail(String id);
  Future<List<ChartPoint>> getChart(String id, ChartRange range);
}