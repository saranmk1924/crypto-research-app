import 'package:crypto_research_app/feature/watchlist/domain/repository/watchlist_repository.dart';

class GetWatchlistIdsUseCase {
  const GetWatchlistIdsUseCase(this._repository);
  final WatchlistRepository _repository;

  List<String> call() => _repository.getIds();
}