import 'package:dio/dio.dart';

import 'package:crypto_research_app/core/failure/app_failure.dart';

/// Translates a low-level Dio error into one of our own failures.
AppFailure mapDioError(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return const NetworkFailure();
    case DioExceptionType.badResponse:
      final code = e.response?.statusCode;
      if (code == 429) return const RateLimitFailure();
      if (code == 404) return const NotFoundFailure();
      return const ServerFailure();
    default:
      return const UnknownFailure();
  }
}