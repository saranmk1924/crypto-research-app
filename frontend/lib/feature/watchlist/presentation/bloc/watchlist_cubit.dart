import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:crypto_research_app/feature/watchlist/domain/usecase/get_watchlist_ids_usecase.dart';
import 'package:crypto_research_app/feature/watchlist/domain/usecase/toggle_watchlist_usecase.dart';

/// App-wide: the state is simply the list of watched coin ids.
class WatchlistCubit extends Cubit<List<String>> {
  WatchlistCubit(GetWatchlistIdsUseCase getIds, this._toggle) : super(getIds());

  final ToggleWatchlistUseCase _toggle;

  Future<void> toggle(String coinId) async {
    emit(await _toggle(coinId));
  }
}