import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:crypto_research_app/core/failure/app_failure.dart';
import 'package:crypto_research_app/feature/market/domain/usecase/get_coins_usecase.dart';
import 'watchlist_event.dart';
import 'watchlist_state.dart';

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  WatchlistBloc(this._getCoins) : super(const WatchlistState()) {
    on<WatchlistStarted>((e, emit) async {
      emit(state.copyWith(status: WatchlistStatus.loading, clearError: true));
      await _load(e.ids, emit);
    });
    on<WatchlistRefreshed>((e, emit) async {
      emit(state.copyWith(isRefreshing: true, clearError: true));
      await _load(e.ids, emit);
    });
    on<WatchlistIdsChanged>(_onIdsChanged);
  }

  final GetCoinsUseCase _getCoins;

  Future<void> _onIdsChanged(
    WatchlistIdsChanged event,
    Emitter<WatchlistState> emit,
  ) async {
    final loaded = state.coins.map((c) => c.id).toSet();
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

  Future<void> _load(List<String> ids, Emitter<WatchlistState> emit) async {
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