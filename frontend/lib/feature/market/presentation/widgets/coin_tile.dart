import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import 'package:crypto_research_app/core/theme/app_theme.dart';
import 'package:crypto_research_app/core/utils/formatters.dart';
import 'package:crypto_research_app/feature/market/domain/entity/coin_entity.dart';

class CoinTile extends StatelessWidget {
  const CoinTile({super.key, required this.coin, this.onTap, this.trailing});

  final CoinEntity coin;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final change = coin.priceChange24h;
    final changeColor = change == null
        ? scheme.onSurfaceVariant
        : (change >= 0 ? AppColors.gain : AppColors.loss);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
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
                placeholder: (_, _) => const SizedBox(width: 32, height: 32),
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
                      color: scheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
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
            ?trailing,
          ],
        ),
      ),
    );
  }
}
