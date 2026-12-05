// lib/feature/coin_detail/presentation/bloc/coin_detail_state.dart
import 'package:equatable/equatable.dart';

import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_point.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_range.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/coin_detail_entity.dart';

/// Loading status of one section (detail or chart).
enum SectionStatus { loading, success, failure }

/// Screen state with two independent sections: coin detail and price chart.
/// Each has its own status and error message.
class CoinDetailState extends Equatable {
  const CoinDetailState({
    this.detailStatus = SectionStatus.loading,
    this.detail,
    this.detailError,
    this.chartStatus = SectionStatus.loading,
    this.chartPoints = const [],
    this.chartRange = ChartRange.day7, // default chart range is 7 days
    this.chartError,
  });

  // Detail section
  final SectionStatus detailStatus;
  final CoinDetailEntity? detail;
  final String? detailError;

  // Chart section
  final SectionStatus chartStatus;
  final List<ChartPoint> chartPoints;
  final ChartRange chartRange;
  final String? chartError;

  /// Returns a copy with only the given fields changed.
  /// Note: passing null keeps the old value, so an old error message stays in
  /// the state after a successful reload. That is harmless because the UI
  /// reads the error only when the status is `failure`.
  CoinDetailState copyWith({
    SectionStatus? detailStatus,
    CoinDetailEntity? detail,
    String? detailError,
    SectionStatus? chartStatus,
    List<ChartPoint>? chartPoints,
    ChartRange? chartRange,
    String? chartError,
  }) {
    return CoinDetailState(
      detailStatus: detailStatus ?? this.detailStatus,
      detail: detail ?? this.detail,
      detailError: detailError ?? this.detailError,
      chartStatus: chartStatus ?? this.chartStatus,
      chartPoints: chartPoints ?? this.chartPoints,
      chartRange: chartRange ?? this.chartRange,
      chartError: chartError ?? this.chartError,
    );
  }

  @override
  List<Object?> get props => [
        detailStatus, detail, detailError,
        chartStatus, chartPoints, chartRange, chartError,
      ];
}