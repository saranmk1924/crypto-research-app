// lib/core/network/dio_error_mapper.dart
import 'package:dio/dio.dart';

import 'package:crypto_research_app/core/failure/app_failure.dart';

/// Translates a low-level Dio error into one of our own failures.
/// Called in the data layer so the UI never sees Dio types.
AppFailure mapDioError(DioException e) {
  switch (e.type) {
    // Timeouts and connection problems all mean "check your internet".
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return const NetworkFailure();
    // Server answered with an error status. These codes match the Worker's
    // error responses (429 rate_limited, 404 not_found).
    case DioExceptionType.badResponse:
      final code = e.response?.statusCode;
      if (code == 429) return const RateLimitFailure();
      if (code == 404) return const NotFoundFailure();
      return const ServerFailure();
    default:
      return const UnknownFailure();
  }
}