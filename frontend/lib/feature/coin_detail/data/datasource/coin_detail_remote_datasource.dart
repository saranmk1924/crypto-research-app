import 'package:dio/dio.dart';

import 'package:crypto_research_app/core/failure/app_failure.dart';
import 'package:crypto_research_app/core/network/dio_error_mapper.dart';
import 'package:crypto_research_app/feature/coin_detail/data/model/chart_point_model.dart';
import 'package:crypto_research_app/feature/coin_detail/data/model/coin_detail_model.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_range.dart';

abstract class CoinDetailRemoteDataSource {
  Future<CoinDetailModel> getCoinDetail(String id);
  Future<List<ChartPointModel>> getChart(String id, ChartRange range);
}

class CoinDetailRemoteDataSourceImpl implements CoinDetailRemoteDataSource {
  CoinDetailRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<CoinDetailModel> getCoinDetail(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/coins/$id');
      return CoinDetailModel(response.data ?? {});
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<List<ChartPointModel>> getChart(String id, ChartRange range) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/coins/$id/chart',
        queryParameters: {'days': range.days},
      );
      final prices = (response.data?['prices'] as List<dynamic>?) ?? [];
      return prices
          .map((e) => ChartPointModel.fromList(e as List<dynamic>))
          .toList();
    } on DioException catch (e) {
      throw mapDioError(e);
    } on TypeError {
      throw const UnknownFailure();
    }
  }
}