// lib/feature/watchlist/presentation/widgets/watch_star_button.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:crypto_research_app/feature/watchlist/presentation/bloc/watchlist_cubit.dart';

/// Star icon button that adds/removes one coin from the watchlist.
/// Used on the Markets, Trending, Gainers/Losers, Watchlist and Detail
/// screens. All of them read the same WatchlistCubit, so they always agree.
class WatchStarButton extends StatelessWidget {
  const WatchStarButton({super.key, required this.coinId});

  final String coinId;

  @override
  Widget build(BuildContext context) {
    // Rebuild only when THIS coin's watched status changes.
    final watched =
        context.select((WatchlistCubit c) => c.state.contains(coinId));
    return IconButton(
      tooltip: watched ? 'Remove from watchlist' : 'Add to watchlist',
      visualDensity: VisualDensity.compact,
      icon: Icon(
        watched ? Icons.star : Icons.star_border,
        // Gold when starred; default icon color otherwise.
        color: watched ? const Color(0xFFFFC107) : null,
      ),
      onPressed: () => context.read<WatchlistCubit>().toggle(coinId),
    );
  }
}