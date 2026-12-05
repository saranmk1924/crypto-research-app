// lib/feature/market_stats/presentation/bloc/market_stats_state.dart
import 'package:equatable/equatable.dart';

import 'package:crypto_research_app/core/utils/section_state.dart';
import 'package:crypto_research_app/feature/market_stats/domain/entity/global_stats_entity.dart';
import 'package:crypto_research_app/feature/market_stats/domain/entity/market_movers.dart';
import 'package:crypto_research_app/feature/market_stats/domain/entity/trending_coin_entity.dart';

/// State of the Stats tab: one SectionState per independently loaded part.
/// (`movers` feeds both the gainers and the losers sections.)
class MarketStatsState extends Equatable {
  const MarketStatsState({
    this.global = const SectionState(),
    this.trending = const SectionState(),
    this.movers = const SectionState(),
    this.isRefreshing = false,
  });

  final SectionState<GlobalStatsEntity> global;
  final SectionState<List<TrendingCoinEntity>> trending;
  final SectionState<MarketMovers> movers;

  /// True while a pull-to-refresh is running.
  final bool isRefreshing;

  /// Returns a copy with only the given fields changed.
  MarketStatsState copyWith({
    SectionState<GlobalStatsEntity>? global,
    SectionState<List<TrendingCoinEntity>>? trending,
    SectionState<MarketMovers>? movers,
    bool? isRefreshing,
  }) {
    return MarketStatsState(
      global: global ?? this.global,
      trending: trending ?? this.trending,
      movers: movers ?? this.movers,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [global, trending, movers, isRefreshing];
}