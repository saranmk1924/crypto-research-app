import 'package:dio/dio.dart';

import 'package:crypto_research_app/core/failure/app_failure.dart';
import 'package:crypto_research_app/core/network/dio_error_mapper.dart';
import 'package:crypto_research_app/feature/market/data/model/coin_model.dart';
import 'package:crypto_research_app/feature/market/domain/entity/coin_order.dart';

abstract class MarketRemoteDataSource {
  Future<List<CoinModel>> getCoins({
    required CoinOrder order,
    required int page,
    required int perPage,
    List<String>? ids,
  });
}

class MarketRemoteDataSourceImpl implements MarketRemoteDataSource {
  MarketRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<List<CoinModel>> getCoins({
    required CoinOrder order,
    required int page,
    required int perPage,
    List<String>? ids,
  }) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/coins',
        queryParameters: {
          'order': _orderParam(order),
          'page': page,
          'per_page': perPage,
          if (ids != null && ids.isNotEmpty) 'ids': ids.join(','),
        },
      );
      final data = response.data ?? [];
      return data
          .map((e) => CoinModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw mapDioError(e);
    } on TypeError {
      // JSON had an unexpected shape
      throw const UnknownFailure();
    }
  }

  String _orderParam(CoinOrder order) {
    switch (order) {
      case CoinOrder.marketCapDesc:
        return 'market_cap_desc';
      case CoinOrder.marketCapAsc:
        return 'market_cap_asc';
      case CoinOrder.volumeDesc:
        return 'volume_desc';
      case CoinOrder.volumeAsc:
        return 'volume_asc';
    }
  }
}
