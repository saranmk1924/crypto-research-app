import 'package:crypto_research_app/feature/coin_detail/domain/entity/coin_detail_entity.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/repository/coin_detail_repository.dart';

class GetCoinDetailUseCase {
  const GetCoinDetailUseCase(this._repository);
  final CoinDetailRepository _repository;

  Future<CoinDetailEntity> call(String id) => _repository.getCoinDetail(id);
}