import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:crypto_research_app/core/failure/app_failure.dart';
import 'package:crypto_research_app/feature/market/domain/usecase/get_coins_usecase.dart';
import 'coin_list_event.dart';
import 'coin_list_state.dart';

class CoinListBloc extends Bloc<CoinListEvent, CoinListState> {
  CoinListBloc(this._getCoins) : super(const CoinListState()) {
    on<CoinListStarted>(_onStarted);
    on<CoinListRefreshed>(_onRefreshed);
    on<CoinListQueryChanged>(
      (e, emit) => emit(state.copyWith(query: e.query)),
    );
    on<CoinListSortChanged>(
      (e, emit) => emit(state.copyWith(sort: e.sort)),
    );
    on<CoinListFilterChanged>(
      (e, emit) => emit(state.copyWith(filter: e.filter)),
    );
  }

  final GetCoinsUseCase _getCoins;

  Future<void> _onStarted(
    CoinListStarted event,
    Emitter<CoinListState> emit,
  ) async {
    emit(state.copyWith(status: CoinListStatus.loading, clearError: true));
    await _load(emit);
  }

  Future<void> _onRefreshed(
    CoinListRefreshed event,
    Emitter<CoinListState> emit,
  ) async {
    emit(state.copyWith(isRefreshing: true, clearError: true));
    await _load(emit);
  }

  Future<void> _load(Emitter<CoinListState> emit) async {
    try {
      final coins = await _getCoins(perPage: 100);
      emit(state.copyWith(
        status: CoinListStatus.success,
        allCoins: coins,
        isRefreshing: false,
        clearError: true,
      ));
    } on AppFailure catch (f) {
      _fail(emit, f.message);
    } catch (_) {
      _fail(emit, const UnknownFailure().message);
    }
  }

  // First load failed -> full error screen.
  // Refresh failed -> keep the old data and show the message as a snackbar.
  void _fail(Emitter<CoinListState> emit, String message) {
    if (state.allCoins.isEmpty) {
      emit(state.copyWith(
        status: CoinListStatus.failure,
        isRefreshing: false,
        errorMessage: message,
      ));
    } else {
      emit(state.copyWith(isRefreshing: false, errorMessage: message));
    }
  }
}