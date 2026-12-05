// lib/feature/market_stats/data/datasource/market_stats_remote_datasource.dart
import 'package:dio/dio.dart';

import 'package:crypto_research_app/core/failure/app_failure.dart';
import 'package:crypto_research_app/core/network/dio_error_mapper.dart';
import 'package:crypto_research_app/feature/market_stats/data/model/global_stats_model.dart';
import 'package:crypto_research_app/feature/market_stats/data/model/trending_coin_model.dart';

/// Contract for the two backend calls used by the Stats tab.
/// (Top gainers/losers need no call here: they come from the coin list.)
abstract class MarketStatsRemoteDataSource {
  /// Calls GET /global
  Future<GlobalStatsModel> getGlobalStats();

  /// Calls GET /trending
  Future<List<TrendingCoinModel>> getTrending();
}

/// Dio implementation. Converts Dio errors into AppFailures.
class MarketStatsRemoteDataSourceImpl implements MarketStatsRemoteDataSource {
  MarketStatsRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<GlobalStatsModel> getGlobalStats() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/global');
      return GlobalStatsModel(response.data ?? {});
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<List<TrendingCoinModel>> getTrending() async {
    try {
      // The Worker returns a plain JSON array for /trending.
      final response = await _dio.get<List<dynamic>>('/trending');
      return (response.data ?? [])
          .map((e) => TrendingCoinModel(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw mapDioError(e);
    } on TypeError {
      // Unexpected JSON shape.
      throw const UnknownFailure();
    }
  }
}