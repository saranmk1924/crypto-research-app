import 'package:equatable/equatable.dart';

import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_point.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_range.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/coin_detail_entity.dart';

enum SectionStatus { loading, success, failure }

class CoinDetailState extends Equatable {
  const CoinDetailState({
    this.detailStatus = SectionStatus.loading,
    this.detail,
    this.detailError,
    this.chartStatus = SectionStatus.loading,
    this.chartPoints = const [],
    this.chartRange = ChartRange.day7,
    this.chartError,
  });

  final SectionStatus detailStatus;
  final CoinDetailEntity? detail;
  final String? detailError;
  final SectionStatus chartStatus;
  final List<ChartPoint> chartPoints;
  final ChartRange chartRange;
  final String? chartError;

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