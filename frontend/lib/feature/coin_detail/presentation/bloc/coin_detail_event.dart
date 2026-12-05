// lib/feature/coin_detail/presentation/bloc/coin_detail_event.dart
import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_range.dart';

/// Events the Coin Detail screen can send to CoinDetailBloc.
/// `sealed` lets Dart check that every event type is handled.
sealed class CoinDetailEvent {
  const CoinDetailEvent();
}

/// Load (or reload) the detail and the chart. Sent when the page opens and
/// when the user taps "Try again" on the detail error view.
class CoinDetailStarted extends CoinDetailEvent {
  const CoinDetailStarted();
}

/// User picked a different chart range (1D / 7D / ...). Also used to retry
/// a failed chart.
class CoinChartRangeChanged extends CoinDetailEvent {
  const CoinChartRangeChanged(this.range);
  final ChartRange range;
}