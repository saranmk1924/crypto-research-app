import 'package:crypto_research_app/feature/watchlist/data/datasource/watchlist_local_datasource.dart';
import 'package:crypto_research_app/feature/watchlist/domain/repository/watchlist_repository.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  WatchlistRepositoryImpl(this._local);
  final WatchlistLocalDataSource _local;

  @override
  List<String> getIds() => _local.getIds();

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