// lib/feature/watchlist/presentation/pages/watchlist_page.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:crypto_research_app/core/common_widget/empty_view.dart';
import 'package:crypto_research_app/core/common_widget/error_view.dart';
import 'package:crypto_research_app/core/common_widget/loading_list.dart';
import 'package:crypto_research_app/core/common_widget/theme_toggle_button.dart';
import 'package:crypto_research_app/core/dependencies/injection.dart';
import 'package:crypto_research_app/feature/market/presentation/widgets/coin_tile.dart';
import 'package:crypto_research_app/feature/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:crypto_research_app/feature/watchlist/presentation/bloc/watchlist_cubit.dart';
import 'package:crypto_research_app/feature/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:crypto_research_app/feature/watchlist/presentation/bloc/watchlist_state.dart';
import 'package:crypto_research_app/feature/watchlist/presentation/widgets/watch_star_button.dart';

/// Watchlist tab (the /watchlist route).
/// Creates the WatchlistBloc and starts it with the ids currently saved in
/// the shared WatchlistCubit.
class WatchlistPage extends StatelessWidget {
  const WatchlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<WatchlistBloc>()
            ..add(WatchlistStarted(context.read<WatchlistCubit>().state)),
      child: const _WatchlistView(),
    );
  }
}

/// Screen layout: app bar plus a body that reacts to two things:
///  - WatchlistCubit (which ids are starred, changes from anywhere in the app)
///  - WatchlistBloc  (the loaded coin data for those ids)
class _WatchlistView extends StatelessWidget {
  const _WatchlistView();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WatchlistBloc>();

    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        title: Row(
          children: [
            // App logo shown in a circle.
            CircleAvatar(
              radius: 20,
              backgroundColor: Theme.of(context).colorScheme.surface,
              child: ClipOval(
                child: Image.asset(
                  'assets/app_icon.png',
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Watchlist',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
        actions: const [ThemeToggleButton()],
      ),
      // Whenever the starred ids change anywhere, tell this screen's bloc.
      // This keeps the tab in sync even though it stays alive in the
      // bottom-navigation stack.
      body: BlocListener<WatchlistCubit, List<String>>(
        listener: (_, ids) => bloc.add(WatchlistIdsChanged(ids)),
        child: BlocConsumer<WatchlistBloc, WatchlistState>(
          // Snackbar for a failed refresh/update while old data is on screen
          // (a failed FIRST load uses the full ErrorView instead).
          listenWhen: (p, c) =>
              p.errorMessage != c.errorMessage &&
              c.errorMessage != null &&
              c.status == WatchlistStatus.success,
          listener: (context, state) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          },
          builder: (context, state) {
            switch (state.status) {
              case WatchlistStatus.loading:
                return const LoadingList();
              case WatchlistStatus.failure:
                return ErrorView(
                  message: state.errorMessage ?? 'Something went wrong.',
                  // Retry uses the latest saved ids from the cubit.
                  onRetry: () => bloc.add(
                    WatchlistStarted(context.read<WatchlistCubit>().state),
                  ),
                );
              case WatchlistStatus.success:
                if (state.coins.isEmpty) {
                  return const EmptyView(
                    icon: Icons.star_border,
                    message: 'Your watchlist is empty.\nTap the star on any coin to add it.',
                  );
                }
                return RefreshIndicator(
                  // Keep the spinner visible until the bloc finishes refreshing.
                  onRefresh: () async {
                    bloc.add(
                      WatchlistRefreshed(context.read<WatchlistCubit>().state),
                    );
                    await bloc.stream.firstWhere((s) => !s.isRefreshing);
                  },
                  child: ListView.separated(
                    // Needed so pull-to-refresh works even with few items.
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: state.coins.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final coin = state.coins[i];
                      return CoinTile(
                        coin: coin,
                        trailing: WatchStarButton(coinId: coin.id),
                        onTap: () => context.push('/coin/${coin.id}'),
                      );
                    },
                  ),
                );
            }
          },
        ),
      ),
    );
  }
}