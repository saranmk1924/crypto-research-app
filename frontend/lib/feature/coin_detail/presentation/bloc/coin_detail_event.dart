import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_range.dart';

sealed class CoinDetailEvent {
  const CoinDetailEvent();
}

class CoinDetailStarted extends CoinDetailEvent {
  const CoinDetailStarted();
}

class CoinChartRangeChanged extends CoinDetailEvent {
  const CoinChartRangeChanged(this.range);
  final ChartRange range;
}