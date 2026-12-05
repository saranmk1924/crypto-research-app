// lib/feature/watchlist/presentation/bloc/watchlist_event.dart

/// Events the Watchlist tab sends to WatchlistBloc. Each carries the current
/// starred ids (taken from WatchlistCubit).
sealed class WatchlistEvent {
  const WatchlistEvent();
}

/// First load, and "Try again".
class WatchlistStarted extends WatchlistEvent {
  const WatchlistStarted(this.ids);
  final List<String> ids;
}

/// Pull to refresh.
class WatchlistRefreshed extends WatchlistEvent {
  const WatchlistRefreshed(this.ids);
  final List<String> ids;
}

/// The user starred or unstarred a coin somewhere in the app.
class WatchlistIdsChanged extends WatchlistEvent {
  const WatchlistIdsChanged(this.ids);
  final List<String> ids;
}