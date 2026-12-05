// lib/feature/watchlist/presentation/bloc/watchlist_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:crypto_research_app/core/failure/app_failure.dart';
import 'package:crypto_research_app/feature/market/domain/usecase/get_coins_usecase.dart';
import 'watchlist_event.dart';
import 'watchlist_state.dart';

/// Bloc behind the Watchlist tab. It does NOT store which coins are starred
/// (WatchlistCubit does that); it loads the market data for those ids using
/// GetCoinsUseCase with the `ids` filter.
class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  WatchlistBloc(this._getCoins) : super(const WatchlistState()) {
    // First load / retry: show the skeleton, then fetch.
    on<WatchlistStarted>((e, emit) async {
      emit(state.copyWith(status: WatchlistStatus.loading, clearError: true));
      await _load(e.ids, emit);
    });
    // Pull-to-refresh: keep the list visible while reloading.
    on<WatchlistRefreshed>((e, emit) async {
      emit(state.copyWith(isRefreshing: true, clearError: true));
      await _load(e.ids, emit);
    });
    on<WatchlistIdsChanged>(_onIdsChanged);
  }

  final GetCoinsUseCase _getCoins;

  /// Called when a star is toggled anywhere in the app.
  /// Avoids a network call when possible.
  Future<void> _onIdsChanged(
    WatchlistIdsChanged event,
    Emitter<WatchlistState> emit,
  ) async {
    final loaded = state.coins.map((c) => c.id).toSet();
    // True when every id in the new list is already loaded, i.e. a coin was
    // only removed.
    final onlyRemoved = event.ids.every(loaded.contains);

    if (state.status == WatchlistStatus.success && onlyRemoved) {
      // A coin was removed: no need to call the API, just drop it from the list.
      emit(state.copyWith(
        coins: state.coins.where((c) => event.ids.contains(c.id)).toList(),
      ));
      return;
    }
    // A new coin was added (from another tab): we need its data.
    await _load(event.ids, emit);
  }

  /// Fetches the coins for [ids] and keeps them in the order they were starred.
  Future<void> _load(List<String> ids, Emitter<WatchlistState> emit) async {
    // Empty watchlist: skip the API call and show the empty state.
    if (ids.isEmpty) {
      emit(state.copyWith(
        status: WatchlistStatus.success,
        coins: const [],
        isRefreshing: false,
        clearError: true,
      ));
      return;
    }
    try {
      final coins = await _getCoins(ids: ids, perPage: 100);
      // The API returns coins in market-cap order; re-sort them to match the
      // order of the saved ids.
      final position = {for (var i = 0; i < ids.length; i++) ids[i]: i};
      coins.sort((a, b) => position[a.id]!.compareTo(position[b.id]!));
      emit(state.copyWith(
        status: WatchlistStatus.success,
        coins: coins,
        isRefreshing: false,
        clearError: true,
      ));
    } on AppFailure catch (f) {
      _fail(emit, f.message);
    } catch (_) {
      _fail(emit, const UnknownFailure().message);
    }
  }

  /// No data yet -> full error screen.
  /// Data already shown -> keep it and report the error as a snackbar.
  void _fail(Emitter<WatchlistState> emit, String message) {
    if (state.coins.isEmpty) {
      emit(state.copyWith(
        status: WatchlistStatus.failure,
        isRefreshing: false,
        errorMessage: message,
      ));
    } else {
      emit(state.copyWith(isRefreshing: false, errorMessage: message));
    }
  }
}