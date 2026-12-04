import 'package:crypto_research_app/feature/market/domain/entity/coin_filter.dart';
import 'package:crypto_research_app/feature/market/domain/entity/coin_sort.dart';

sealed class CoinListEvent {
  const CoinListEvent();
}

class CoinListStarted extends CoinListEvent {
  const CoinListStarted();
}

class CoinListRefreshed extends CoinListEvent {
  const CoinListRefreshed();
}

class CoinListQueryChanged extends CoinListEvent {
  const CoinListQueryChanged(this.query);
  final String query;
}

class CoinListSortChanged extends CoinListEvent {
  const CoinListSortChanged(this.sort);
  final CoinSort sort;
}

class CoinListFilterChanged extends CoinListEvent {
  const CoinListFilterChanged(this.filter);
  final CoinFilter filter;
}

class CoinListLoadMore extends CoinListEvent {
  const CoinListLoadMore();
}
