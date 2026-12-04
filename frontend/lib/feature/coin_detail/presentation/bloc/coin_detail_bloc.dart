import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:crypto_research_app/core/failure/app_failure.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_range.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/usecase/get_coin_chart_usecase.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/usecase/get_coin_detail_usecase.dart';
import 'coin_detail_event.dart';
import 'coin_detail_state.dart';

class CoinDetailBloc extends Bloc<CoinDetailEvent, CoinDetailState> {
  CoinDetailBloc(this._getDetail, this._getChart, {required this.coinId})
      : super(const CoinDetailState()) {
    on<CoinDetailStarted>(_onStarted);
    on<CoinChartRangeChanged>(_onRangeChanged);
  }

  final GetCoinDetailUseCase _getDetail;
  final GetCoinChartUseCase _getChart;
  final String coinId;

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