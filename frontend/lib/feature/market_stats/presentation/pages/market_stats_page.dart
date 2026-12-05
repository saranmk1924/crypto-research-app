// lib/feature/market_stats/presentation/pages/market_stats_page.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:crypto_research_app/core/common_widget/empty_view.dart';
import 'package:crypto_research_app/core/common_widget/error_view.dart';
import 'package:crypto_research_app/core/common_widget/theme_toggle_button.dart';
import 'package:crypto_research_app/core/dependencies/injection.dart';
import 'package:crypto_research_app/core/theme/app_theme.dart';
import 'package:crypto_research_app/core/utils/formatters.dart';
import 'package:crypto_research_app/core/utils/section_state.dart';
import 'package:crypto_research_app/feature/market/presentation/widgets/coin_tile.dart';
import 'package:crypto_research_app/feature/market_stats/domain/entity/global_stats_entity.dart';
import 'package:crypto_research_app/feature/market_stats/domain/entity/trending_coin_entity.dart';
import 'package:crypto_research_app/feature/market_stats/presentation/bloc/market_stats_bloc.dart';
import 'package:crypto_research_app/feature/market_stats/presentation/bloc/market_stats_event.dart';
import 'package:crypto_research_app/feature/market_stats/presentation/bloc/market_stats_state.dart';
import 'package:crypto_research_app/feature/watchlist/presentation/widgets/watch_star_button.dart';

/// Stats tab (the /stats route).
/// Creates the MarketStatsBloc and starts loading all sections.
class MarketStatsPage extends StatelessWidget {
  const MarketStatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<MarketStatsBloc>()..add(const MarketStatsStarted()),
      child: const _MarketStatsView(),
    );
  }
}

/// Green for positive/zero, red for negative, grey when unknown (null).
Color _changeColor(BuildContext context, double? v) {
  if (v == null) return Theme.of(context).colorScheme.onSurfaceVariant;
  return v >= 0 ? AppColors.gain : AppColors.loss;
}

/// Screen layout: app bar plus a pull-to-refresh list made of four
/// independent sections (Overview, Trending, Top gainers, Top losers).
class _MarketStatsView extends StatelessWidget {
  const _MarketStatsView();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<MarketStatsBloc>();
    // Retry on any failed section reloads all sections (simple and cheap
    // because the Worker caches the responses).
    void retry() => bloc.add(const MarketStatsStarted());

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
                'Market stats',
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
      body: BlocBuilder<MarketStatsBloc, MarketStatsState>(
        builder: (context, state) {
          return RefreshIndicator(
            // Keep the spinner visible until the bloc finishes refreshing.
            onRefresh: () async {
              bloc.add(const MarketStatsRefreshed());
              await bloc.stream.firstWhere((s) => !s.isRefreshing);
            },
            child: ListView(
              // Needed so pull-to-refresh works even when content is short.
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                // Each _Section reads ONE SectionState, so a failure in one
                // section does not affect the others.
                _Section<GlobalStatsEntity>(
                  title: 'Overview',
                  state: state.global,
                  onRetry: retry,
                  builder: (g) => _GlobalOverview(stats: g),
                ),
                _Section<List<TrendingCoinEntity>>(
                  title: 'Trending',
                  state: state.trending,
                  onRetry: retry,
                  builder: (coins) => coins.isEmpty
                      ? const EmptyView(message: 'No trending coins right now.')
                      : Column(
                          children: [
                            // Show at most 7 trending coins.
                            for (final c in coins.take(7))
                              _TrendingTile(coin: c),
                          ],
                        ),
                ),
                // Gainers and losers share one request (state.movers) but are
                // displayed as two separate sections.
                _Section(
                  title: 'Top gainers (24h)',
                  state: state.movers,
                  onRetry: retry,
                  builder: (m) => m.gainers.isEmpty
                      ? const EmptyView(message: 'No gainers right now.')
                      : _CoinRows(coins: m.gainers),
                ),
                _Section(
                  title: 'Top losers (24h)',
                  state: state.movers,
                  onRetry: retry,
                  builder: (m) => m.losers.isEmpty
                      ? const EmptyView(message: 'No losers right now.')
                      : _CoinRows(coins: m.losers),
                ),
                // Required CoinGecko attribution.
                Center(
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
        },
      ),
    );
  }
}

/// A titled block that shows data, a spinner, or an error for ONE SectionState.
class _Section<T> extends StatelessWidget {
  const _Section({
    required this.title,
    required this.state,
    required this.builder,
    required this.onRetry,
  });

