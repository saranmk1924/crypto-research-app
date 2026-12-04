import 'package:equatable/equatable.dart';

import 'package:crypto_research_app/feature/market/domain/entity/coin_entity.dart';

enum WatchlistStatus { loading, success, failure }

class WatchlistState extends Equatable {
  const WatchlistState({
    this.status = WatchlistStatus.loading,
    this.coins = const [],
    this.isRefreshing = false,
    this.errorMessage,
  });

  final WatchlistStatus status;
  final List<CoinEntity> coins;
  final bool isRefreshing;
  final String? errorMessage;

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