import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:crypto_research_app/feature/watchlist/presentation/bloc/watchlist_cubit.dart';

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
        color: watched ? const Color(0xFFFFC107) : null,
      ),
      onPressed: () => context.read<WatchlistCubit>().toggle(coinId),
    );
  }
}