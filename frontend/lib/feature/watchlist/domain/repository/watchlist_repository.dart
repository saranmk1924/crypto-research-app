abstract class WatchlistRepository {
  List<String> getIds();

  /// Adds the coin if missing, removes it if present. Returns the new list.
  Future<List<String>> toggle(String coinId);
}