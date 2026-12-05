// lib/feature/market/presentation/pages/coin_list_page.dart
import 'package:crypto_research_app/core/common_widget/theme_toggle_button.dart';
import 'package:crypto_research_app/feature/watchlist/presentation/widgets/watch_star_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:crypto_research_app/core/common_widget/empty_view.dart';
import 'package:crypto_research_app/core/common_widget/error_view.dart';
import 'package:crypto_research_app/core/common_widget/loading_list.dart';
import 'package:crypto_research_app/core/dependencies/injection.dart';
import 'package:crypto_research_app/feature/market/domain/entity/coin_filter.dart';
import 'package:crypto_research_app/feature/market/domain/entity/coin_sort.dart';
import 'package:crypto_research_app/feature/market/presentation/bloc/coin_list_bloc.dart';
import 'package:crypto_research_app/feature/market/presentation/bloc/coin_list_event.dart';
import 'package:crypto_research_app/feature/market/presentation/bloc/coin_list_state.dart';
import 'package:crypto_research_app/feature/market/presentation/widgets/coin_tile.dart';

/// Markets tab (the /markets route).
/// Creates the CoinListBloc and starts loading the first page of coins.
class CoinListPage extends StatelessWidget {
  const CoinListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // GetIt factory: a fresh bloc for this screen.
      create: (_) => getIt<CoinListBloc>()..add(const CoinListStarted()),
      child: const _CoinListView(),
    );
  }
}

/// Screen layout: app bar, search/filter/sort controls, the list, and the
/// "Powered by CoinGecko" attribution at the bottom.
class _CoinListView extends StatelessWidget {
  const _CoinListView();

  @override
  Widget build(BuildContext context) {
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
                'Markets',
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
      body: Column(
        children: [
          const _Controls(),
          // The list takes all remaining height.
          const Expanded(child: _CoinListBody()),
          // Required CoinGecko attribution.
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              'Powered by CoinGecko',
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Search box, filter chips (All / Gainers / Losers) and the sort menu.
/// All of them only send events to the bloc; the filtering itself happens in
/// CoinListState.visibleCoins.
class _Controls extends StatelessWidget {
  const _Controls();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CoinListBloc>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 0),
      child: Column(
        children: [
          // Search runs on every keystroke against the coins loaded so far.
          TextField(
            onChanged: (v) => bloc.add(CoinListQueryChanged(v)),
            decoration: InputDecoration(
              hintText: 'Search coins',
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          // Rebuild only when the selected filter or sort changes, so typing
          // in the search box doesn't rebuild the chips.
          BlocBuilder<CoinListBloc, CoinListState>(
            buildWhen: (p, c) => p.filter != c.filter || p.sort != c.sort,
            builder: (context, state) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        children: [
                          for (final f in CoinFilter.values)
                            ChoiceChip(
                              label: Text(
                                f.label,
                                style: const TextStyle(fontSize: 14),
                              ),
                              selected: state.filter == f,
                              checkmarkColor: Colors.white,
                              iconTheme: const IconThemeData(
                                size: 14,
                                color: Colors.white,
                              ),
                              labelPadding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 3,
                              ),
                              visualDensity: VisualDensity.compact,
                              onSelected: (_) =>
                                  bloc.add(CoinListFilterChanged(f)),
                            ),
                        ],
                      ),
                    ),
                    // Sort menu; the current choice is highlighted.
                    PopupMenuButton<CoinSort>(
                      tooltip: 'Sort',
                      icon: const Icon(Icons.sort),
                      initialValue: state.sort,
                      onSelected: (s) => bloc.add(CoinListSortChanged(s)),
                      itemBuilder: (_) => [
                        for (final s in CoinSort.values)
                          PopupMenuItem(value: s, child: Text(s.label)),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// The list area. Shows loading skeleton, error view, empty view or the
/// coin list depending on the bloc status.
class _CoinListBody extends StatelessWidget {
  const _CoinListBody();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CoinListBloc>();

    return BlocConsumer<CoinListBloc, CoinListState>(
      // Show a snackbar when a refresh or load-more fails while old data is
      // still on screen (a failed FIRST load uses the full ErrorView instead).
      listenWhen: (p, c) =>
          p.errorMessage != c.errorMessage &&
          c.errorMessage != null &&
          c.status == CoinListStatus.success,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
      },
      builder: (context, state) {
        switch (state.status) {
          case CoinListStatus.loading:
            return const LoadingList();
          case CoinListStatus.failure:
            return ErrorView(
              message: state.errorMessage ?? 'Something went wrong.',
              onRetry: () => bloc.add(const CoinListStarted()),
            );
          case CoinListStatus.success:
            // Already filtered, searched and sorted by the state.
            final coins = state.visibleCoins;
            if (coins.isEmpty) {
              // Footer stays so the user can still load more coins.
              return Column(
                children: [
                  const Expanded(
                    child: EmptyView(
                      message: 'No coins match in the coins loaded so far.',
                    ),
                  ),
                  _ListFooter(state: state),
                ],
              );
            }
            return RefreshIndicator(
              // Keep the spinner visible until the bloc finishes refreshing.
              onRefresh: () async {
                bloc.add(const CoinListRefreshed());
                await bloc.stream.firstWhere((s) => !s.isRefreshing);
              },
              // Infinite scroll: ask for the next page when the user is within
              // 300px of the bottom. The bloc ignores duplicate requests.
              child: NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  if (n.metrics.pixels >= n.metrics.maxScrollExtent - 300) {
                    bloc.add(const CoinListLoadMore());
                  }
                  return false; // let the refresh indicator see it too
                },
                child: ListView.separated(
                  // Needed so pull-to-refresh works even with few items.
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: coins.length + 1, // +1 for the footer
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    if (i == coins.length) return _ListFooter(state: state);
                    final coin = coins[i];
                    return CoinTile(
                      coin: coin,
                      // Star toggles the coin in the shared watchlist.
                      trailing: WatchStarButton(coinId: coin.id),
                      onTap: () => context.push('/coin/${coin.id}'),
                    );
                  },
                ),
              ),
            );
        }
      },
    );
  }
}

/// Bottom of the list: a spinner while loading more, a "Load more" button as
/// a fallback, or a note once the 1,000 coin cap is reached.
class _ListFooter extends StatelessWidget {
  const _ListFooter({required this.state});

  final CoinListState state;

  @override
  Widget build(BuildContext context) {
    if (state.hasReachedEnd) {
      // Show the note only if we stopped because of our own cap, not because
      // the API ran out of coins.
      final capped = state.currentPage >= CoinListBloc.maxPages;
      if (!capped) return const SizedBox(height: 16);
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Text(
            'Showing the top ${CoinListBloc.maxCoins} coins by market cap',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: state.isLoadingMore
            ? const CircularProgressIndicator()
            : OutlinedButton(
                onPressed: () =>
                    context.read<CoinListBloc>().add(const CoinListLoadMore()),
                child: const Text('Load more coins'),
              ),
      ),
    );
  }
}