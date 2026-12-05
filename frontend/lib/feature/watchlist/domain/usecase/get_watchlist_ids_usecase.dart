// lib/feature/watchlist/domain/usecase/get_watchlist_ids_usecase.dart
import 'package:crypto_research_app/feature/watchlist/domain/repository/watchlist_repository.dart';

/// Use case: read the saved watchlist ids. Synchronous because local storage
/// is read instantly; used to set the initial state of WatchlistCubit.
class GetWatchlistIdsUseCase {
  const GetWatchlistIdsUseCase(this._repository);
  final WatchlistRepository _repository;

  List<String> call() => _repository.getIds();
}