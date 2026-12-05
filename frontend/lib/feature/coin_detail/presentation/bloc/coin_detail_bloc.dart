// lib/feature/coin_detail/presentation/bloc/coin_detail_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:crypto_research_app/core/failure/app_failure.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_range.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/usecase/get_coin_chart_usecase.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/usecase/get_coin_detail_usecase.dart';
import 'coin_detail_event.dart';
import 'coin_detail_state.dart';

/// Bloc for one opened coin. Detail info and chart are loaded and tracked
/// separately, so a failed chart doesn't hide the detail (and vice versa).
class CoinDetailBloc extends Bloc<CoinDetailEvent, CoinDetailState> {
  CoinDetailBloc(this._getDetail, this._getChart, {required this.coinId})
      : super(const CoinDetailState()) {
    on<CoinDetailStarted>(_onStarted);
    on<CoinChartRangeChanged>(_onRangeChanged);
  }

  final GetCoinDetailUseCase _getDetail;
  final GetCoinChartUseCase _getChart;

  /// Public so widgets (e.g. the watchlist star) can read which coin this is.
  final String coinId;

  /// First load (and the retry button): reset both sections to loading, then
  /// fetch detail and chart in parallel using the current range.
  Future<void> _onStarted(
    CoinDetailStarted event,
    Emitter<CoinDetailState> emit,
  ) async {
    emit(state.copyWith(
      detailStatus: SectionStatus.loading,
      chartStatus: SectionStatus.loading,
    ));
    // Load both at the same time; each updates its own part of the state.
    await Future.wait([
      _loadDetail(emit),
      _loadChart(emit, state.chartRange),
    ]);
  }

  /// User tapped a range chip: remember it and reload only the chart.
  Future<void> _onRangeChanged(
    CoinChartRangeChanged event,
    Emitter<CoinDetailState> emit,
  ) async {
    emit(state.copyWith(
      chartRange: event.range,
      chartStatus: SectionStatus.loading,
    ));
    await _loadChart(emit, event.range);
  }

  /// Loads the coin info. Known errors (AppFailure) show their own message;
  /// anything unexpected falls back to a generic message.
  Future<void> _loadDetail(Emitter<CoinDetailState> emit) async {
    try {
      final detail = await _getDetail(coinId);
      emit(state.copyWith(detailStatus: SectionStatus.success, detail: detail));
    } on AppFailure catch (f) {
      emit(state.copyWith(
          detailStatus: SectionStatus.failure, detailError: f.message));
    } catch (_) {
      emit(state.copyWith(
        detailStatus: SectionStatus.failure,
        detailError: const UnknownFailure().message,
      ));
    }
  }

  /// Loads chart points for [range], with the same error handling as above.
  Future<void> _loadChart(
    Emitter<CoinDetailState> emit,
    ChartRange range,
  ) async {
    try {
      final points = await _getChart(coinId, range);
      emit(state.copyWith(chartStatus: SectionStatus.success, chartPoints: points));
    } on AppFailure catch (f) {
      emit(state.copyWith(
          chartStatus: SectionStatus.failure, chartError: f.message));
    } catch (_) {
      emit(state.copyWith(
        chartStatus: SectionStatus.failure,
        chartError: const UnknownFailure().message,
      ));
    }
  }
}