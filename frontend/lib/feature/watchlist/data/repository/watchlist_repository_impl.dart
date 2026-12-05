// lib/feature/watchlist/data/repository/watchlist_repository_impl.dart
import 'package:crypto_research_app/feature/watchlist/data/datasource/watchlist_local_datasource.dart';
import 'package:crypto_research_app/feature/watchlist/domain/repository/watchlist_repository.dart';

/// Implements the watchlist repository on top of local storage.
class WatchlistRepositoryImpl implements WatchlistRepository {
  WatchlistRepositoryImpl(this._local);
  final WatchlistLocalDataSource _local;

  @override
  List<String> getIds() => _local.getIds();

  /// Read the saved ids, flip this coin (add if missing, remove if present),
  /// save, and return the updated list. New coins are added at the end, so
  /// the Watchlist tab shows them in the order they were starred.
  @override
  Future<List<String>> toggle(String coinId) async {
    final ids = _local.getIds();
    if (ids.contains(coinId)) {
      ids.remove(coinId);
    } else {
      ids.add(coinId);
    }
    await _local.saveIds(ids);
    return ids;
  }
}