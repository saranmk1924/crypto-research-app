// lib/feature/watchlist/domain/repository/watchlist_repository.dart

/// Domain contract for the saved watchlist (a list of coin ids).
abstract class WatchlistRepository {
  List<String> getIds();

  /// Adds the coin if missing, removes it if present. Returns the new list.
  Future<List<String>> toggle(String coinId);
}