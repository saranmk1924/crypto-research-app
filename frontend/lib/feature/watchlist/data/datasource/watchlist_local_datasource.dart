// lib/feature/watchlist/data/datasource/watchlist_local_datasource.dart
import 'package:hive/hive.dart';

/// Contract for reading and saving the watched coin ids on the device.
abstract class WatchlistLocalDataSource {
  List<String> getIds();
  Future<void> saveIds(List<String> ids);
}

/// Hive implementation. Only coin ids are stored (not full coin data); the
/// prices are fetched from the backend each time the Watchlist tab loads.
class WatchlistLocalDataSourceImpl implements WatchlistLocalDataSource {
  WatchlistLocalDataSourceImpl(this._box);

  /// The 'watchlist' Hive box opened in setupDependencies().
  final Box _box;

  static const _key = 'ids';

  /// Hive returns a plain List, so it is copied into a typed List of String.
  /// Defaults to an empty list on first launch.
  @override
  List<String> getIds() =>
      List<String>.from(_box.get(_key, defaultValue: <String>[]) as List);

  @override
  Future<void> saveIds(List<String> ids) => _box.put(_key, ids);
}