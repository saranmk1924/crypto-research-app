import 'package:crypto_research_app/feature/watchlist/domain/repository/watchlist_repository.dart';

class ToggleWatchlistUseCase {
  const ToggleWatchlistUseCase(this._repository);
  final WatchlistRepository _repository;

  Future<List<String>> call(String coinId) => _repository.toggle(coinId);
}