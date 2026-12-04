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