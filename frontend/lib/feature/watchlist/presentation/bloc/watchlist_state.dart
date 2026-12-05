// lib/feature/watchlist/presentation/bloc/watchlist_state.dart
import 'package:equatable/equatable.dart';

import 'package:crypto_research_app/feature/market/domain/entity/coin_entity.dart';

/// Status of the first load. Refresh uses `isRefreshing` so the list stays
/// on screen.
enum WatchlistStatus { loading, success, failure }

/// State of the Watchlist tab: the loaded coin data for the starred ids.
class WatchlistState extends Equatable {
  const WatchlistState({
    this.status = WatchlistStatus.loading,
    this.coins = const [],
    this.isRefreshing = false,
    this.errorMessage,
  });

  final WatchlistStatus status;
  final List<CoinEntity> coins; // in the order the coins were starred
  final bool isRefreshing;
  final String? errorMessage;

  /// Returns a copy with only the given fields changed.
  /// Use `clearError: true` to reset the error message (passing null would
  /// keep the old one).
  WatchlistState copyWith({
    WatchlistStatus? status,
    List<CoinEntity>? coins,
    bool? isRefreshing,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WatchlistState(
      status: status ?? this.status,
      coins: coins ?? this.coins,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, coins, isRefreshing, errorMessage];
}