// lib/feature/market/presentation/bloc/coin_list_state.dart
import 'package:equatable/equatable.dart';

import 'package:crypto_research_app/feature/market/domain/entity/coin_entity.dart';
import 'package:crypto_research_app/feature/market/domain/entity/coin_filter.dart';
import 'package:crypto_research_app/feature/market/domain/entity/coin_sort.dart';

/// Status of the FIRST load. Refresh and load-more use the flags below so the
/// existing list stays on screen.
enum CoinListStatus { loading, success, failure }

/// State of the Markets tab. It stores the raw coin list plus the user's
/// search / sort / filter choices; `visibleCoins` combines them.
class CoinListState extends Equatable {
  const CoinListState({
    this.status = CoinListStatus.loading,
    this.allCoins = const [],
    this.query = '',
    this.sort = CoinSort.marketCap,
    this.filter = CoinFilter.all,
    this.isRefreshing = false,
    this.errorMessage,
    this.currentPage = 1,
    this.isLoadingMore = false,
    this.hasReachedEnd = false,
  });

  final CoinListStatus status;
  final List<CoinEntity> allCoins; // exactly what the API returned
  final String query;
  final CoinSort sort;
  final CoinFilter filter;
  final bool isRefreshing;
  final String? errorMessage;
  final int currentPage; // the last page we loaded
  final bool isLoadingMore;
  final bool hasReachedEnd; // the API has no more coins for us

  /// What the screen shows: allCoins -> filter -> search -> sort.
  /// Works only on the coins loaded so far.
  List<CoinEntity> get visibleCoins {
    final q = query.trim().toLowerCase();
    final list = allCoins.where((c) {
      // Gainers = above 0%, Losers = below 0%. A missing change counts as 0,
      // so such coins appear only under "All".
      final change = c.priceChange24h ?? 0;
      if (filter == CoinFilter.gainers && change <= 0) return false;
      if (filter == CoinFilter.losers && change >= 0) return false;
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) ||
          c.symbol.toLowerCase().contains(q);
    }).toList();
    list.sort(_compare);
    return list;
  }

  /// Comparison used for the selected sort. Coins with a missing value are
  /// pushed to the end of the list (large/small fallback numbers).
  int _compare(CoinEntity a, CoinEntity b) {
    switch (sort) {
      case CoinSort.marketCap:
        // Lowest rank number first (rank 1 = biggest market cap).
        return (a.marketCapRank ?? 1 << 30).compareTo(
          b.marketCapRank ?? 1 << 30,
        );
      case CoinSort.priceHighToLow:
        return b.currentPrice.compareTo(a.currentPrice);
      case CoinSort.priceLowToHigh:
        return a.currentPrice.compareTo(b.currentPrice);
      case CoinSort.changeHighToLow:
        return (b.priceChange24h ?? -1e9).compareTo(a.priceChange24h ?? -1e9);
      case CoinSort.changeLowToHigh:
        return (a.priceChange24h ?? 1e9).compareTo(b.priceChange24h ?? 1e9);
      case CoinSort.volume:
        return b.totalVolume.compareTo(a.totalVolume);
    }
  }

  /// Returns a copy with only the given fields changed.
  /// Use `clearError: true` to reset the error message (passing null would
  /// keep the old one).
  CoinListState copyWith({
    CoinListStatus? status,
    List<CoinEntity>? allCoins,
    String? query,
    CoinSort? sort,
    CoinFilter? filter,
    bool? isRefreshing,
    String? errorMessage,
    bool clearError = false,
    int? currentPage,
    bool? isLoadingMore,
    bool? hasReachedEnd,
  }) {
    return CoinListState(
      status: status ?? this.status,
      allCoins: allCoins ?? this.allCoins,
      query: query ?? this.query,
      sort: sort ?? this.sort,
      filter: filter ?? this.filter,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      currentPage: currentPage ?? this.currentPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
    );
  }

  @override
  List<Object?> get props => [
    status,
    allCoins,
    query,
    sort,
    filter,
    isRefreshing,
    errorMessage,
    currentPage,
    isLoadingMore,
    hasReachedEnd,
  ];
}