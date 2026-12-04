import 'package:crypto_research_app/feature/market/domain/usecase/get_coins_usecase.dart';
import 'package:crypto_research_app/feature/market_stats/domain/entity/market_movers.dart';

/// Top gainers and losers of the last 24h, picked from the top 100 coins.
class GetMarketMoversUseCase {
  const GetMarketMoversUseCase(this._getCoins);
  final GetCoinsUseCase _getCoins;

  Future<MarketMovers> call({int count = 5}) async {
    final coins = await _getCoins(perPage: 100);

    final sorted = coins.where((c) => c.priceChange24h != null).toList()
      ..sort((a, b) => b.priceChange24h!.compareTo(a.priceChange24h!));

    final gainers =
        sorted.where((c) => c.priceChange24h! > 0).take(count).toList();
    final losers = sorted.reversed
        .where((c) => c.priceChange24h! < 0)
        .take(count)
        .toList();

    return MarketMovers(gainers: gainers, losers: losers);
  }
}