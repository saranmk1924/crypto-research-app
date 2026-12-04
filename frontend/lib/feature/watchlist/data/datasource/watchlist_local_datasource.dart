import 'package:hive/hive.dart';

abstract class WatchlistLocalDataSource {
  List<String> getIds();
  Future<void> saveIds(List<String> ids);
}

class WatchlistLocalDataSourceImpl implements WatchlistLocalDataSource {
  WatchlistLocalDataSourceImpl(this._box);
  final Box _box;

  static const _key = 'ids';

  @override
  List<String> getIds() =>
      List<String>.from(_box.get(_key, defaultValue: <String>[]) as List);

  @override
  Future<void> saveIds(List<String> ids) => _box.put(_key, ids);
}