import 'package:equatable/equatable.dart';

import 'package:crypto_research_app/core/utils/section_state.dart';
import 'package:crypto_research_app/feature/market_stats/domain/entity/global_stats_entity.dart';
import 'package:crypto_research_app/feature/market_stats/domain/entity/market_movers.dart';
import 'package:crypto_research_app/feature/market_stats/domain/entity/trending_coin_entity.dart';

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
  final bool isRefreshing;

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