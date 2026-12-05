// lib/feature/market/presentation/bloc/coin_list_event.dart
import 'package:crypto_research_app/feature/market/domain/entity/coin_filter.dart';
import 'package:crypto_research_app/feature/market/domain/entity/coin_sort.dart';

/// Events the Markets tab sends to CoinListBloc.
sealed class CoinListEvent {
  const CoinListEvent();
}

/// Load the first page (screen opened or "Try again" tapped).
class CoinListStarted extends CoinListEvent {
  const CoinListStarted();
}

/// Pull-to-refresh.
class CoinListRefreshed extends CoinListEvent {
  const CoinListRefreshed();
}

/// Search text changed.
class CoinListQueryChanged extends CoinListEvent {
  const CoinListQueryChanged(this.query);
  final String query;
}

/// A sort option was picked from the menu.
class CoinListSortChanged extends CoinListEvent {
  const CoinListSortChanged(this.sort);
  final CoinSort sort;
}

/// A filter chip (All / Gainers / Losers) was tapped.
class CoinListFilterChanged extends CoinListEvent {
  const CoinListFilterChanged(this.filter);
  final CoinFilter filter;
}

/// Fetch the next page (user scrolled near the bottom or tapped the button).
class CoinListLoadMore extends CoinListEvent {
  const CoinListLoadMore();
}