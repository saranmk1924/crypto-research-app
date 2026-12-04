import 'package:equatable/equatable.dart';

import 'package:crypto_research_app/feature/market/domain/entity/coin_entity.dart';

class MarketMovers extends Equatable {
  const MarketMovers({required this.gainers, required this.losers});

  final List<CoinEntity> gainers;
  final List<CoinEntity> losers;

  @override
  List<Object?> get props => [gainers, losers];
}