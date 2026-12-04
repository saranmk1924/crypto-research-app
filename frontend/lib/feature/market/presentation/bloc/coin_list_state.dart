import 'package:equatable/equatable.dart';

import 'package:crypto_research_app/feature/market/domain/entity/coin_entity.dart';
import 'package:crypto_research_app/feature/market/domain/entity/coin_filter.dart';
import 'package:crypto_research_app/feature/market/domain/entity/coin_sort.dart';

enum CoinListStatus { loading, success, failure }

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
  List<CoinEntity> get visibleCoins {
    final q = query.trim().toLowerCase();
    final list = allCoins.where((c) {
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

  int _compare(CoinEntity a, CoinEntity b) {
    switch (sort) {
      case CoinSort.marketCap:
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