  final String title;
  final SectionState<T> state;

  /// Builds the section content once data is available.
  final Widget Function(T data) builder;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final data = state.data;
    final Widget body;
    if (data != null) {
      // Data wins over status: while reloading, or after a failed refresh,
      // the old data stays on screen.
      body = builder(data);
    } else if (state.status == LoadStatus.failure) {
      // No data and the request failed: show the error with a retry button.
      body = SizedBox(
        height: 240,
        child: ErrorView(
          message: state.error ?? 'Something went wrong.',
          onRetry: onRetry,
        ),
      );
    } else {
      // First load still running.
      body = const SizedBox(
        height: 120,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          body,
        ],
      ),
    );
  }
}

/// Overview section: global market cap with 24h change, three small stat
/// cards, BTC/ETH dominance bars and the last-updated time.
class _GlobalOverview extends StatelessWidget {
  const _GlobalOverview({required this.stats});

  final GlobalStatsEntity stats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final change = stats.marketCapChange24h;

    return Column(
      children: [
        // Big card: total market cap and its 24h change.
        Card(
          elevation: 0,
          color: scheme.surfaceContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Global market cap',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatCompactUsd(stats.totalMarketCap),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '${formatPercent(change)} (24h)',
                        style: TextStyle(
                          color: _changeColor(context, change),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Three equal-width small cards.
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: '24h volume',
                value: formatCompactUsd(stats.totalVolume24h),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                label: 'Active coins',
                value: formatCompact(stats.activeCoins.toDouble()),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                label: 'Markets',
                value: formatCompact(stats.markets.toDouble()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // BTC and ETH share of the total market cap.
        Card(
          elevation: 0,
          color: scheme.surfaceContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _DominanceBar(
                  label: 'BTC dominance',
                  percent: stats.btcDominance,
                ),
                const SizedBox(height: 12),
                _DominanceBar(
                  label: 'ETH dominance',
                  percent: stats.ethDominance,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            'Updated ${formatDateTime(stats.updatedAt, showTime: true)}',
            style: TextStyle(fontSize: 11, color: scheme.outline),
          ),
        ),
      ],
    );
  }
}

/// Small card with a label and a value (24h volume, active coins, markets).
class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

/// Label, percentage text and a progress bar for one coin's market dominance.
class _DominanceBar extends StatelessWidget {
  const _DominanceBar({required this.label, required this.percent});

  final String label;
  final double percent; // 0-100

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(
              '${percent.toStringAsFixed(1)}%',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            // Progress bars expect 0.0-1.0, so convert and clamp the percent.
            value: (percent / 100).clamp(0.0, 1.0),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}

/// One row in the Trending section. It has its own layout (instead of
/// CoinTile) because trending data may lack price and change values.
class _TrendingTile extends StatelessWidget {
  const _TrendingTile({required this.coin});

  final TrendingCoinEntity coin;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final price = coin.price;

    return InkWell(
      onTap: () => context.push('/coin/${coin.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            ClipOval(
              child: CachedNetworkImage(
                imageUrl: coin.image,
                width: 32,
                height: 32,
                // Fallback icon if the logo fails to load.
                errorWidget: (_, _, _) =>
                    const Icon(Icons.monetization_on_outlined, size: 32),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coin.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    coin.symbol.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Show an em dash when the API gave no price.
                Text(
                  price == null ? '—' : formatPrice(price),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  formatPercent(coin.priceChange24h),
                  style: TextStyle(
                    fontSize: 12,
                    color: _changeColor(context, coin.priceChange24h),
                  ),
                ),
              ],
            ),
            WatchStarButton(coinId: coin.id),
          ],
        ),
      ),
    );
  }
}

/// Rows for gainers / losers, reusing the same CoinTile as the Markets tab.
class _CoinRows extends StatelessWidget {
  const _CoinRows({required this.coins});

  // Untyped list; each item is a CoinEntity (see MarketMovers).
  final List coins;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final coin in coins)
          CoinTile(
            coin: coin,
            trailing: WatchStarButton(coinId: coin.id),
            onTap: () => context.push('/coin/${coin.id}'),
          ),
      ],
    );
  }
}