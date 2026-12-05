// lib/feature/market_stats/domain/usecase/get_market_movers_usecase.dart
import 'package:crypto_research_app/feature/market/domain/usecase/get_coins_usecase.dart';
import 'package:crypto_research_app/feature/market_stats/domain/entity/market_movers.dart';

/// Top gainers and losers of the last 24h, picked from the top 100 coins.
/// Needs no dedicated API route: it reuses GetCoinsUseCase and works out the
/// movers itself.
class GetMarketMoversUseCase {
  const GetMarketMoversUseCase(this._getCoins);
  final GetCoinsUseCase _getCoins;

  /// [count] = how many gainers and how many losers to return.
  Future<MarketMovers> call({int count = 5}) async {
    final coins = await _getCoins(perPage: 100);

    // Drop coins without a 24h change, then sort best -> worst.
    final sorted = coins.where((c) => c.priceChange24h != null).toList()
      ..sort((a, b) => b.priceChange24h!.compareTo(a.priceChange24h!));

    // Gainers: from the top, only positive changes.
    final gainers =
        sorted.where((c) => c.priceChange24h! > 0).take(count).toList();
    // Losers: from the bottom (reversed), only negative changes.
    final losers = sorted.reversed
        .where((c) => c.priceChange24h! < 0)
        .take(count)
        .toList();

    return MarketMovers(gainers: gainers, losers: losers);
  }
}