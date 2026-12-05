// lib/feature/coin_detail/domain/usecase/get_coin_detail_usecase.dart
import 'package:crypto_research_app/feature/coin_detail/domain/entity/coin_detail_entity.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/repository/coin_detail_repository.dart';

/// Use case: load the full details of one coin.
/// Called like a function: `getCoinDetail('bitcoin')`.
class GetCoinDetailUseCase {
  const GetCoinDetailUseCase(this._repository);
  final CoinDetailRepository _repository;

  Future<CoinDetailEntity> call(String id) => _repository.getCoinDetail(id);
}