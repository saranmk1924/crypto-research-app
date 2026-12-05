// lib/feature/market/presentation/widgets/coin_tile.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import 'package:crypto_research_app/core/theme/app_theme.dart';
import 'package:crypto_research_app/core/utils/formatters.dart';
import 'package:crypto_research_app/feature/market/domain/entity/coin_entity.dart';

/// One coin row: rank, logo, name/symbol, price and 24h change, plus an
/// optional trailing widget (the watchlist star). Reused by the Markets,
/// Watchlist and Stats screens.
class CoinTile extends StatelessWidget {
  const CoinTile({super.key, required this.coin, this.onTap, this.trailing});

  final CoinEntity coin;

  /// Usually opens the coin detail page.
  final VoidCallback? onTap;

  /// Extra widget at the end of the row (e.g. WatchStarButton).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final change = coin.priceChange24h;
    // Green for up, red for down, neutral grey when there is no value.
    final changeColor = change == null
        ? scheme.onSurfaceVariant
        : (change >= 0 ? AppColors.gain : AppColors.loss);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            // Market cap rank (fixed width keeps the logos aligned).
            SizedBox(
              width: 28,
              child: Text(
                '${coin.marketCapRank ?? '-'}',
                style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
              ),
            ),
            ClipOval(
              child: CachedNetworkImage(
                imageUrl: coin.image,
                width: 32,
                height: 32,
                // Empty box while loading; icon if the logo fails.
                placeholder: (_, _) => const SizedBox(width: 32, height: 32),
                errorWidget: (_, _, _) =>
                    const Icon(Icons.monetization_on_outlined, size: 32),
              ),
            ),
            const SizedBox(width: 12),
            // Name and symbol take the remaining width.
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
                      color: scheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            // Price on top, 24h change below.
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatPrice(coin.currentPrice),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  formatPercent(change),
                  style: TextStyle(color: changeColor, fontSize: 12),
                ),
              ],
            ),
            // `?` adds the widget only when it is not null.
            ?trailing,
          ],
        ),
      ),
    );
  }
}