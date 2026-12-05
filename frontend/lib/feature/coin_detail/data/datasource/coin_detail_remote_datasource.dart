// lib/feature/coin_detail/data/datasource/coin_detail_remote_datasource.dart
import 'package:dio/dio.dart';

import 'package:crypto_research_app/core/failure/app_failure.dart';
import 'package:crypto_research_app/core/network/dio_error_mapper.dart';
import 'package:crypto_research_app/feature/coin_detail/data/model/chart_point_model.dart';
import 'package:crypto_research_app/feature/coin_detail/data/model/coin_detail_model.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_range.dart';

/// Contract for fetching coin detail data from the backend.
/// The abstract class lets the repository (and tests) depend on the contract
/// instead of Dio.
abstract class CoinDetailRemoteDataSource {
  /// Calls GET /coins/:id
  Future<CoinDetailModel> getCoinDetail(String id);

  /// Calls GET /coins/:id/chart?days=...
  Future<List<ChartPointModel>> getChart(String id, ChartRange range);
}

/// Dio implementation. It only talks to the Worker and converts any Dio error
/// into an AppFailure, so upper layers never see Dio types.
class CoinDetailRemoteDataSourceImpl implements CoinDetailRemoteDataSource {
  CoinDetailRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<CoinDetailModel> getCoinDetail(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/coins/$id');
      // The model wraps the raw JSON and parses it lazily in toEntity().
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
      // Worker returns { "prices": [[timestampMs, price], ...] }.
      final prices = (response.data?['prices'] as List<dynamic>?) ?? [];
      return prices
          .map((e) => ChartPointModel.fromList(e as List<dynamic>))
          .toList();
    } on DioException catch (e) {
      throw mapDioError(e);
    } on TypeError {
      // Unexpected JSON shape (a cast failed while parsing).
      throw const UnknownFailure();
    }
  }
}