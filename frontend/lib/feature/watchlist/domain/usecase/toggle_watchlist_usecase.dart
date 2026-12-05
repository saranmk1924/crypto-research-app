// lib/feature/watchlist/domain/usecase/toggle_watchlist_usecase.dart
import 'package:crypto_research_app/feature/watchlist/domain/repository/watchlist_repository.dart';

/// Use case: add or remove one coin from the watchlist (star tap).
/// Returns the updated list of ids.
class ToggleWatchlistUseCase {
  const ToggleWatchlistUseCase(this._repository);
  final WatchlistRepository _repository;

  Future<List<String>> call(String coinId) => _repository.toggle(coinId);
}