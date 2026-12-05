// lib/feature/market_stats/presentation/bloc/market_stats_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:crypto_research_app/core/failure/app_failure.dart';
import 'package:crypto_research_app/feature/market_stats/domain/usecase/get_global_stats_usecase.dart';
import 'package:crypto_research_app/feature/market_stats/domain/usecase/get_market_movers_usecase.dart';
import 'package:crypto_research_app/feature/market_stats/domain/usecase/get_trending_coins_usecase.dart';
import 'market_stats_event.dart';
import 'market_stats_state.dart';

/// Bloc for the Stats tab. Global stats, trending coins and market movers are
/// loaded in parallel and tracked as independent sections, so one failed
/// request doesn't hide the others.
class MarketStatsBloc extends Bloc<MarketStatsEvent, MarketStatsState> {
  MarketStatsBloc(this._getGlobal, this._getTrending, this._getMovers)
      : super(const MarketStatsState()) {
    // First load / retry: switch every section to loading (old data is kept
    // by asLoading), then fetch everything.
    on<MarketStatsStarted>((event, emit) async {
      emit(state.copyWith(
        global: state.global.asLoading(),
        trending: state.trending.asLoading(),
        movers: state.movers.asLoading(),
      ));
      await _loadAll(emit);
    });

    // Pull-to-refresh: the screen stays as is. `isRefreshing` lets the
    // RefreshIndicator know when to hide its spinner.
    on<MarketStatsRefreshed>((event, emit) async {
      emit(state.copyWith(isRefreshing: true));
      await _loadAll(emit);
      emit(state.copyWith(isRefreshing: false));
    });
  }

  final GetGlobalStatsUseCase _getGlobal;
  final GetTrendingCoinsUseCase _getTrending;
  final GetMarketMoversUseCase _getMovers;

  // All three load at the same time; each one updates only its own section.
  Future<void> _loadAll(Emitter<MarketStatsState> emit) async {
    await Future.wait([
      _loadGlobal(emit),
      _loadTrending(emit),
      _loadMovers(emit),
    ]);
  }

  /// On success the section gets the new data; on failure it keeps its old
  /// data (if any) and stores the error message. The same pattern is used by
  /// the next two methods.
  Future<void> _loadGlobal(Emitter<MarketStatsState> emit) async {
    try {
      final value = await _getGlobal();
      emit(state.copyWith(global: state.global.loaded(value)));
    } catch (e) {
      emit(state.copyWith(global: state.global.failed(_message(e))));
    }
  }

  Future<void> _loadTrending(Emitter<MarketStatsState> emit) async {
    try {
      final value = await _getTrending();
      emit(state.copyWith(trending: state.trending.loaded(value)));
    } catch (e) {
      emit(state.copyWith(trending: state.trending.failed(_message(e))));
    }
  }

  Future<void> _loadMovers(Emitter<MarketStatsState> emit) async {
    try {
      final value = await _getMovers();
      emit(state.copyWith(movers: state.movers.loaded(value)));
    } catch (e) {
      emit(state.copyWith(movers: state.movers.failed(_message(e))));
    }
  }

  /// Known failures show their own message; anything else gets a generic one.
  String _message(Object e) =>
      e is AppFailure ? e.message : const UnknownFailure().message;
}