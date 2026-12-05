// lib/feature/coin_detail/presentation/pages/coin_detail_page.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:crypto_research_app/core/common_widget/theme_toggle_button.dart';
import 'package:crypto_research_app/feature/watchlist/presentation/widgets/watch_star_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:crypto_research_app/core/common_widget/error_view.dart';
import 'package:crypto_research_app/core/dependencies/injection.dart';
import 'package:crypto_research_app/core/theme/app_theme.dart';
import 'package:crypto_research_app/core/utils/formatters.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/coin_detail_entity.dart';
import 'package:crypto_research_app/feature/coin_detail/presentation/bloc/coin_detail_bloc.dart';
import 'package:crypto_research_app/feature/coin_detail/presentation/bloc/coin_detail_event.dart';
import 'package:crypto_research_app/feature/coin_detail/presentation/bloc/coin_detail_state.dart';
import 'package:crypto_research_app/feature/coin_detail/presentation/widgets/info_card.dart';
import 'package:crypto_research_app/feature/coin_detail/presentation/widgets/price_chart.dart';

/// Entry widget of the /coin/:id route.
/// Creates a CoinDetailBloc for this coin and starts loading as soon as the
/// page opens. The bloc is closed automatically when the page is popped.
class CoinDetailPage extends StatelessWidget {
  const CoinDetailPage({super.key, required this.coinId});

  /// CoinGecko id from the URL, e.g. "bitcoin".
  final String coinId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // GetIt factory with a parameter (see injection.dart): one new bloc per
      // opened coin. `..add` fires the first load immediately.
      create: (_) =>
          getIt<CoinDetailBloc>(param1: coinId)..add(const CoinDetailStarted()),
      child: const _CoinDetailView(),
    );
  }
}

/// Green for positive/zero, red for negative, neutral grey when unknown (null).
Color _changeColor(BuildContext context, double? v) {
  if (v == null) return Theme.of(context).colorScheme.onSurfaceVariant;
  return v >= 0 ? AppColors.gain : AppColors.loss;
}

/// Screen scaffold: app bar plus a body that switches between loading, error
/// and content based on the "detail" section of the bloc state.
class _CoinDetailView extends StatelessWidget {
  const _CoinDetailView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        // Title shows the coin name once it is loaded; rebuilds only when
        // `detail` changes.
        title: BlocBuilder<CoinDetailBloc, CoinDetailState>(
          buildWhen: (p, c) => p.detail != c.detail,
          builder: (_, state) => Text(state.detail?.name ?? 'Coin'),
        ),
        actions: [
          // Star that adds/removes this coin from the shared watchlist.
          WatchStarButton(coinId: context.read<CoinDetailBloc>().coinId),
          const ThemeToggleButton(),
        ],
      ),
      body: BlocBuilder<CoinDetailBloc, CoinDetailState>(
        // The chart has its own builder, so chart changes don't rebuild this.
        buildWhen: (p, c) =>
            p.detailStatus != c.detailStatus || p.detail != c.detail,
        builder: (context, state) {
          switch (state.detailStatus) {
            case SectionStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case SectionStatus.failure:
              return ErrorView(
                message: state.detailError ?? 'Something went wrong.',
                // Retry re-runs the whole start event (detail + chart).
                onRetry: () => context.read<CoinDetailBloc>().add(
                  const CoinDetailStarted(),
                ),
              );
            case SectionStatus.success:
              return _Content(detail: state.detail!);
          }
        },
      ),
    );
  }
}

/// Scrollable body shown once the detail has loaded:
/// header, chart, then cards for market stats, supply, price change, about.
class _Content extends StatelessWidget {
  const _Content({required this.detail});

  final CoinDetailEntity detail;

  @override
  Widget build(BuildContext context) {
    final d = detail;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Header(detail: d),
        const SizedBox(height: 16),
        // Chart manages its own loading/error state (independent section).
        const PriceChart(),
        const SizedBox(height: 16),
        InfoCard(
          title: 'Market stats',
          rows: [
            InfoRow('Market cap', formatCompactUsd(d.marketCap)),
            InfoRow('24h volume', formatCompactUsd(d.totalVolume)),
            InfoRow('24h high', formatPrice(d.high24h)),
            InfoRow('24h low', formatPrice(d.low24h)),
            InfoRow('All-time high', formatPrice(d.ath)),
            InfoRow(
              'From all-time high',
              formatPercent(d.athChangePercent),
              color: _changeColor(context, d.athChangePercent),
            ),
          ],
        ),
        const SizedBox(height: 12),
        InfoCard(
          title: 'Supply',
          rows: [
            InfoRow('Circulating', formatSupply(d.circulatingSupply)),
            InfoRow('Total', formatSupply(d.totalSupply)),
            // A null max supply means the coin has no cap, shown as infinity.
            InfoRow('Max', formatSupply(d.maxSupply, nullText: '∞')),
          ],
        ),
        const SizedBox(height: 12),
        InfoCard(
          title: 'Price change',
          rows: [
            InfoRow(
              '24 hours',
              formatPercent(d.priceChange24h),
              color: _changeColor(context, d.priceChange24h),
            ),
            InfoRow(
              '7 days',
              formatPercent(d.priceChange7d),
              color: _changeColor(context, d.priceChange7d),
            ),
            InfoRow(
              '30 days',
              formatPercent(d.priceChange30d),
              color: _changeColor(context, d.priceChange30d),
            ),
          ],
        ),
        // Some coins have no description, so the card is optional.
        if (d.description.isNotEmpty) ...[
          const SizedBox(height: 12),
          InfoCardText(title: 'About ${d.name}', text: d.description),
        ],
        const SizedBox(height: 16),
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
    );
  }
}

/// Top block: logo, symbol, rank badge, big current price and 24h change.
class _Header extends StatelessWidget {
  const _Header({required this.detail});

  final CoinDetailEntity detail;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final change = detail.priceChange24h;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ClipOval(
              child: CachedNetworkImage(
                imageUrl: detail.image,
                width: 44,
                height: 44,
                // Fallback icon if the logo fails to load.
                errorWidget: (_, _, _) =>
                    const Icon(Icons.monetization_on_outlined, size: 44),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              detail.symbol.toUpperCase(),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 8),
            // Rank badge (#1, #2, ...) only when the coin is ranked.
            if (detail.marketCapRank != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '#${detail.marketCapRank}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              formatPrice(detail.currentPrice),
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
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
    );
  }
}