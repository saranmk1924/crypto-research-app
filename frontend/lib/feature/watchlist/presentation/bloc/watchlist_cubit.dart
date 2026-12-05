// lib/feature/watchlist/presentation/bloc/watchlist_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:crypto_research_app/feature/watchlist/domain/usecase/get_watchlist_ids_usecase.dart';
import 'package:crypto_research_app/feature/watchlist/domain/usecase/toggle_watchlist_usecase.dart';

/// App-wide: the state is simply the list of watched coin ids.
/// It is a singleton (see injection.dart) provided at the root of the app, so
/// every star button and the Watchlist tab always read the same data.
class WatchlistCubit extends Cubit<List<String>> {
  // The initial state is whatever was saved on the device.
  WatchlistCubit(GetWatchlistIdsUseCase getIds, this._toggle) : super(getIds());

  final ToggleWatchlistUseCase _toggle;

  /// Adds or removes the coin, then publishes the new list to all listeners.
  Future<void> toggle(String coinId) async {
    emit(await _toggle(coinId));
  }
}