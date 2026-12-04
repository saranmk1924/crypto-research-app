import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:crypto_research_app/core/failure/app_failure.dart';
import 'package:crypto_research_app/feature/market/domain/usecase/get_coins_usecase.dart';

import 'coin_list_event.dart';
import 'coin_list_state.dart';

class CoinListBloc extends Bloc<CoinListEvent, CoinListState> {
  CoinListBloc(this._getCoins) : super(const CoinListState()) {
    on<CoinListStarted>(_onStarted);
    on<CoinListRefreshed>(_onRefreshed);
    on<CoinListQueryChanged>((e, emit) => emit(state.copyWith(query: e.query)));
    on<CoinListSortChanged>((e, emit) => emit(state.copyWith(sort: e.sort)));
    on<CoinListFilterChanged>(
      (e, emit) => emit(state.copyWith(filter: e.filter)),
    );
    on<CoinListLoadMore>(_onLoadMore);
  }

  final GetCoinsUseCase _getCoins;
  static const pageSize = 100;
  static const maxCoins = 1000;
  static const maxPages = maxCoins ~/ pageSize; // 10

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
      final coins = await _getCoins(perPage: pageSize);
      emit(
        state.copyWith(
          status: CoinListStatus.success,
          allCoins: coins,
          currentPage: 1,
          hasReachedEnd: coins.length < pageSize,
          isRefreshing: false,
          isLoadingMore: false,
          clearError: true,
        ),
      );
    } on AppFailure catch (f) {
      _fail(emit, f.message);
    } catch (_) {
      _fail(emit, const UnknownFailure().message);
    }
  }

  Future<void> _onLoadMore(
    CoinListLoadMore event,
    Emitter<CoinListState> emit,
  ) async {
    // The scroll listener fires many times, so ignore calls that make no sense.
    if (state.status != CoinListStatus.success ||
        state.isLoadingMore ||
        state.isRefreshing ||
        state.hasReachedEnd) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true, clearError: true));
    try {
      final nextPage = state.currentPage + 1;
      final coins = await _getCoins(page: nextPage, perPage: pageSize);

      // Ranks shift between requests, so a coin can appear on two pages.
      final known = state.allCoins.map((c) => c.id).toSet();
      final fresh = coins.where((c) => !known.contains(c.id)).toList();

      emit(
        state.copyWith(
          allCoins: [...state.allCoins, ...fresh],
          currentPage: nextPage,
          isLoadingMore: false,
          hasReachedEnd: coins.length < pageSize || nextPage >= maxPages,
        ),
      );
    } on AppFailure catch (f) {
      emit(state.copyWith(isLoadingMore: false, errorMessage: f.message));
    } catch (_) {
      emit(
        state.copyWith(
          isLoadingMore: false,
          errorMessage: const UnknownFailure().message,
        ),
      );
    }
  }

  // First load failed -> full error screen.
  // Refresh failed -> keep the old data and show the message as a snackbar.
  void _fail(Emitter<CoinListState> emit, String message) {
    if (state.allCoins.isEmpty) {
      emit(
        state.copyWith(
          status: CoinListStatus.failure,
          isRefreshing: false,
          errorMessage: message,
        ),
      );
    } else {
      emit(state.copyWith(isRefreshing: false, errorMessage: message));
    }
  }
}
